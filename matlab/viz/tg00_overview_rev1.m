%TG00_OVERVIEW_REV1 Paper 2 Figure 7 (ground UWB devices), split into one figure per receiver.
%   (a) one device at 1.5 m on the receiver's azimuth, long-term (ITM over flat
%   terrain, 20% of time): no clutter, P.2108 clutter under both short-path
%   rules, and indoors; (b) the receiver's aggregate long-term I/N (median and
%   95% interval over location realizations) for each population and rule.
%   Reads docs/dow_results/ground/ (example_ground_uwb_rev1.m), the same files
%   as viz17_ground_uwb_rev1.m.
[c, ~, ~, out_dir] = tg_setup_rev1();
res = fullfile(fileparts(mfilename('fullpath')), '..', '..', 'docs', 'dow_results', 'ground');
S = readtable(fullfile(res, 'ground_single.csv'), 'TextType', 'string');
A = readtable(fullfile(res, 'ground_aggregate.csv'), 'TextType', 'string');
Dd = readtable(fullfile(res, 'ground_single_distances.csv'), 'TextType', 'string');
cases = ["No clutter", "Clutter 50%, no clutter < 0.25 km", "Clutter 50%, 0.25 km loss held", "Indoor (P.2109 traditional, median), clutter 50%"];
lab = ["No clutter", "Clutter, no clutter loss < 0.25 km", "Clutter, 0.25 km loss held", "Indoor, clutter"];
cols = [c.alert; c.accent; c.text; c.context]; sty = ["-", "-", "--", "-"];
rxs = ["Fixed link", "FSS earth station"]; nml = ["fixed link", "FSS earth station"]; stem = ["fs", "fss"];
for q = 1:2
    fig = figure('Visible', 'off', 'Units', 'inches', 'Position', [0 0 11 8.5], 'Color', 'w');
    ax = tg_axes_rev1(fig, [0.08 0.15 0.48 0.52], c, '(a) One device at 1.5 m on the azimuth', 'Distance from the receiver (km)', 'I/N, long-term (dB)');
    for k = 1:numel(cases)
        s = S(S.receiver == rxs(q) & S.scenario == cases(k), :);
        semilogx(ax, s.distance_km, s.IN_on_azimuth_dB, sty(k), 'Color', cols(k, :), 'LineWidth', 2);
        yk = -70 - 5.5 * (k - 1);                                 % key block, lower left, below the curves
        semilogx(ax, [0.035 0.06], [yk yk], sty(k), 'Color', cols(k, :), 'LineWidth', 2);
        text(ax, 0.065, yk, lab(k), 'FontName', c.font, 'FontSize', 9.5, 'Color', cols(k, :), 'FontWeight', 'bold');
    end
    yline(ax, -20, '--', 'I/N -20 dB', 'Color', c.text, 'FontName', c.font, 'FontSize', 9, 'LabelHorizontalAlignment', 'right');
    set(ax, 'XScale', 'log', 'XTick', [0.03 0.1 0.3 1 3 10 30], 'XTickLabel', {'0.03', '0.1', '0.3', '1', '3', '10', '30'});
    xlim(ax, [0.03 35]); ylim(ax, [-90 0]);
    L = A(A.criterion == "Long-term" & A.receiver == rxs(q) & A.propagation == "ITM", :);
    short = replace(replace(replace(L.population, "Handheld outdoors, 7/km^2", "Handheld"), "Indoor, 500/km^2, traditional", "Indoor, traditional"), ...
        "Indoor, 500/km^2, 50/50 mix", "Indoor, 50/50 mix");
    L.lbl = short + replace(replace(L.short_path_rule, "none", ", no clutter < 0.25 km"), "hold", ", 0.25 km held");
    ax3 = tg_axes_rev1(fig, [0.80 0.15 0.17 0.52], c, '(b) In aggregate', 'Aggregate I/N, long-term (dB)', '');
    n = height(L);
    for k = 1:n
        col = c.accent; if L.short_path_rule(k) == "hold", col = c.context; end
        plot(ax3, [L.ci_low_dB(k) L.ci_high_dB(k)], [k k], '-', 'Color', col, 'LineWidth', 3);
        plot(ax3, L.median_IN_dB(k), k, 'o', 'MarkerFaceColor', col, 'MarkerEdgeColor', 'w', 'MarkerSize', 7);
    end
    xline(ax3, -20, '-', 'Criterion', 'Color', c.text, 'FontName', c.font, 'FontSize', 8, 'LabelVerticalAlignment', 'bottom');
    set(ax3, 'YTick', 1:n, 'YTickLabel', L.lbl, 'YDir', 'reverse', 'FontSize', 9); ylim(ax3, [0.4 n + 0.6]); xlim(ax3, [-75 -10]);
    dnc = Dd.farthest_km_at_or_above(Dd.receiver == rxs(q) & Dd.scenario == "No clutter" & Dd.criterion == "Long-term");
    w = max(L.ci_high_dB); wh = max(L.ci_high_dB(L.short_path_rule == "hold"));
    if dnc >= 1, dtxt = sprintf("%.1f km", dnc); else, dtxt = sprintf("%.0f m", 1000 * dnc); end
    if abs(w + 20) < 0.3                                          % within the run's +/-0.3 dB noise
        hl = sprintf("Without clutter one device reaches the %s's -20 dB criterion out to %s; in aggregate the worst case sits at the criterion (%.1f dB), and %.1f dB once the 0.25 km clutter loss is held", nml(q), dtxt, w, wh);
    elseif w >= -20
        hl = sprintf("Without clutter one device reaches the %s's -20 dB criterion out to %s; in aggregate the worst case reaches %.1f dB, and %.1f dB once the 0.25 km clutter loss is held", nml(q), dtxt, w, wh);
    else
        hl = sprintf("Without clutter one device reaches the %s's -20 dB criterion out to %s; in aggregate every case stays below it, at worst %.1f dB", nml(q), dtxt, w);
    end
    tg_page_rev1(fig, hl, ...
        sprintf("%s. Devices at 1.5 m, -41.3 dBm/MHz, densities 7/km^2 handheld outdoors and 500/km^2 indoors (coded as active). ITM v1.4 over flat terrain with a free-space floor, P.2108 clutter at the device end, P.2109 building entry loss. Paper 2 Figure 7, this receiver only.", rxs(q)), ...
        "Source: nicklasorte/7GHz_UWB_NRPM, matlab/example_ground_uwb_rev1.m and matlab/viz/tg00_overview_rev1.m (split from viz17_ground_uwb_rev1.m).", ...
        sprintf("Two panels for the %s. (a) Long-term I/N from one ground device against distance with no clutter, clutter under two short-path rules, and indoors. (b) Aggregate long-term I/N with 95%% intervals by population and rule. %s.", nml(q), hl), ...
        "tg00_overview_" + stem(q), out_dir);
    close(fig);
end
