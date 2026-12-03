%VIZ13_FS_ACM_REV1 Figure: what a drone crossing does to an adaptive-modulation fixed link.
%   Same generic 40 km link and drone crossings as viz11, with the
%   Cambium PTP 820C NTIA radio (7 GHz, 30 MHz) running ACM.
%   (a) clear-sky margin of each mode against the threshold rise caused by
%       the drone, (b) throughput against time during a crossing,
%   (c) throughput against fade depth with and without the drone.
%   Writes docs/figures/viz/viz13_fs_acm.{png,pdf,alt.txt} and
%   docs/dow_results/acm_crossing.csv and acm_link_budget.csv.

here = fileparts(mfilename('fullpath'));
addpath(fullfile(here, '..'));
out_dir = string(fullfile(here, '..', '..', 'docs', 'figures', 'viz'));
res_dir = fullfile(here, '..', '..', 'docs', 'dow_results');
if ~isfolder(res_dir), mkdir(res_dir); end
c = viz_colors_rev1();
p = uwb_fs_fss_params_rev1();
radio = p.fs.radio;

%% Wanted link, clear sky
lambda_m = 299.792458 / p.fs.f_MHz;
L_fs = fspl(1000 * p.fs.link_km, lambda_m);
den = 7.5;                                                % g/m^3, ITU-R P.835 mean annual reference atmosphere
e_hPa = den * (15 + 273.15) / 216.7;                      % water vapour pressure, ITU-R P.453 eq. 4
L_gas = gaspl(1000 * p.fs.link_km, 1e6 * p.fs.f_MHz, 15, 100 * (1013.25 - e_hPa), den);
path_gain = 2 * p.fs.g_dBi - L_fs - L_gas - 2 * p.fs.feeder_dB;
n_rx = p.fs.n_dBm_MHz + 10 * log10(radio.bw_MHz);
clear_sky = acm_select_rev1(radio, path_gain, 0, -inf);
rsl = radio.ptx_dBm + path_gain;
budget = table(radio.mode, radio.ptx_dBm, rsl, radio.threshold_dBm, rsl - radio.threshold_dBm, ...
    radio.threshold_dBm - n_rx, radio.throughput_Mbps, 'VariableNames', ...
    {'mode', 'tx_power_dBm', 'clear_sky_rsl_dBm', 'threshold_dBm', 'clear_sky_margin_dB', 'implied_cn_dB', 'throughput_Mbps'});
writetable(budget, fullfile(res_dir, 'acm_link_budget.csv'));
fprintf('Path loss %.2f dB (free space %.2f + gas %.2f); receiver noise %.2f dBm in %g MHz; clear sky: %s, margin %.2f dB.\n', ...
    L_fs + L_gas, L_fs, L_gas, n_rx, radio.bw_MHz, clear_sky.mode, clear_sky.margin_dB);

%% Crossings (same tracks as viz11): I/N against time
lambda_eff = 10^(p.fs.g_dBi / 10) / (pi * p.fs.diam_m / lambda_m)^2;
gain_fn = @(phi) f699_gain_rev1(phi, p.fs.diam_m, p.fs.f_MHz, lambda_eff);
ae_km = p.geo.k_factor * p.geo.re_km;
rx = struct('h_m', p.fs.h_m, 'az_deg', 90, 'el_deg', -rad2deg(p.fs.link_km / (2 * ae_km)), ...
    'f_MHz', p.fs.f_MHz, 'k_factor', p.geo.k_factor, 're_km', p.geo.re_km);
ub = struct('eirp_dBm', p.uwb.eirp_dBm_MHz, 'pol_dB', 0, 'feeder_dB', p.fs.feeder_dB);
h_bore = @(xk) p.fs.h_m + 1000 * xk * tand(rx.el_deg) + (1000 * xk).^2 / (2000 * ae_km);
x_cross = [0.08 2 6];
lab = ["80 m out", "2 km out", "6 km out"];
dt = 0.05; t = -60:dt:60;
y = -p.drone.speed_mps * t / 1000;
in_t = zeros(numel(x_cross), numel(t));
for k = 1:numel(x_cross)
    i_k = fixed_victim_interference_rev1(rx, x_cross(k) * ones(size(t)), y, h_bore(x_cross(k)) * ones(size(t)), gain_fn, ub);
    in_t(k, :) = i_k - p.fs.n_dBm_MHz;                     % I/N per MHz equals I/N in 30 MHz (flat UWB PSD)
