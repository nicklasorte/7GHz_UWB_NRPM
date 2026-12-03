%VIZ15_FS_APPROACH_REV1 Figure: a UWB drone flying toward the fixed-link receiver, along and across the beam.
%   Same generic 40 km link as viz11-13 (7400 MHz, CommScope VHLP6-7W,
%   receiver at 55 m) and the Cambium PTP 820C NTIA radio running ACM.
%   (a) I/N against distance from the receiver for a drone flying in along
%       the link: on the beam centreline, and at fixed heights of 60 m and
%       the 14 CFR 107 ceiling (122 m).
%   (b) I/N against lateral offset as the drone flies across the link path
%       at 80 m, 500 m, and 2 km from the receiver.
%   (c) Throughput against distance on the centreline, clear sky and in fades.
%   Writes docs/figures/viz/viz15_fs_approach.{png,pdf,alt.txt} and
%   docs/dow_results/approach_along_beam.csv, approach_lateral.csv,
%   approach_metrics.csv.

here = fileparts(mfilename('fullpath'));
addpath(fullfile(here, '..'));
out_dir = string(fullfile(here, '..', '..', 'docs', 'figures', 'viz'));
res_dir = fullfile(here, '..', '..', 'docs', 'dow_results');
if ~isfolder(res_dir), mkdir(res_dir); end
c = viz_colors_rev1();
p = uwb_fs_fss_params_rev1();
radio = p.fs.radio;

%% Wanted link (same budget as viz13)
lambda_m = 299.792458 / p.fs.f_MHz;
den = 7.5;                                                % g/m^3, ITU-R P.835 mean annual reference atmosphere
e_hPa = den * (15 + 273.15) / 216.7;                      % water vapour pressure, ITU-R P.453 eq. 4
L_gas = gaspl(1000 * p.fs.link_km, 1e6 * p.fs.f_MHz, 15, 100 * (1013.25 - e_hPa), den);
path_gain = 2 * p.fs.g_dBi - fspl(1000 * p.fs.link_km, lambda_m) - L_gas - 2 * p.fs.feeder_dB;
d_ff_m = 2 * p.fs.diam_m^2 / lambda_m;                    % antenna far-field distance, 2 D^2 / lambda

%% (a) Along the link
x = logspace(log10(0.03), log10(10), 600);               % km from the receiver
h_paths = [NaN 60 p.drone.h_max_m];
path_lab = ["On the beam centreline", "At 60 m height", sprintf("At %.0f m (Part 107 ceiling)", p.drone.h_max_m)];
in_a = zeros(numel(h_paths), numel(x));
for k = 1:numel(h_paths)
    in_a(k, :) = fs_drone_approach_rev1(x, 0, h_paths(k)).in_dB;
end
fades = [0 20 30];
mbps = zeros(numel(fades), numel(x));
base = acm_select_rev1(radio, path_gain, fades, -inf);
for f = 1:numel(fades)
    mbps(f, :) = acm_select_rev1(radio, path_gain, fades(f), in_a(1, :)).throughput_Mbps;
end
TA = array2table([x(:) in_a.' mbps.'], 'VariableNames', ...
    {'range_km', 'IN_centreline_dB', 'IN_60m_dB', 'IN_122m_dB', 'Mbps_clear_sky', 'Mbps_fade_20dB', 'Mbps_fade_30dB'});
writetable(TA, fullfile(res_dir, 'approach_along_beam.csv'));

%% (b) Across the link
y = -400:1:400;                                           % m, lateral offset
x_lat = [0.08 0.5 2];
lat_lab = ["80 m out", "500 m out", "2 km out"];
in_b = zeros(numel(x_lat), numel(y));
for k = 1:numel(x_lat)
    in_b(k, :) = fs_drone_approach_rev1(x_lat(k), y, NaN).in_dB;
