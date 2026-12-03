function out = ground_aggregate_rev1(receiver, pop, opts)
%GROUND_AGGREGATE_REV1 Aggregate I/N from ground UWB devices around the fixed link or FSS earth station.
%   out = GROUND_AGGREGATE_REV1(receiver, pop) returns the aggregate I/N
%   over location realizations for a Poisson population of ground devices.
%
%   receiver  "fs" or "fss" (see ground_victim_interference_rev1).
%   pop       struct: name, density_per_km2 (active devices; paper 1's
%             densities are coded active, so no activity factor is
%             applied), building ("" outdoor, "traditional",
%             "thermally_efficient", or "mix" = 50/50 per device).
%
%   Name-value options: model ("itm" or "fs"), time_pct (20), short_rule
%   ("none"), eirp_offset_dB (0), r_inner_km (5), r_max_km (60), n_iter
%   (2000), seed (1).
%
%   Method (plan_terrestrial_uwb_fs_fss_rev1.md, Monte Carlo design):
%   - Base loss L(d) at the one time percentage, shared by every device
%     (atmospheric variability is common to all paths), from a log-distance
%     table of ground_path_loss_rev1 (flat terrain makes ITM depend only on
%     distance and time).
%   - Inner disk (d <= r_inner_km): Monte Carlo; each iteration draws a
%     Poisson count, uniform positions, and per-device P.2108 and P.2109
%     location draws. Devices closer than 20 m are excluded (dish mast).
%   - Outer annulus: mean (ITU-R SM.1757 integral method), with the clutter
%     and building terms averaged in linear power over their distributions.
%     The annulus grows to r_max_km; out.outer_tail_share reports the share
%     contributed by the last 10% of radius (a check that r_max is enough).
%   out: in_dB (n_iter-by-1), median_dB, ci95_dB, inner_dB, outer_dB,
%   outer_tail_share, mean_devices_inner, top_p (n_iter-by-20: the 20
%   largest single-device shares of each realization's total, largest
%   first), top_share (top_p(:, 1)), rest_share (1 - sum(top_p, 2): the
%   other inner devices plus the outer annulus).
%   Built-ins: poissrnd via the RandStream (poissrnd(lambda) with the
%   stream's rand), griddedInterpolant, implicit expansion.
arguments
    receiver (1,1) string {mustBeMember(receiver, ["fs", "fss"])}
    pop struct
    opts.model (1,1) string {mustBeMember(opts.model, ["itm", "fs"])} = "itm"
    opts.time_pct (1,1) double = 20
    opts.short_rule (1,1) string {mustBeMember(opts.short_rule, ["none", "hold"])} = "none"
    opts.eirp_offset_dB (1,1) double = 0
    opts.r_inner_km (1,1) double {mustBePositive} = 5
    opts.r_max_km (1,1) double {mustBePositive} = 60
    opts.n_iter (1,1) double {mustBeInteger, mustBePositive} = 2000
    opts.seed (1,1) double = 1
end
ground_uwb_deps_rev1(string(fileparts(fileparts(fileparts(mfilename('fullpath'))))), opts.model == "itm", true, pop.building ~= "");
p = uwb_fs_fss_params_rev1();
if receiver == "fs", f = p.fs.f_MHz; h_rx = p.fs.h_m; else, f = p.fss.f_MHz; h_rx = p.fss.h_m; end
% base loss table (no clutter, no building) at the shared time percentage
dg = logspace(log10(0.02), log10(opts.r_max_km), 200)';
Lb = ground_path_loss_rev1(dg, f, h_rx, opts.time_pct, 50, model = opts.model, clutter = false);
Fb = griddedInterpolant(log10(dg), Lb, 'linear', 'nearest');
% free-space-geometry interference (gain, slant) comes from ground_victim_interference_rev1 with model "fs";
% the base loss is then swapped: I = I_fs + L_fs - L_base - L_clutter - L_building
geo = @(x, y) ground_victim_interference_rev1(receiver, x, y, model = "fs", clutter = false, ...
    eirp_offset_dB = opts.eirp_offset_dB);
% P.2109 table over probability and elevation (bel_itu_p2109_rev1 expands p-by-theta)
pb = linspace(0.005, 0.995, 199)';
th = 0:1:60;
if pop.building ~= ""
    bt = ["traditional", "thermally_efficient"];
    Tb = cell(1, 2);
    for b = 1:2
        Tb{b} = griddedInterpolant({pb, th}, bel_itu_p2109_rev1(f, pb, th, bt(b)), 'linear', 'nearest');
    end
end
clut = @(d, pl) clutter_term(f, d, pl, opts.short_rule);
% --- outer annulus: mean ---
r = logspace(log10(opts.r_inner_km), log10(opts.r_max_km), 150);
az = (0.25:0.5:359.75)';
[RR, AA] = meshgrid(r, az);
dr = gradient(r);
cellA = (r .* dr) .* deg2rad(0.5) .* ones(size(AA));            % km^2 per cell
g = geo(RR .* sind(AA), RR .* cosd(AA));
lin_geo = 10.^((g.in_dB + g.loss_dB - Fb(log10(RR))) / 10);    % I/N with base loss, before clutter and building
pq = (0.5:1:99.5)';                                             % location percentages for the linear mean
mc = mean(10.^(-clut(r, pq) / 10), 1);                          % E[10^(-Lclut/10)] per radius (1-by-numel(r))
mb = ones(size(r));
if pop.building ~= ""
    thr = atand((h_rx - 1.5) ./ (1000 * r));
    m1 = mean(10.^(-Tb{1}(repmat(pb, 1, numel(r)), repmat(thr, numel(pb), 1)) / 10), 1);
    m2 = mean(10.^(-Tb{2}(repmat(pb, 1, numel(r)), repmat(thr, numel(pb), 1)) / 10), 1);
    switch pop.building
        case "traditional", mb = m1;
        case "thermally_efficient", mb = m2;
        case "mix", mb = 0.5 * (m1 + m2);
    end
end
ring = sum(lin_geo .* cellA, 1) .* mc .* mb * pop.density_per_km2;   % per radius
outer = sum(ring);
tail_share = sum(ring(r > 0.9 * opts.r_max_km)) / outer;
% --- inner disk: Monte Carlo ---
rs = RandStream('mrg32k3a', Seed = opts.seed);
lam = pop.density_per_km2 * pi * opts.r_inner_km^2;
inner = zeros(opts.n_iter, 1);
n_top = 20;
top_raw = zeros(opts.n_iter, n_top);                              % largest single-device I/N (linear) per realization
for it = 1:opts.n_iter
    n = poissinv(rand(rs), lam);                                % Poisson count from the seeded stream
    d = opts.r_inner_km * sqrt(rand(rs, n, 1));
    a = 360 * rand(rs, n, 1);
    keep = d >= 0.02;
    d = d(keep); a = a(keep);
    if isempty(d), continue; end                                % no device in the inner disk: inner(it) stays 0
    gi = geo(d .* sind(a), d .* cosd(a));
    L = Fb(log10(d)) + clut(d, 100 * rand(rs, numel(d), 1));
    if pop.building ~= ""
        thd = atand((h_rx - 1.5) ./ (1000 * d));
        u = rand(rs, numel(d), 1);
        typ = 1 + (rand(rs, numel(d), 1) < 0.5);
        if pop.building == "traditional", typ(:) = 1; elseif pop.building == "thermally_efficient", typ(:) = 2; end
        bl = Tb{1}(u, thd);
        bl(typ == 2) = Tb{2}(u(typ == 2), thd(typ == 2));
        L = L + bl;
    end
    pk = 10.^((gi.in_dB + gi.loss_dB - L) / 10);
    inner(it) = sum(pk);
    pk = sort(pk(:), 'descend');
    m = min(n_top, numel(pk));
    top_raw(it, 1:m) = pk(1:m).';
end
top_p = top_raw ./ (inner + outer);                             % share of each realization's total
rest_share = 1 - sum(top_p, 2);
tot = 10 * log10(inner + outer);
out = struct('in_dB', tot, 'median_dB', median(tot), 'ci95_dB', prctile(tot, [2.5 97.5]), ...
    'inner_dB', 10 * log10(median(inner)), 'outer_dB', 10 * log10(outer), 'outer_tail_share', tail_share, ...
    'mean_devices_inner', lam, 'top_p', top_p, 'top_share', top_p(:, 1), 'rest_share', rest_share);
end

function L = clutter_term(f_mhz, d_km, p_loc, short_rule)
%CLUTTER_TERM P.2108 sec. 3.2 loss with the short-path rule; implicit expansion of d_km and p_loc.
d = d_km + zeros(size(p_loc));
pl = p_loc + zeros(size(d_km));
L = zeros(size(d));
ok = d >= 0.25;
if short_rule == "hold"
    d(~ok) = 0.25;
    ok(:) = true;
end
L(ok) = p2108_terrestrial_rev1(f_mhz / 1000, d(ok), pl(ok));
end