end

%% Metrics: each crossing at several fade depths
fades = [0 10 15 20 25 30];
rows = cell(numel(x_cross) * numel(fades), 1); n = 0;
for k = 1:numel(x_cross)
    base = acm_select_rev1(radio, path_gain, fades, -inf);
    for f = 1:numel(fades)
        r_t = acm_select_rev1(radio, path_gain, fades(f), in_t(k, :));
        lost = base.throughput_Mbps(f) - r_t.throughput_Mbps;
        n = n + 1;
        rows{n} = table(lab(k), fades(f), max(in_t(k, :)), base.mode(f), base.throughput_Mbps(f), ...
            r_t.mode(r_t.throughput_Mbps == min(r_t.throughput_Mbps)), min(r_t.throughput_Mbps), ...
            dt * nnz(lost > 0), dt * nnz(r_t.index == 0), dt * sum(lost), ...
            'VariableNames', {'crossing', 'fade_dB', 'peak_IN_dB', 'mode_without_drone', 'Mbps_without_drone', ...
            'lowest_mode', 'lowest_Mbps', 's_at_reduced_mode', 's_outage', 'Mbit_lost'});
        rows{n}.lowest_mode = rows{n}.lowest_mode(1);
    end
end
M = vertcat(rows{:});
writetable(M, fullfile(res_dir, 'acm_crossing.csv'));
disp(M);

%% Figure
fig = figure('Visible', 'off', 'Units', 'inches', 'Position', [0 0 11 8.5], 'Color', 'w');
% (a) clear-sky margin of each mode
ax1 = axes(fig, 'Position', [0.16 0.15 0.20 0.55]); hold(ax1, 'on');
nm = numel(radio.mode);
barh(ax1, 1:nm, budget.clear_sky_margin_dB, 0.6, 'FaceColor', c.context, 'EdgeColor', 'none');
barh(ax1, nm, budget.clear_sky_margin_dB(nm), 0.6, 'FaceColor', c.accent, 'EdgeColor', 'none');
rise = 10 * log10(1 + 10.^(max(in_t, [], 2) / 10));
for k = 1:2
    xline(ax1, rise(k), '--', 'Color', c.text, 'LineWidth', 1.2);
    text(ax1, rise(k) + 0.6, nm + 0.45 - 0.9 * (k - 1), sprintf('Drone %s: %.1f dB', lab(k), rise(k)), ...
        'FontName', c.font, 'FontSize', 8.5, 'Color', c.text, 'FontWeight', 'bold');
end
set(ax1, 'YTick', 1:nm, 'YTickLabel', radio.mode, 'FontName', c.font, 'FontSize', 8.5, 'XColor', c.text, 'YColor', c.text);
xlim(ax1, [0 56]); ylim(ax1, [0 nm + 1.2]);
xlabel(ax1, 'Clear-sky margin above the threshold (dB)');
title(ax1, '(a) Margin of each mode; the drone raises every threshold', 'FontWeight', 'normal', 'FontSize', 10);
box(ax1, 'off');
% (b) throughput against time, 80 m crossing
ax2 = axes(fig, 'Position', [0.44 0.15 0.23 0.55]); hold(ax2, 'on');
show = [0 20 30];
cols = [c.accent; c.text; c.alert];
for f = 1:numel(show)
    r_t = acm_select_rev1(radio, path_gain, show(f), in_t(1, :));
    stairs(ax2, t, r_t.throughput_Mbps, '-', 'Color', cols(f, :), 'LineWidth', 1.8);
    text(ax2, 0.8, r_t.throughput_Mbps(1) + 8, sprintf('%d dB fade', show(f)), 'FontName', c.font, ...
        'FontSize', 8.5, 'Color', cols(f, :), 'FontWeight', 'bold');
