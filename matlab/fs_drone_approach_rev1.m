function r = fs_drone_approach_rev1(x_km, y_m, h_m)
%FS_DRONE_APPROACH_REV1 I/N at the fixed-link receiver for a UWB drone at given positions near the link.
%   r = FS_DRONE_APPROACH_REV1(x_km, y_m, h_m) returns the interference-to-
%   noise ratio for a channel 8 UWB drone at distance x_km along the link
%   from the receiver, lateral offset y_m from the link path, and height
%   h_m above ground. Inputs expand against each other (implicit
%   expansion). h_m = NaN puts the drone on the beam centreline at that
%   distance (the 4/3-Earth boresight height, as in viz11 and viz13).
%
%   Output struct (arrays of the expanded size):
%     in_dB    I/N (dB); flat UWB PSD, so I/N per MHz equals I/N in any
%              receiver bandwidth
%     rise_dB  noise-floor rise, 10*log10(1 + I/N)
%     phi_deg  off-axis angle at the receiver
%     slant_m  slant range
%
%   Link, antenna, and UWB values come from uwb_fs_fss_params_rev1
%   (generic 40 km link, 7400 MHz, CommScope VHLP6-7W with the ITU-R F.699
%   pattern, -41.3 dBm/MHz EIRP). Far-field gain is used at all ranges;
%   inside the antenna's far-field distance 2*D^2/lambda (160 m) the real
%   on-axis gain is lower, so the result there is an upper bound.
%   Built-ins: fspl (inside fixed_victim_interference_rev1); implicit
%   expansion instead of ndgrid so callers can pass any compatible shapes.
arguments
    x_km double {mustBePositive}
    y_m double {mustBeReal}
    h_m double
end
p = uwb_fs_fss_params_rev1();
lambda_m = 299.792458 / p.fs.f_MHz;
lambda_eff = 10^(p.fs.g_dBi / 10) / (pi * p.fs.diam_m / lambda_m)^2;   % same aperture-efficiency scaling as viz11-13
gain_fn = @(phi) f699_gain_rev1(phi, p.fs.diam_m, p.fs.f_MHz, lambda_eff);
ae_km = p.geo.k_factor * p.geo.re_km;
rx = struct('h_m', p.fs.h_m, 'az_deg', 90, 'el_deg', -rad2deg(p.fs.link_km / (2 * ae_km)), ...
    'f_MHz', p.fs.f_MHz, 'k_factor', p.geo.k_factor, 're_km', p.geo.re_km);
ub = struct('eirp_dBm', p.uwb.eirp_dBm_MHz, 'pol_dB', 0, 'feeder_dB', p.fs.feeder_dB);
z = zeros(size(x_km)) + zeros(size(y_m)) + zeros(size(h_m));   % expanded shape; 0*h_m would carry NaN
X = x_km + z;
Y = y_m + z;
H = h_m + z;
on = isnan(H);
H(on) = p.fs.h_m + 1000 * X(on) * tand(rx.el_deg) + (1000 * X(on)).^2 / (2000 * ae_km);
[i_dBm, phi, sl] = fixed_victim_interference_rev1(rx, X, Y / 1000, H, gain_fn, ub);
r.in_dB = i_dBm - p.fs.n_dBm_MHz;
r.rise_dB = 10 * log10(1 + 10.^(r.in_dB / 10));
r.phi_deg = phi;
r.slant_m = sl;
end