end
TB = array2table([y(:) in_b.'], 'VariableNames', {'lateral_m', 'IN_80m_out_dB', 'IN_500m_out_dB', 'IN_2km_out_dB'});
writetable(TB, fullfile(res_dir, 'approach_lateral.csv'));

%% Metrics: where each threshold is first reached, flying in from 10 km
% first_reach: interpolate in log range between the last point below and the first point at or above the level
first_reach = @(v, lev) local_first_reach(x, v, lev);
lev = [-20 -6 0];
rows = {};
for k = 1:numel(h_paths)
    for j = 1:numel(lev)
        rows{end + 1, 1} = table(path_lab(k), sprintf("I/N reaches %+d dB", lev(j)), 1000 * first_reach(in_a(k, :), lev(j)), ...
            'VariableNames', {'path', 'event', 'range_m'}); %#ok<SAGROW> small table built once
    end
end
for f = 1:numel(fades)
    drop = 1000 * first_reach(-(mbps(f, :) - base.throughput_Mbps(f)), 0.5);   % first range where throughput falls
    rows{end + 1, 1} = table(path_lab(1), sprintf("Throughput first drops, %d dB fade (%s)", fades(f), base.mode(f)), drop, ...
        'VariableNames', {'path', 'event', 'range_m'}); %#ok<SAGROW>
end
for k = 1:numel(x_lat)
    w = y(in_b(k, :) >= -20);
    half = NaN; if ~isempty(w), half = max(abs(w)); end
    rows{end + 1, 1} = table("Across the link, " + lat_lab(k), "Half-width where I/N >= -20 dB", half, ...
        'VariableNames', {'path', 'event', 'range_m'}); %#ok<SAGROW>
end
M = vertcat(rows{:});
writetable(M, fullfile(res_dir, 'approach_metrics.csv'));
disp(M);
% check: on the centreline in free space, I/N rises 20*log10(2) = 6.02 dB per halving of range
chk = fs_drone_approach_rev1([4 2], 0, NaN).in_dB;
assert(abs(diff(chk) - 20 * log10(2)) < 0.02, 'viz15:check', 'Centreline I/N does not rise 6.02 dB per halving.');

%% Figure
fig = figure('Visible', 'off', 'Units', 'inches', 'Position', [0 0 11 8.5], 'Color', 'w');
cols = [c.accent; c.text; c.context];
% (a)
ax1 = axes(fig, 'Position', [0.07 0.15 0.27 0.55]); hold(ax1, 'on');
patch(ax1, [0.03 d_ff_m / 1000 d_ff_m / 1000 0.03], [-60 -60 40 40], c.context, 'FaceAlpha', 0.12, 'EdgeColor', 'none');
text(ax1, 0.15, -52, sprintf('Inside %.0f m:\nupper bound', d_ff_m), 'FontName', c.font, 'FontSize', 8, 'Color', c.text);
for k = numel(h_paths):-1:1
    semilogx(ax1, x, in_a(k, :), '-', 'Color', cols(k, :), 'LineWidth', 1.8 + 0.6 * (k == 1));
end
set(ax1, 'XScale', 'log', 'XDir', 'reverse');
yline(ax1, -20, '--', 'I/N -20 dB', 'Color', c.text, 'FontName', c.font, 'FontSize', 8, 'LabelHorizontalAlignment', 'right', 'LabelVerticalAlignment', 'bottom');
yline(ax1, -6, ':', 'I/N -6 dB', 'Color', c.text, 'FontName', c.font, 'FontSize', 8, 'LabelHorizontalAlignment', 'right', 'LabelVerticalAlignment', 'bottom');
r20 = M.range_m(M.path == path_lab(1) & M.event == "I/N reaches -20 dB");
plot(ax1, r20 / 1000, -20, 'o', 'MarkerFaceColor', c.accent, 'MarkerEdgeColor', 'w', 'MarkerSize', 7);
text(ax1, r20 / 1000 * 0.95, -25, sprintf('%.1f km', r20 / 1000), 'FontName', c.font, 'FontSize', 8.5, 'Color', c.accent, 'FontWeight', 'bold');
text(ax1, 0.35, 12, 'Centreline', 'FontName', c.font, 'FontSize', 8.5, 'Color', c.accent, 'FontWeight', 'bold');
text(ax1, 1.2, -26, '122 m', 'FontName', c.font, 'FontSize', 8.5, 'Color', c.context, 'FontWeight', 'bold');
text(ax1, 0.4, 6, '60 m', 'FontName', c.font, 'FontSize', 8.5, 'Color', c.text, 'FontWeight', 'bold');
xlim(ax1, [0.03 10]); ylim(ax1, [-60 40]);
set(ax1, 'XTick', [0.03 0.1 0.3 1 3 10], 'XTickLabel', {'0.03', '0.1', '0.3', '1', '3', '10'});
xlabel(ax1, 'Distance from the receiver (km), flying in'); ylabel(ax1, 'I/N (dB)');
title(ax1, '(a) Flying in along the link', 'FontWeight', 'normal', 'FontSize', 10);
set(ax1, 'FontName', c.font, 'FontSize', 9, 'XColor', c.text, 'YColor', c.text); box(ax1, 'off');
% (b)
ax2 = axes(fig, 'Position', [0.40 0.15 0.25 0.55]); hold(ax2, 'on');
for k = 1:numel(x_lat)
    plot(ax2, y, in_b(k, :), '-', 'Color', cols(k, :), 'LineWidth', 1.8);
    [pk, ip] = max(in_b(k, :));
    text(ax2, y(ip) + 12, pk + 1.5, lat_lab(k), 'FontName', c.font, 'FontSize', 8.5, 'Color', cols(k, :), 'FontWeight', 'bold');
end
yline(ax2, -20, '--', 'Color', c.text);
xlim(ax2, [-400 400]); ylim(ax2, [-60 40]);
xlabel(ax2, 'Offset from the link path (m)'); ylabel(ax2, 'I/N (dB)');
title(ax2, '(b) Flying across the link at beam height', 'FontWeight', 'normal', 'FontSize', 10);
set(ax2, 'FontName', c.font, 'FontSize', 9, 'XColor', c.text, 'YColor', c.text); box(ax2, 'off');
% (c)
ax3 = axes(fig, 'Position', [0.72 0.15 0.25 0.55]); hold(ax3, 'on');
colf = [c.accent; c.text; c.alert];
for f = 1:numel(fades)
    stairs(ax3, x, mbps(f, :), '-', 'Color', colf(f, :), 'LineWidth', 1.8);
    text(ax3, 9, base.throughput_Mbps(f) + 9, sprintf('%d dB fade', fades(f)), 'FontName', c.font, 'FontSize', 8.5, ...
        'Color', colf(f, :), 'FontWeight', 'bold');
end
patch(ax3, [0.03 d_ff_m / 1000 d_ff_m / 1000 0.03], [0 0 280 280], c.context, 'FaceAlpha', 0.12, 'EdgeColor', 'none');
set(ax3, 'XScale', 'log', 'XDir', 'reverse');
xlim(ax3, [0.03 10]); ylim(ax3, [0 280]);
set(ax3, 'XTick', [0.03 0.1 0.3 1 3 10], 'XTickLabel', {'0.03', '0.1', '0.3', '1', '3', '10'});
xlabel(ax3, 'Distance from the receiver (km), flying in'); ylabel(ax3, 'Throughput (Mbit/s)');
title(ax3, '(c) Throughput, drone on the centreline', 'FontWeight', 'normal', 'FontSize', 10);
set(ax3, 'FontName', c.font, 'FontSize', 9, 'XColor', c.text, 'YColor', c.text); box(ax3, 'off');

d0 = M.range_m(M.path == path_lab(1) & startsWith(M.event, "Throughput first drops, 0 dB"));
d30 = M.range_m(M.path == path_lab(1) & startsWith(M.event, "Throughput first drops, 30 dB"));
viz_page_rev1(fig, ...
    sprintf("A drone in the beam meets I/N = -20 dB %.1f km out, but the link loses throughput only inside %.0f m in clear sky (%.0f m in a 30 dB fade)", ...
        r20 / 1000, d0, d30), ...
    sprintf("Generic 40 km, 7400 MHz link, CommScope VHLP6-7W, receiver at 55 m, Cambium PTP 820C NTIA radio with ACM. Channel 8 UWB at -41.3 dBm/MHz. Free space; far-field antenna gain, an upper bound inside %.0f m.", d_ff_m), ...
    "Source: nicklasorte/7GHz_UWB_NRPM, matlab/viz/viz15_fs_approach_rev1.m and fs_drone_approach_rev1.m; radio from the NTIA PTP 820C Specification Sheet (Rev08152018).", ...
    sprintf("Three panels. (a) I/N rises as a drone flies toward the receiver; on the beam centreline it reaches -20 dB %.1f km out, while at 60 m and 122 m height it stays far lower once it climbs out of the beam. (b) Flying across the link, I/N peaks on the link path and is above -20 dB only within a few metres to tens of metres of it. (c) On the centreline, throughput first drops %.0f m from the receiver in clear sky and %.0f m out in a 30 dB fade.", ...
        r20 / 1000, d0, d30), ...
    "viz15_fs_approach", out_dir);
close(fig);

function r = local_first_reach(x, v, lev)
%LOCAL_FIRST_REACH Largest range (x sorted ascending) at which v first reaches lev, flying in from max(x).
% interp1 on the bracketing pair in log range; NaN if never reached.
k = find(v >= lev, 1, 'last');
if isempty(k), r = NaN; return; end
if k == numel(x), r = x(end); return; end
r = 10^interp1(v([k + 1 k]), log10(x([k + 1 k])), lev);
end
