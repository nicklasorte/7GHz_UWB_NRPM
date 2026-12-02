%VIZ11_FS_CROSSING_REV1 Figure: a drone flying into and out of the main beam of a fixed point-to-point link.
%   Generic smooth-earth link, 40 km, both ends 55 m high, commercial
%   equipment (CommScope VHLP6-7W 1.8 m antenna, Aviat WTM 4100 7 GHz
%   all-outdoor radio). One drone with a channel 8 UWB radio at the
%   15.519 average limit flies straight across the link at 15 mph.
%   (a) side view along the link, (b) plan view at the drone's height,
%   (c) I/N at the receiver against time for each crossing.
%   Writes docs/figures/viz/viz11_fs_crossing.{png,pdf,alt.txt} and
%   docs/dow_results/fs_crossing.csv.

here = fileparts(mfilename('fullpath'));
addpath(fullfile(here, '..'));
out_dir = string(fullfile(here, '..', '..', 'docs', 'figures', 'viz'));
res_dir = fullfile(here, '..', '..', 'docs', 'dow_results');
if ~isfolder(res_dir), mkdir(res_dir); end
c = viz_colors_rev1();
p = uwb_fs_fss_params_rev1();

lambda_m = 299.792458 / p.fs.f_MHz;
eff = 10^(p.fs.g_dBi / 10) / (pi * p.fs.diam_m / lambda_m)^2;     % so that Gmax equals the datasheet gain
gain_fn = @(phi) f699_gain_rev1(phi, p.fs.diam_m, p.fs.f_MHz, eff);
ae_km = p.geo.k_factor * p.geo.re_km;
rx = struct('h_m', p.fs.h_m, 'az_deg', 90, 'el_deg', -rad2deg(p.fs.link_km / (2 * ae_km)), ...
    'f_MHz', p.fs.f_MHz, 'k_factor', p.geo.k_factor, 're_km', p.geo.re_km);   % points at the far end, 55 m high
budget = struct('eirp_dBm', p.uwb.eirp_dBm_MHz, 'pol_dB', 0, 'feeder_dB', p.fs.feeder_dB);
thr_long = p.fs.n_dBm_MHz + p.fs.in_long_dB;
thr_short = p.fs.n_dBm_MHz + p.fs.in_short_dB;
in_of = @(i) i - p.fs.n_dBm_MHz;

% Crossings: north-to-south tracks across the link, on the beam centreline or at 400 ft
h_bore = @(xk) p.fs.h_m + 1000 * xk * tand(rx.el_deg) + (1000 * xk).^2 / (2000 * ae_km);   % boresight height above ground
x_cross = [0.08 2 6 2];
h_cross = [h_bore(0.08) h_bore(2) h_bore(6) p.drone.h_max_m];
lab = ["80 m out, in the beam", "2 km out, in the beam", "6 km out, in the beam", "2 km out, at 400 ft"];
t = -60:0.05:60;                                    % s
y = -p.drone.speed_mps * t / 1000;                  % km, north to south
n_c = numel(x_cross);
in_dB = zeros(n_c, numel(t));
dur_long = zeros(n_c, 1); dur_short = zeros(n_c, 1); in_peak = zeros(n_c, 1);
for k = 1:n_c
    i_k = fixed_victim_interference_rev1(rx, x_cross(k) * ones(size(t)), y, h_cross(k) * ones(size(t)), gain_fn, budget);
    in_dB(k, :) = in_of(i_k);
    dur_long(k) = 0.05 * nnz(i_k > thr_long);
    dur_short(k) = 0.05 * nnz(i_k > thr_short);
    in_peak(k) = max(in_dB(k, :));
end
T = table(lab', x_cross', h_cross', in_peak, dur_long, dur_short, ...
    'VariableNames', {'crossing', 'x_km', 'h_m', 'peak_IN_dB', 's_above_long_term', 's_above_short_term'});
writetable(T, fullfile(res_dir, 'fs_crossing.csv'));
disp(T);

