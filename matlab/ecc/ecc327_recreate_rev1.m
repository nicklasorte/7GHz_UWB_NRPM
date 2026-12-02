function out = ecc327_recreate_rev1(opts)
%ECC327_RECREATE_REV1 Recreate the FS and FSS MCL results of ECC Report 327, sections 5.2.1 and 5.3.1.
%   out = ECC327_RECREATE_REV1() returns two tables:
%     out.fs   Table 14 (UWB outdoor into FS, 6 GHz): required attenuation
%              and separation distance for line of sight and for clutter
%              at 1%, 10%, 50%, and 90% of locations.
%     out.fss  Figures 42 and 43 (UWB outdoor into a 1.2 m and a 9 m FSS
%              dish, 7.575 GHz): main beam to main beam distance (line of
%              sight and with 50% clutter), and the circle and peak radius
%              of the geometric (surface) evaluation.
%   Each row carries the published value and the difference.
%
%   Method (ECC Report 327, sections 5.2.1.2-5.2.1.4 and 5.3.1):
%     N = -174 + 10 log10(1e6) + NF                    dBm/MHz
%     I_rx = N + I/N, with I/N = -20 dB
%     I_ant = I_rx - G + L_feeder                      at the antenna port
%     A_req = EIRP - I_ant                             (Table 14 "Required attenuation")
%     L_prop = A_req - L_downtilt                      (5 dB UWB down tilt, Table 13)
%     separation: P.452 (20% time, smooth earth) + P.2108 (p% locations) = L_prop
%   P.452-18 (nicklasorte/matlab_itu_p452) stands in for the P.452-16 the
%   report used; P.2108-1 (nicklasorte/itu_p2108) for P.2108-0.
%
%   Name-value options: n_az (surface azimuth samples, 721), r_max_km
%   (surface radius limit, 2), clutter_p (FS clutter percentages,
%   [1 10 50 90]), fss_noise ("kTe" default or "kT0F").
%
%   Noise convention. Table 14 prints the FS criterion as -130 dBm/MHz
%   "including 4 dB NF", that is N = k T0 F B (-174 + 60 + NF). The FSS
%   figures (42 and 43) print only NF. With N = k T0 F B, the 9 m dish
%   exceeds nowhere beyond 5 m; with the receiver excess noise
%   N = k T0 (F - 1) B ("kTe"), the circle and peak radii come out at
%   34.6 m against the published 34 m. "kTe" is therefore the default for
%   the FSS rows. This is a diagnosis from the published numbers, not a
%   statement in the report; the 1.2 m dish isn't reproduced by either.
%
%   Sources: ECC Report 327 (October 2021), https://docdb.cept.org/download/3511,
%   Tables 13 and 14 (pages 42-44) and Figures 42-43 (page 72).
arguments
    opts.n_az (1,1) double {mustBeInteger, mustBePositive} = 721
    opts.r_max_km (1,1) double {mustBePositive} = 2
    opts.clutter_p (1,:) double = [1 10 50 90]
    opts.fss_noise (1,1) string {mustBeMember(opts.fss_noise, ["kTe", "kT0F"])} = "kTe"
end
dt = 5;                                       % ECC 327 Table 13: UWB down-tilt mitigation, dB
eirp = -41.3;                                 % ECC 327 Table 13, dBm/MHz
in_dB = -20;                                  % ECC 327 sec. 4.1.2 and 5.3.1.1
noise = @(nf) -174 + 60 + nf;                 % dBm/MHz; Table 14 lists -130 dBm/MHz criterion with NF 4 dB

%% FS, Table 13 and Table 14
fs.f_ghz = 6.0; fs.h_rx = 25; fs.h_tx = 5; fs.g = 46.6; fs.feeder = 2; fs.nf = 4;   % ECC 327 Table 13
a_req = eirp - (noise(fs.nf) + in_dB - fs.g + fs.feeder);
l_prop = a_req - dt;
cases = ["LoS", "P = " + string(opts.clutter_p) + "%"];
published = [11226 1484 780 464 305];         % ECC 327 Table 14, metres
rec = zeros(1, numel(cases));
loss_los = @(d) p452_smooth_earth_rev1(d, fs.h_tx, fs.h_rx, fs.f_ghz, 20);
rec(1) = solve_distance(loss_los, l_prop, [0.05 60]);
for k = 1:numel(opts.clutter_p)
    lf = @(d) loss_los(d) + p2108_terrestrial_rev1(fs.f_ghz, max(d, 0.25), opts.clutter_p(k));
    rec(k + 1) = solve_distance(lf, l_prop, [0.05 20]);