end
xlim(ax2, [-3 3]); ylim(ax2, [0 280]);
xlabel(ax2, 'Time from the beam centre (s)'); ylabel(ax2, 'Throughput (Mbit/s)');
title(ax2, '(b) Drone 80 m out crosses the beam', 'FontWeight', 'normal', 'FontSize', 10);
set(ax2, 'FontName', c.font, 'FontSize', 9, 'XColor', c.text, 'YColor', c.text); box(ax2, 'off');
% (c) throughput against fade depth
ax3 = axes(fig, 'Position', [0.74 0.15 0.23 0.55]); hold(ax3, 'on');
fd = 0:0.05:60;
r0 = acm_select_rev1(radio, path_gain, fd, -inf);
stairs(ax3, fd, r0.throughput_Mbps, '-', 'Color', c.context, 'LineWidth', 3);
col_c = [c.accent; c.text];
for k = 1:2
    rk = acm_select_rev1(radio, path_gain, fd, max(in_t(k, :)));
    stairs(ax3, fd, rk.throughput_Mbps, '-', 'Color', col_c(k, :), 'LineWidth', 1.6);
end
text(ax3, 1, 272, 'No drone', 'FontName', c.font, 'FontSize', 8.5, 'Color', c.context, 'FontWeight', 'bold');
text(ax3, 1, 120, 'Drone 80 m out', 'FontName', c.font, 'FontSize', 8.5, 'Color', c.accent, 'FontWeight', 'bold');
text(ax3, 38, 200, sprintf('Drone 2 km out\n(on the no-drone line)'), 'FontName', c.font, 'FontSize', 8.5, 'Color', c.text, 'FontWeight', 'bold');
xlim(ax3, [0 60]); ylim(ax3, [0 280]);
xlabel(ax3, 'Fade depth (dB)'); ylabel(ax3, 'Throughput (Mbit/s)');
title(ax3, '(c) Throughput at peak interference', 'FontWeight', 'normal', 'FontSize', 10);
set(ax3, 'FontName', c.font, 'FontSize', 9, 'XColor', c.text, 'YColor', c.text); box(ax3, 'off');

k80 = M.crossing == lab(1) & M.fade_dB == 0;
k2 = M.crossing == lab(2);
viz_page_rev1(fig, ...
    sprintf("With adaptive modulation, a drone 80 m out costs the link one step (%d to %d Mbit/s) for %.1f s; one 2 km out matters only within %.1f dB of a step", ...
        M.Mbps_without_drone(k80), M.lowest_Mbps(k80), M.s_at_reduced_mode(k80), rise(2)), ...
    sprintf("Generic 40 km, 7400 MHz link, CommScope VHLP6-7W at both ends, Cambium PTP 820C NTIA radio, 30 MHz, ACM QPSK to 2048 QAM. Clear-sky receive level %.1f dBm at 2048 QAM, margin %.1f dB. Drone crossings at 15 mph in the beam, channel 8 UWB at -41.3 dBm/MHz.", ...
        rsl(end), clear_sky.margin_dB), ...
    "Source: nicklasorte/7GHz_UWB_NRPM, matlab/viz/viz13_fs_acm_rev1.m; radio thresholds, power, and throughput from the NTIA PTP 820C Specification Sheet (Rev08152018).", ...
    sprintf("Three panels for an adaptive-modulation fixed link. The clear-sky margin of 2048 QAM is %.1f dB; a drone 80 m out raises every threshold by %.1f dB and one 2 km out by %.1f dB. Throughput during the 80 m crossing drops one step in clear sky and further during deep fades. At the 2 km crossing's peak interference, throughput against fade depth matches the no-drone curve except within %.1f dB of each step.", ...
        clear_sky.margin_dB, rise(1), rise(2), rise(2)), ...
    "viz13_fs_acm", out_dir);
close(fig);
if any(M.s_at_reduced_mode(k2) > 0)
    fprintf('Note: the 2 km crossing changes the mode at some fade depth in the table.\n');
end