% Fields for the side and plan views
xs = linspace(0.02, 12, 1200); zs = linspace(0, 160, 641);
[XS, ZS] = meshgrid(xs, zs);
I_side = fixed_victim_interference_rev1(rx, XS, zeros(size(XS)), ZS, gain_fn, budget);
xp = linspace(0.02, 12, 1200); yp = linspace(-0.25, 0.25, 501);
[XP, YP] = meshgrid(xp, yp);
I_plan = fixed_victim_interference_rev1(rx, XP, YP, h_bore(XP), gain_fn, budget);   % drone at the beam height for each distance
far_long = max(XP(I_plan > thr_long)); far_short = max(XP(I_plan > thr_short));
band = I_side > thr_long & ZS >= p.drone.h_max_m - 1 & ZS <= p.drone.h_max_m;   % region touches the 400 ft ceiling
x_ceil = [min(XS(band)) max(XS(band))];
fprintf('Long-term region reaches the 400 ft ceiling from %.1f km to %.1f km.\n', x_ceil(1), x_ceil(2));
w2 = 1000 * (max(YP(I_plan > thr_long & abs(XP - 2) < 0.006)) - min(YP(I_plan > thr_long & abs(XP - 2) < 0.006)));
fprintf('Long-term region along the beam out to %.1f km (plot limit 12 km); width at 2 km %.0f m; short-term out to %.2f km.\n', ...
    far_long, w2, far_short);

fig = figure('Visible', 'off', 'Units', 'inches', 'Position', [0 0 11 8.5], 'Color', 'w');
% (a) side view
ax1 = axes(fig, 'Position', [0.07 0.50 0.40 0.20]); hold(ax1, 'on');
fill(ax1, [0 12 12 0], [0 0 p.drone.h_max_m p.drone.h_max_m], c.panel, 'EdgeColor', 'none');
contourf(ax1, XS, ZS, double(I_side > thr_long), [0.5 0.5], 'FaceColor', c.accent, 'LineColor', 'none');
contourf(ax1, XS, ZS, double(I_side > thr_short), [0.5 0.5], 'FaceColor', c.alert, 'LineColor', 'none');
plot(ax1, x_cross, h_cross, 'o', 'MarkerFaceColor', 'w', 'MarkerEdgeColor', c.text, 'LineWidth', 1.2);
plot(ax1, 0, p.fs.h_m, '^', 'MarkerFaceColor', c.text, 'MarkerEdgeColor', c.text);
yline(ax1, p.drone.h_max_m, '-', 'Color', c.text);
text(ax1, 11.8, p.drone.h_max_m + 8, 'Part 107 ceiling, 400 ft', 'HorizontalAlignment', 'right', 'FontName', c.font, 'FontSize', 9, 'Color', c.text);
text(ax1, 0.3, p.fs.h_m + 22, 'Receiver, 55 m', 'FontName', c.font, 'FontSize', 9, 'Color', c.text);
xlim(ax1, [0 12]); ylim(ax1, [0 160]);
xlabel(ax1, 'Distance from the receiver along the link (km)'); ylabel(ax1, 'Height (m)');
title(ax1, '(a) Side view: the beam runs at drone height (vertical scale exaggerated)', 'FontWeight', 'normal', 'FontSize', 10);
set(ax1, 'FontName', c.font, 'FontSize', 9, 'XColor', c.text, 'YColor', c.text, 'Layer', 'top'); box(ax1, 'off');
% (b) plan view at 55 m
ax2 = axes(fig, 'Position', [0.07 0.15 0.40 0.24]); hold(ax2, 'on');
contourf(ax2, XP, 1000 * YP, double(I_plan > thr_long), [0.5 0.5], 'FaceColor', c.accent, 'LineColor', 'none');
contourf(ax2, XP, 1000 * YP, double(I_plan > thr_short), [0.5 0.5], 'FaceColor', c.alert, 'LineColor', 'none');
for k = 1:3
    plot(ax2, [x_cross(k) x_cross(k)], [250 -250], '--', 'Color', c.text, 'LineWidth', 1);
    text(ax2, x_cross(k) + 0.12, 220 - 40 * (k - 1), lab(k), 'FontName', c.font, 'FontSize', 8.5, 'Color', c.text);
