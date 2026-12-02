%VIZ12_FSS_CROSSING_REV1 Figure: a drone flying into and out of the main beam of an FSS earth station.
%   ECC Report 327 Figure 42 receiver: 1.2 m dish, 31.5 dBi, 25 m high,
%   pointed north at 10 deg elevation, 7575 MHz (inside channel 8), RR
%   Appendix 7/8 pattern, NF 1.5 dB, 2 dB feeder loss. One drone with a
%   channel 8 UWB radio at the 15.519 average limit flies east to west at
%   15 mph. (a) side view along the pointing azimuth, (b) plan view at
%   400 ft, (c) I/N against time for each crossing.
%   Writes docs/figures/viz/viz12_fss_crossing.{png,pdf,alt.txt} and
%   docs/dow_results/fss_crossing.csv.

here = fileparts(mfilename('fullpath'));
addpath(fullfile(here, '..'));
out_dir = string(fullfile(here, '..', '..', 'docs', 'figures', 'viz'));
res_dir = fullfile(here, '..', '..', 'docs', 'dow_results');
if ~isfolder(res_dir), mkdir(res_dir); end
c = viz_colors_rev1();
p = uwb_fs_fss_params_rev1();

gain_fn = @(phi) rr_ap7_gain_rev1(phi, p.fss.diam_m, p.fss.f_MHz, p.fss.g_dBi);
rx = struct('h_m', p.fss.h_m, 'az_deg', 0, 'el_deg', p.fss.el_deg, 'f_MHz', p.fss.f_MHz, ...
    'k_factor', p.geo.k_factor, 're_km', p.geo.re_km);
budget = struct('eirp_dBm', p.uwb.eirp_dBm_MHz, 'pol_dB', 0, 'feeder_dB', p.fss.feeder_dB);
thr_long = p.fss.n_dBm_MHz + p.fss.in_long_dB;
thr_short = p.fss.n_dBm_MHz + p.fss.in_short_dB;
h_beam = p.drone.h_max_m;
y_reach = fzero(@(yk) p.fss.h_m + 1000 * yk * tand(p.fss.el_deg) + (1000 * yk)^2 / (2000 * p.geo.k_factor * p.geo.re_km) - h_beam, [0.01 5]);
y_low = fzero(@(yk) p.fss.h_m + 1000 * yk * tand(p.fss.el_deg) - 60, [0.01 5]);

y_cross = [y_low y_reach 0.25 1.5];
h_cross = [60 h_beam h_beam h_beam];
lab = [sprintf("%.0f m out, 60 m high", 1000 * y_low), sprintf("%.0f m out, 400 ft", 1000 * y_reach), ...
    "250 m out, 400 ft", "1.5 km out, 400 ft"];
t = -60:0.05:60;
x = p.drone.speed_mps * t / 1000;                   % km, west to east
n_c = numel(y_cross);
in_dB = zeros(n_c, numel(t)); dur_long = zeros(n_c, 1); dur_short = zeros(n_c, 1); in_peak = zeros(n_c, 1);
for k = 1:n_c
    i_k = fixed_victim_interference_rev1(rx, x, y_cross(k) * ones(size(t)), h_cross(k) * ones(size(t)), gain_fn, budget);
    in_dB(k, :) = i_k - p.fss.n_dBm_MHz;
    dur_long(k) = 0.05 * nnz(i_k > thr_long);
    dur_short(k) = 0.05 * nnz(i_k > thr_short);
    in_peak(k) = max(in_dB(k, :));
end
T = table(lab', y_cross', h_cross', in_peak, dur_long, dur_short, ...
    'VariableNames', {'crossing', 'y_km', 'h_m', 'peak_IN_dB', 's_above_long_term', 's_above_short_term'});
writetable(T, fullfile(res_dir, 'fss_crossing.csv'));
disp(T);
fprintf('Beam centreline reaches 400 ft at %.0f m and 60 m at %.0f m.\n', 1000 * y_reach, 1000 * y_low);

ys = linspace(0.005, 3, 1200); zs = linspace(0, 450, 901);
[YS, ZS] = meshgrid(ys, zs);
I_side = fixed_victim_interference_rev1(rx, zeros(size(YS)), YS, ZS, gain_fn, budget);
xp = linspace(-0.3, 0.3, 601); yp = linspace(0.005, 3, 1200);
[XP, YP] = meshgrid(xp, yp);
I_plan = fixed_victim_interference_rev1(rx, XP, YP, h_beam * ones(size(XP)), gain_fn, budget);
y_band_far = max(YS(I_side > thr_long & ZS <= h_beam));          % farthest exceedance at or below 400 ft (main beam or sidelobe)
fprintf('At or below 400 ft, the long-term region reaches %.0f m from the dish.\n', 1000 * y_band_far);

