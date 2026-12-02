function Lb = p452_smooth_earth_rev1(d_km, ht_m, hr_m, f_ghz, p_pct, opts)
%P452_SMOOTH_EARTH_REV1 ITU-R P.452-18 basic transmission loss over flat, smooth earth.
%   Lb = P452_SMOOTH_EARTH_REV1(d_km, ht_m, hr_m, f_ghz, p_pct) returns the
%   loss (dB) for each distance in d_km, with a sea-level flat profile at
%   0.05 km spacing (at least 50 points), inland zone (A2), and the ECC
%   Report 327 meteorological inputs (Figures 42 and 43): DN = 45 N-units/km,
%   N0 = 325 N-units, dct = dcr = 500 km, 1013 hPa, 15 deg C, vertical
%   polarization.
%
%   Calls p452_p2p_rev1 from github.com/nicklasorte/matlab_itu_p452 (the
%   P.452-18 port of the ITU-R reference code). ECC Report 327 used
%   P.452-16; differences between editions are part of any mismatch.
%
%   Name-value options: DN, N0, dc_km, press_hpa, temp_c, polarization,
%   lat_deg (path latitude for beta0; default 48, central Europe).
arguments
    d_km (1,:) double {mustBePositive}
    ht_m (1,1) double {mustBePositive}
    hr_m (1,1) double {mustBePositive}
    f_ghz (1,1) double {mustBePositive}
    p_pct (1,1) double {mustBeInRange(p_pct, 0.001, 50)}
    opts.DN (1,1) double = 45                 % ECC Report 327, Figures 42-43
    opts.N0 (1,1) double = 325                % ECC Report 327, Figures 42-43
    opts.dc_km (1,1) double = 500             % ECC Report 327, Figures 42-43 (dct = dcr)
    opts.press_hpa (1,1) double = 1013        % ECC Report 327, Figures 42-43
    opts.temp_c (1,1) double = 15             % ECC Report 327, Figures 42-43
    opts.polarization (1,1) string = "vertical"
    opts.lat_deg (1,1) double = 48            % TODO generic mid-latitude; sets beta0 only
end
if isempty(which('p452_p2p_rev1'))
    error('p452_smooth_earth_rev1:noP452', ...
        'p452_p2p_rev1 not on the path. Add github.com/nicklasorte/matlab_itu_p452 with p452_addpath_rev1.');
end
Lb = zeros(size(d_km));
for k = 1:numel(d_km)
    n = max(50, ceil(d_km(k) / 0.05) + 1);
    d = linspace(0, d_km(k), n)';
    dlon = d_km(k) / (111.32 * cosd(opts.lat_deg));
    Lb(k) = p452_p2p_rev1(d, zeros(n, 1), [], 2 * ones(n, 1), ht_m, hr_m, f_ghz, p_pct, ...
        tx_deg=[opts.lat_deg 0], rx_deg=[opts.lat_deg dlon], DN=opts.DN, N0=opts.N0, ...
        dct_km=opts.dc_km, dcr_km=opts.dc_km, press_hpa=opts.press_hpa, temp_c=opts.temp_c, ...
        polarization=opts.polarization);
end
end
