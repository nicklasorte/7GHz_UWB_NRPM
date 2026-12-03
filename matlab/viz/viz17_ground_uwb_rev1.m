%VIZ17_GROUND_UWB_REV1 Figure: terrestrial UWB devices into the fixed link and FSS earth station.
%   Reads docs/dow_results/ground/*.csv from example_ground_uwb_rev1.m.
%   (a), (b) one device at 1.5 m on the receiver's azimuth, long-term
%   (ITM over flat terrain, 20% of time), with and without P.2108 clutter,
%   both short-path rules, and indoors; (c) aggregate long-term I/N
%   (median and 95% interval over location realizations) for each
%   population and short-path rule, against the criterion and the
%   10 dB and 20 dB apportionment levels.
%   Writes docs/figures/viz/viz17_ground_uwb.{png,pdf,alt.txt}.

here = fileparts(mfilename('fullpath'));
addpath(fullfile(here, '..'));
out_dir = string(fullfile(here, '..', '..', 'docs', 'figures', 'viz'));
res = fullfile(here, '..', '..', 'docs', 'dow_results', 'ground');
c = viz_colors_rev1();
S = readtable(fullfile(res, 'ground_single.csv'), 'TextType', 'string');
A = readtable(fullfile(res, 'ground_aggregate.csv'), 'TextType', 'string');
D = readtable(fullfile(res, 'ground_single_distances.csv'), 'TextType', 'string');
cases = ["No clutter", "Clutter 50%, no clutter < 0.25 km", "Clutter 50%, 0.25 km loss held", "Indoor (P.2109 traditional, median), clutter 50%"];
lab = ["No clutter", "Clutter (dashed: 0.25 km loss held)", "", "Indoor, clutter"];
labx = [0.5 0.6];                                             % label distance per panel, clear of the other lines
cols = [c.alert; c.accent; c.text; c.context];
sty = ["-", "-", "--", "-"];
rxs = ["Fixed link", "FSS earth station"];

fig = figure('Visible', 'off', 'Units', 'inches', 'Position', [0 0 11 8.5], 'Color', 'w');
pos = [0.06 0.15 0.25 0.55; 0.36 0.15 0.25 0.55];
for q = 1:2
    ax = axes(fig, 'Position', pos(q, :)); hold(ax, 'on');
    for k = 1:numel(cases)
        s = S(S.receiver == rxs(q) & S.scenario == cases(k), :);
        semilogx(ax, s.distance_km, s.IN_on_azimuth_dB, sty(k), 'Color', cols(k, :), 'LineWidth', 1.8);
        if lab(k) == "", continue; end
        [~, i3] = min(abs(s.distance_km - labx(q)));
        text(ax, labx(q) * 1.1, s.IN_on_azimuth_dB(i3) + 3, lab(k), 'FontName', c.font, 'FontSize', 8, 'Color', cols(k, :), 'FontWeight', 'bold');
    end
    set(ax, 'XScale', 'log');
    yline(ax, -20, '--', 'I/N -20 dB', 'Color', c.text, 'FontName', c.font, 'FontSize', 8, 'LabelHorizontalAlignment', 'left');
    xlim(ax, [0.03 35]); ylim(ax, [-90 0]);
    set(ax, 'XTick', [0.03 0.1 0.3 1 3 10 30], 'XTickLabel', {'0.03', '0.1', '0.3', '1', '3', '10', '30'});
    xlabel(ax, 'Distance from the receiver (km)'); ylabel(ax, 'I/N, long-term (dB)');
    title(ax, sprintf('(%c) One device at 1.5 m: %s', 'a' + q - 1, rxs(q)), 'FontWeight', 'normal', 'FontSize', 10);
    set(ax, 'FontName', c.font, 'FontSize', 9, 'XColor', c.text, 'YColor', c.text); box(ax, 'off');
end
% (c) aggregate, long-term
ax3 = axes(fig, 'Position', [0.80 0.15 0.18 0.55]); hold(ax3, 'on');
L = A(A.criterion == "Long-term", :);
short = replace(replace(replace(L.population, "Handheld outdoors, 7/km^2", "Handheld"), "Indoor, 500/km^2, traditional", "Indoor, trad."), ...
    "Indoor, 500/km^2, 50/50 mix", "Indoor, mix");
L.lbl = replace(replace(L.receiver, "Fixed link", "FS"), "FSS earth station", "FSS") + ": " + short + ...
    replace(replace(L.short_path_rule, "none", ""), "hold", ", held");
n = height(L);
for k = 1:n
    col = c.accent; if L.short_path_rule(k) == "hold", col = c.context; end
    plot(ax3, [L.ci_low_dB(k) L.ci_high_dB(k)], [k k], '-', 'Color', col, 'LineWidth', 2.5);
    plot(ax3, L.median_IN_dB(k), k, 'o', 'MarkerFaceColor', col, 'MarkerEdgeColor', 'w', 'MarkerSize', 6);
end
xline(ax3, -20, '-', 'Criterion', 'Color', c.text, 'FontName', c.font, 'FontSize', 8, 'LabelVerticalAlignment', 'bottom');
xline(ax3, -30, ':', '10 dB apport.', 'Color', c.text, 'FontName', c.font, 'FontSize', 8, 'LabelVerticalAlignment', 'bottom');
xline(ax3, -40, ':', '20 dB', 'Color', c.text, 'FontName', c.font, 'FontSize', 8, 'LabelVerticalAlignment', 'bottom');
set(ax3, 'YTick', 1:n, 'YTickLabel', L.lbl, 'YDir', 'reverse', 'FontName', c.font, 'FontSize', 7, 'XColor', c.text, 'YColor', c.text);
ylim(ax3, [0.4 n + 0.6]); xlim(ax3, [-75 -10]);
xlabel(ax3, 'Aggregate I/N, long-term (dB)', 'FontSize', 9);
title(ax3, '(c) Ground devices in aggregate', 'FontWeight', 'normal', 'FontSize', 10);
box(ax3, 'off');

[~, iw] = max(L.ci_high_dB);                                % worst case over every receiver, population, and rule
worst = L(iw, :);
held = L(L.short_path_rule == "hold", :);
over = L(L.ci_high_dB >= -20, :);
dnc = D.farthest_km_at_or_above(D.receiver == "Fixed link" & D.scenario == "No clutter" & D.criterion == "Long-term");
viz_page_rev1(fig, ...
    sprintf("Ground UWB devices legal today can reach the long-term criterion at the FSS earth station (up to %.1f dB, indoor) when nearby devices get no clutter loss; holding the 0.25 km loss puts every case at least %.1f dB below", ...
        worst.ci_high_dB, -20 - max(held.ci_high_dB)), ...
    "Devices at 1.5 m, -41.3 dBm/MHz, active densities 7/km^2 handheld outdoors and 500/km^2 indoors (paper 1, ECC Report 327 via FiRa). ITM v1.4 over flat terrain with a free-space floor, ITU-R P.2108 clutter at the device end (two rules below 0.25 km), ITU-R P.2109 building entry loss. No P.452.", ...
    "Source: nicklasorte/7GHz_UWB_NRPM, matlab/example_ground_uwb_rev1.m and viz/viz17_ground_uwb_rev1.m; ITM from nicklasorte/matlab_itm; P.2108 from nicklasorte/itu_p2108; P.2109 from nicklasorte/BEL_itu_p2109.", ...
    sprintf("Three panels. (a) and (b): long-term I/N from one ground device against distance for the fixed link and the FSS earth station, with no clutter, P.2108 clutter under two short-path rules, and indoors. Without clutter one device on the fixed link's azimuth reaches the -20 dB criterion out to %.1f km; with clutter it never does. (c): aggregate long-term I/N with 95%% intervals; %d of %d cases reach the criterion at the upper end of their interval, all with no clutter loss below 0.25 km; the worst is %.1f dB.", ...
        dnc, height(over), height(L), worst.ci_high_dB), ...
    "viz17_ground_uwb", out_dir);
close(fig);
