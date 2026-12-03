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
lab = ["No clutter", "Clutter, none < 0.25 km", "Clutter, 0.25 km held", "Indoor, clutter"];
cols = [c.alert; c.accent; c.text; c.context];
sty = ["-", "-", "--", "-"];
rxs = ["Fixed link", "FSS earth station"];

fig = figure('Visible', 'off', 'Units', 'inches', 'Position', [0 0 11 8.5], 'Color', 'w');
pos = [0.07 0.15 0.26 0.55; 0.39 0.15 0.26 0.55];
for q = 1:2
    ax = axes(fig, 'Position', pos(q, :)); hold(ax, 'on');
    for k = 1:numel(cases)
        s = S(S.receiver == rxs(q) & S.scenario == cases(k), :);
        semilogx(ax, s.distance_km, s.IN_on_azimuth_dB, sty(k), 'Color', cols(k, :), 'LineWidth', 1.8);
        [~, i3] = min(abs(s.distance_km - 3));
        text(ax, 3.3, s.IN_on_azimuth_dB(i3) + 2.5, lab(k), 'FontName', c.font, 'FontSize', 8, 'Color', cols(k, :), 'FontWeight', 'bold');
    end
    set(ax, 'XScale', 'log');
    yline(ax, -20, '--', 'I/N -20 dB', 'Color', c.text, 'FontName', c.font, 'FontSize', 8, 'LabelHorizontalAlignment', 'left');
    xlim(ax, [0.03 35]); ylim(ax, [-90 0]);
    set(ax, 'XTick', [0.03 0.1 0.3 1 3 10 30], 'XTickLabel', {'0.03', '0.1', '0.3', '1', '3', '10', '30'});
    xlabel(ax, 'Distance from the receiver (km)'); ylabel(ax, 'I/N, long-term (dB)');
    title(ax, sprintf('(%c) One device at 1.5 m: %s', 'a' + q - 1, lower(rxs(q))), 'FontWeight', 'normal', 'FontSize', 10);
    set(ax, 'FontName', c.font, 'FontSize', 9, 'XColor', c.text, 'YColor', c.text); box(ax, 'off');
end
% (c) aggregate, long-term
ax3 = axes(fig, 'Position', [0.72 0.15 0.26 0.55]); hold(ax3, 'on');
L = A(A.criterion == "Long-term", :);
L.lbl = L.receiver + ": " + extractBefore(L.population + ",", ",") + ...
    replace(replace(L.population, "Handheld outdoors, 7/km^2", ""), "Indoor, 500/km^2", "") + " (" + L.short_path_rule + ")";
L.lbl = replace(L.lbl, " ()", "");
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

worst = L(L.receiver == "Fixed link" & L.short_path_rule == "none", :);
[~, iw] = max(worst.ci_high_dB);
dnc = D.farthest_km_at_or_above(D.receiver == "Fixed link" & D.scenario == "No clutter" & D.criterion == "Long-term");
viz_page_rev1(fig, ...
    sprintf("Ground UWB devices stay below the long-term criterion in aggregate (worst %.1f dB, indoor at the fixed link); one device in the open reaches it only on the link's azimuth, out to %.1f km", ...
        worst.ci_high_dB(iw), dnc), ...
    "Devices at 1.5 m, -41.3 dBm/MHz, active densities 7/km^2 handheld outdoors and 500/km^2 indoors (paper 1, ECC Report 327 via FiRa). ITM v1.4 over flat terrain with a free-space floor, ITU-R P.2108 clutter at the device end, ITU-R P.2109 building entry loss. No P.452.", ...
    "Source: nicklasorte/7GHz_UWB_NRPM, matlab/example_ground_uwb_rev1.m and viz/viz17_ground_uwb_rev1.m; ITM from nicklasorte/matlab_itm; P.2108 from nicklasorte/itu_p2108; P.2109 from nicklasorte/BEL_itu_p2109.", ...
    sprintf("Three panels. (a) and (b): long-term I/N from one ground device against distance for the fixed link and the FSS earth station, with no clutter, P.2108 clutter under two short-path rules, and indoors. Without clutter one device on the fixed link's azimuth reaches the -20 dB criterion out to %.1f km; with clutter it never does. (c): aggregate long-term I/N for handheld and indoor populations with 95%% intervals; the worst case is %.1f dB at the upper end of its interval.", dnc, worst.ci_high_dB(iw)), ...
    "viz17_ground_uwb", out_dir);
close(fig);