end
out.fs = table(cases', repmat(a_req, numel(cases), 1), repmat(l_prop, numel(cases), 1), ...
    1000 * rec', published', 100 * (1000 * rec' - published') ./ published', ...
    'VariableNames', {'case', 'required_attenuation_dB', 'propagation_loss_dB', ...
    'recreated_m', 'published_m', 'difference_pct'});

%% FSS, Figures 42 and 43
f_ghz = 7.575; h_rx = 25; h_tx = 5; uptilt = 10; feeder = 2;     % ECC 327 Figures 42-43
dish = [1.2 9]; gmax = [31.5 49.2]; nf = [1.5 0.9];             % ECC 327 Figures 42 (1.2 m) and 43 (9 m)
pub_los = [5356 25386]; pub_nlos = [326 1428];                  % "Main beam <-> Main beam", metres
pub_circle = [6 34]; pub_peak = [156 34];                       % "Circle radius" and "Peak radius", metres
rows = cell(numel(dish), 1);
% Loss table for the surface evaluation (line of sight, no clutter, as the published radii)
r_tab = logspace(log10(0.003), log10(opts.r_max_km), 400);
L_tab = p452_smooth_earth_rev1(r_tab, h_tx, h_rx, f_ghz, 20);
for k = 1:numel(dish)
    if opts.fss_noise == "kTe"
        n_k = -174 + 60 + 10 * log10(10^(nf(k) / 10) - 1);   % k T0 (F-1) B, dBm/MHz
    else
        n_k = noise(nf(k));
    end
    i_ant_main = n_k + in_dB - gmax(k) + feeder;
    a_req_k = eirp - i_ant_main;
    l_prop_k = a_req_k - dt;
    lf = @(d) p452_smooth_earth_rev1(d, h_tx, h_rx, f_ghz, 20);
    d_los = solve_distance(lf, l_prop_k, [0.05 80]);
    lfn = @(d) lf(d) + p2108_terrestrial_rev1(f_ghz, max(d, 0.25), 50);
    d_nlos = solve_distance(lfn, l_prop_k, [0.05 20]);
    % Implied propagation loss at the published distances
    l_at_pub = lf(pub_los(k) / 1000);
    % Surface: UWB at 5 m, dish at 25 m tilted up 10 deg toward azimuth 0
    az = linspace(0, 180, opts.n_az);
    [R, AZ] = meshgrid(r_tab, az);
    el_dev = -atand((h_rx - h_tx) ./ (1000 * R));                          % depression of the UWB seen from the dish
    cphi = sind(el_dev) .* sind(uptilt) + cosd(el_dev) .* cosd(uptilt) .* cosd(AZ);
    phi = acosd(min(max(cphi, -1), 1));
    g = rr_ap7_gain_rev1(phi, dish(k), 1000 * f_ghz, gmax(k));
    i_rx = eirp - dt - repmat(L_tab, numel(az), 1) + g - feeder;
    exceed = i_rx > n_k + in_dB;
    r_max_by_az = max(R .* exceed, [], 2);                                 % farthest exceeding radius per azimuth
    rows{k} = table(string(dish(k)) + " m", opts.fss_noise, n_k, gmax(k), a_req_k, l_prop_k, ...
        1000 * d_los, pub_los(k), l_at_pub, 1000 * d_nlos, pub_nlos(k), ...
        1000 * min(r_max_by_az), pub_circle(k), 1000 * max(r_max_by_az), pub_peak(k), ...
        'VariableNames', {'dish', 'noise_model', 'noise_dBm_MHz', 'gmax_dBi', 'required_attenuation_dB', 'propagation_loss_dB', ...
        'los_recreated_m', 'los_published_m', 'p452_loss_at_published_los_dB', ...
        'nlos_recreated_m', 'nlos_published_m', 'circle_recreated_m', 'circle_published_m', ...
        'peak_recreated_m', 'peak_published_m'});
end
out.fss = vertcat(rows{:});
out.notes = ["P.452-18 used in place of P.452-16; P.2108-1 in place of P.2108-0 (ECC prints 31.6 dB at 1 km; P.2108-1 gives 32.2 dB).", ...
    "FSS surface radii use the line-of-sight P.452 loss with no clutter, as the published radii state."];
end

function d_km = solve_distance(loss_fn, l_target, bracket)
%SOLVE_DISTANCE Distance (km) at which loss_fn(d) = l_target, by fzero on log10(d).
f = @(x) loss_fn(10.^x) - l_target;
lo = log10(bracket(1)); hi = log10(bracket(2));
if f(lo) > 0
    d_km = bracket(1);                       % already above the target at the shortest distance
    return
end
if f(hi) < 0
    error('ecc327_recreate_rev1:bracket', 'Loss stays below %.1f dB out to %.1f km.', l_target, bracket(2));
end
d_km = 10.^fzero(f, [lo hi]);
end
