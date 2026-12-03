function out = ground_victim_interference_rev1(receiver, x_km, y_km, opts)
%GROUND_VICTIM_INTERFERENCE_REV1 I/N at paper 2's fixed link or FSS earth station from a ground UWB device.
%   out = GROUND_VICTIM_INTERFERENCE_REV1(receiver, x_km, y_km) returns I/N
%   for a device at east x_km, north y_km (implicit expansion) of the
%   receiver. receiver "fs": fixed link at 55 m pointing east along a 40 km
%   link (F.699 pattern); "fss": FSS earth station at 25 m pointing north at
%   10 deg (Appendix 7/8 pattern, 2 dB feeder loss). Parameters from
%   uwb_fs_fss_params_rev1.
%
%   Name-value options: model ("itm"), clutter (true), short_rule ("none"),
%   time_pct (20), loc_pct (50), building (""), bel_p (0.5), h_dev_m (1.5),
%   eirp_offset_dB (0; 7.3 for in-packet power, 47 CFR 15.521).
%
%   out: in_dB, phi_deg, slant_m, loss_dB, clutter_dB, building_dB.
%   Geometry and gain come from fixed_victim_interference_rev1 (tested);
%   its free-space loss is replaced by ground_path_loss_rev1.
arguments
    receiver (1,1) string {mustBeMember(receiver, ["fs", "fss"])}
    x_km double
    y_km double
    opts.model (1,1) string = "itm"
    opts.clutter (1,1) logical = true
    opts.short_rule (1,1) string = "none"
    opts.time_pct (1,1) double = 20
    opts.loc_pct double = 50
    opts.building (1,1) string = ""
    opts.bel_p double = 0.5
    opts.h_dev_m (1,1) double = 1.5
    opts.eirp_offset_dB (1,1) double = 0
end
p = uwb_fs_fss_params_rev1();
if receiver == "fs"
    lambda_m = 299.792458 / p.fs.f_MHz;
    lambda_eff = 10^(p.fs.g_dBi / 10) / (pi * p.fs.diam_m / lambda_m)^2;   % same scaling as viz11-13
    gain_fn = @(phi) f699_gain_rev1(phi, p.fs.diam_m, p.fs.f_MHz, lambda_eff);
    ae_km = p.geo.k_factor * p.geo.re_km;
    rx = struct('h_m', p.fs.h_m, 'az_deg', 90, 'el_deg', -rad2deg(p.fs.link_km / (2 * ae_km)), ...
        'f_MHz', p.fs.f_MHz, 'k_factor', p.geo.k_factor, 're_km', p.geo.re_km);
    ub = struct('eirp_dBm', p.uwb.eirp_dBm_MHz, 'pol_dB', 0, 'feeder_dB', p.fs.feeder_dB);
    n_dBm = p.fs.n_dBm_MHz;
else
    gain_fn = @(phi) rr_ap7_gain_rev1(phi, p.fss.diam_m, p.fss.f_MHz, p.fss.g_dBi);
    rx = struct('h_m', p.fss.h_m, 'az_deg', 0, 'el_deg', p.fss.el_deg, 'f_MHz', p.fss.f_MHz, ...
        'k_factor', p.geo.k_factor, 're_km', p.geo.re_km);
    ub = struct('eirp_dBm', p.uwb.eirp_dBm_MHz, 'pol_dB', 0, 'feeder_dB', p.fss.feeder_dB);
    n_dBm = p.fss.n_dBm_MHz;
end
z = zeros(size(x_km)) + zeros(size(y_km));                        % expanded shape (no 0*NaN)
X = x_km + z;
Y = y_km + z;
[i_fs, phi, slant] = fixed_victim_interference_rev1(rx, X, Y, opts.h_dev_m + z, gain_fn, ub);
L_fs = reshape(fspl(slant(:).', 299.792458 / rx.f_MHz), size(slant));
d = hypot(X, Y);
loc = opts.loc_pct + z;
belp = opts.bel_p + z;
[L, info] = ground_path_loss_rev1(d(:), rx.f_MHz, rx.h_m, opts.time_pct, loc(:), model = opts.model, ...
    clutter = opts.clutter, short_rule = opts.short_rule, building = opts.building, bel_p = belp(:), ...
    h_tx_m = opts.h_dev_m, k_factor = p.geo.k_factor, re_km = p.geo.re_km);
L = reshape(L, size(X));
i_dBm = i_fs + L_fs - L + opts.eirp_offset_dB;
out = struct('in_dB', i_dBm - n_dBm, 'phi_deg', phi, 'slant_m', slant, 'loss_dB', L, ...
    'clutter_dB', reshape(info.clutter_dB, size(X)), 'building_dB', reshape(info.building_dB, size(X)), ...
    'tail_cautions', info.tail_cautions);
end