end
plot(ax2, 0, 0, '^', 'MarkerFaceColor', c.text, 'MarkerEdgeColor', c.text);
xlim(ax2, [0 12]); ylim(ax2, [-250 250]);
xlabel(ax2, 'Distance from the receiver along the link (km)'); ylabel(ax2, 'Across the link (m)');
title(ax2, '(b) Plan view at beam height: drone tracks cross the beam', 'FontWeight', 'normal', 'FontSize', 10);
set(ax2, 'FontName', c.font, 'FontSize', 9, 'XColor', c.text, 'YColor', c.text, 'Layer', 'top'); box(ax2, 'off');
% (c) I/N against time
ax3 = axes(fig, 'Position', [0.56 0.15 0.40 0.55]); hold(ax3, 'on');
cols = [c.alert; c.accent; c.text; c.context];
y_lab = label_positions_rev1(in_peak, 5);          % spread labels at least 5 dB apart
for k = 1:n_c
    plot(ax3, t, in_dB(k, :), '-', 'Color', cols(k, :), 'LineWidth', 1.8);
    text(ax3, 12, y_lab(k), sprintf('%s: %.0f s above -20 dB', lab(k), dur_long(k)), ...
        'FontName', c.font, 'FontSize', 8.5, 'Color', cols(k, :), 'FontWeight', 'bold');
end
yline(ax3, p.fs.in_long_dB, '--', 'Color', c.text);
yline(ax3, p.fs.in_short_dB, '--', 'Color', c.alert);
text(ax3, -58, p.fs.in_long_dB + 1.5, 'Long-term criterion, I/N = -20 dB (20% of time)', 'FontName', c.font, 'FontSize', 8.5, 'Color', c.text);
text(ax3, -58, p.fs.in_short_dB + 1.5, 'Short-term criterion, I/N = +19 dB (0.00045% of time)', 'FontName', c.font, 'FontSize', 8.5, 'Color', c.alert);
xlim(ax3, [-60 60]); ylim(ax3, [-70 50]);
xlabel(ax3, 'Time from the beam centre (s), drone at 15 mph'); ylabel(ax3, 'I/N at the receiver (dB)');
title(ax3, '(c) I/N as the drone crosses', 'FontWeight', 'normal', 'FontSize', 10);
set(ax3, 'FontName', c.font, 'FontSize', 9, 'XColor', c.text, 'YColor', c.text); box(ax3, 'off');

viz_page_rev1(fig, ...
    sprintf("A drone crossing a fixed link's beam is above the long-term criterion for %.0f-%.0f s, and from %.1f to %.1f km out the beam fills the whole drone band", ...
        min(dur_long(1:3)), max(dur_long(1:3)), x_ceil(1), x_ceil(2)), ...
    sprintf("Generic 40 km link over smooth earth, both ends 55 m high, CommScope VHLP6-7W 1.8 m antenna (40.1 dBi, ITU-R F.699 envelope), all-outdoor radio, N = -109 dBm/MHz, 7400 MHz. One drone, channel 8 UWB at -41.3 dBm/MHz, 15 mph, free-space loss. Blue: I/N above -20 dB; purple: above +19 dB."), ...
    "Source: nicklasorte/7GHz_UWB_NRPM, matlab/viz/viz11_fs_crossing_rev1.m; criteria from ITU-R F.758-8 Table 4 and ECC Report 251 sec. 2.1.1; antenna from the CommScope VHLP6-7W datasheet.", ...
    sprintf("Three panels for a drone crossing a fixed point-to-point link. Side and plan views show the region where one drone exceeds the long-term criterion following the beam near 55 m height out to about %.1f km. The region reaches the 400 ft ceiling from %.1f to %.1f km. I/N against time: at 80 m the drone exceeds the short-term criterion for %.1f s; at 2 km in the beam it exceeds the long-term criterion for %.0f s; at 2 km and 400 ft it stays below.", far_long, x_ceil(1), x_ceil(2), dur_short(1), dur_long(2)), ...
    "viz11_fs_crossing", out_dir);
close(fig);