fig = figure('Visible', 'off', 'Units', 'inches', 'Position', [0 0 11 8.5], 'Color', 'w');
ax1 = axes(fig, 'Position', [0.07 0.50 0.40 0.20]); hold(ax1, 'on');
fill(ax1, [0 3 3 0], [0 0 h_beam h_beam], c.panel, 'EdgeColor', 'none');
contourf(ax1, YS, ZS, double(I_side > thr_long), [0.5 0.5], 'FaceColor', c.accent, 'LineColor', 'none');
contourf(ax1, YS, ZS, double(I_side > thr_short), [0.5 0.5], 'FaceColor', c.alert, 'LineColor', 'none');
plot(ax1, y_cross, h_cross, 'o', 'MarkerFaceColor', 'w', 'MarkerEdgeColor', c.text, 'LineWidth', 1.2);
plot(ax1, 0, p.fss.h_m, '^', 'MarkerFaceColor', c.text, 'MarkerEdgeColor', c.text);
yline(ax1, h_beam, '-', 'Color', c.text);
text(ax1, 2.95, h_beam - 25, 'Part 107 ceiling, 400 ft', 'HorizontalAlignment', 'right', 'FontName', c.font, 'FontSize', 9, 'Color', c.text);
xlim(ax1, [0 3]); ylim(ax1, [0 450]);
xlabel(ax1, 'Distance from the dish along its pointing azimuth (km)'); ylabel(ax1, 'Height (m)');
title(ax1, '(a) Side view: the beam climbs out of the drone band (vertical scale exaggerated)', 'FontWeight', 'normal', 'FontSize', 10);
set(ax1, 'FontName', c.font, 'FontSize', 9, 'XColor', c.text, 'YColor', c.text, 'Layer', 'top'); box(ax1, 'off');
ax2 = axes(fig, 'Position', [0.07 0.15 0.40 0.24]); hold(ax2, 'on');
contourf(ax2, YP, 1000 * XP, double(I_plan > thr_long), [0.5 0.5], 'FaceColor', c.accent, 'LineColor', 'none');
contourf(ax2, YP, 1000 * XP, double(I_plan > thr_short), [0.5 0.5], 'FaceColor', c.alert, 'LineColor', 'none');
for k = 2:4
    plot(ax2, [y_cross(k) y_cross(k)], [-300 300], '--', 'Color', c.text, 'LineWidth', 1);
    text(ax2, y_cross(k) + 0.04, 250 - 45 * (k - 2), lab(k), 'FontName', c.font, 'FontSize', 8.5, 'Color', c.text);
end
plot(ax2, 0, 0, '^', 'MarkerFaceColor', c.text, 'MarkerEdgeColor', c.text);
xlim(ax2, [0 3]); ylim(ax2, [-300 300]);
xlabel(ax2, 'Distance from the dish along its pointing azimuth (km)'); ylabel(ax2, 'Across the azimuth (m)');
title(ax2, '(b) Plan view at 400 ft: drone tracks cross the azimuth', 'FontWeight', 'normal', 'FontSize', 10);
set(ax2, 'FontName', c.font, 'FontSize', 9, 'XColor', c.text, 'YColor', c.text, 'Layer', 'top'); box(ax2, 'off');
ax3 = axes(fig, 'Position', [0.56 0.15 0.40 0.55]); hold(ax3, 'on');
cols = [c.alert; c.accent; c.text; c.context];
y_lab = label_positions_rev1(in_peak, 4);          % spread labels at least 4 dB apart
for k = 1:n_c
    plot(ax3, t, in_dB(k, :), '-', 'Color', cols(k, :), 'LineWidth', 1.8);
    text(ax3, 12, y_lab(k), sprintf('%s: %.0f s above -20 dB', lab(k), dur_long(k)), ...
        'FontName', c.font, 'FontSize', 8.5, 'Color', cols(k, :), 'FontWeight', 'bold');
end
yline(ax3, p.fss.in_long_dB, '--', 'Color', c.text);
yline(ax3, p.fss.in_short_dB, '--', 'Color', c.alert);
text(ax3, -58, p.fss.in_long_dB + 1.5, 'Long-term criterion, I/N = -20 dB (20% of time)', 'FontName', c.font, 'FontSize', 8.5, 'Color', c.text);
text(ax3, -58, p.fss.in_short_dB + 1.5, 'Short-term criterion (ECC), I/N = -1.33 dB (0.005%)', 'FontName', c.font, 'FontSize', 8.5, 'Color', c.alert);
xlim(ax3, [-60 60]); ylim(ax3, [-50 20]);
xlabel(ax3, 'Time from the azimuth crossing (s), drone at 15 mph'); ylabel(ax3, 'I/N at the receiver (dB)');
title(ax3, '(c) I/N as the drone crosses', 'FontWeight', 'normal', 'FontSize', 10);
set(ax3, 'FontName', c.font, 'FontSize', 9, 'XColor', c.text, 'YColor', c.text); box(ax3, 'off');

viz_page_rev1(fig, ...
    sprintf("A drone at 400 ft meets an FSS dish's beam only %.0f m out and crosses it in about %.0f s; below 400 ft the side lobes reach %.1f km", ...
        1000 * y_reach, dur_long(2), y_band_far), ...
    "ECC Report 327 Figure 42 receiver: 1.2 m dish, 31.5 dBi, 25 m high, pointed north at 10 deg, 7575 MHz, RR Appendix 7/8 pattern, NF 1.5 dB (N = -112.5 dBm/MHz), 2 dB feeder loss. One drone, channel 8 UWB at -41.3 dBm/MHz, 15 mph, free-space loss. Blue: I/N above -20 dB; purple: above -1.33 dB.", ...
    "Source: nicklasorte/7GHz_UWB_NRPM, matlab/viz/viz12_fss_crossing_rev1.m; receiver from ECC Report 327 Figure 42 and sec. 5.3.1.1; criteria from ITU-R S.1432-1 and ECC Report 327 Table 38.", ...
    sprintf("Three panels for a drone crossing the pointing azimuth of an FSS earth station. The region where one drone exceeds the long-term criterion follows the beam up and leaves the 400 ft band at about %.0f m. At that point a crossing at 15 mph is above the long-term criterion for %.0f s; 1.5 km out at 400 ft the drone stays below.", 1000 * y_reach, dur_long(2)), ...
    "viz12_fss_crossing", out_dir);
close(fig);
