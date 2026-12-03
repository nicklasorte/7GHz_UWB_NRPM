%TG10_VERDICT_REV1 Step 10: what moves the result, and the margin to every criterion.
[c, ~, res, out_dir] = tg_setup_rev1();
S = readtable(fullfile(res, 'tg_sensitivity.csv'), 'TextType', 'string');
D = readtable(fullfile(res, 'tg_draws.csv'), 'TextType', 'string');
C = readtable(fullfile(res, 'tg_criteria.csv'), 'TextType', 'string');
fig = figure('Visible', 'off', 'Units', 'inches', 'Position', [0 0 11 8.5], 'Color', 'w');
rx = ["fs", "fss"]; ttl = ["(a) Fixed link, indoor: change in upper I/N", "(b) FSS, indoor: change in upper I/N"];
for q = 1:2
    s = S(S.receiver == rx(q), :);
    b = s.p97_5_IN_dB(s.change == "Base");
    s = s(s.change ~= "Base", :);
    dv = s.p97_5_IN_dB - b;
    [~, o] = sort(abs(dv), 'descend'); s = s(o, :); dv = dv(o);
    ax = tg_axes_rev1(fig, [0.17 + 0.29 * (q - 1) 0.15 0.14 0.52], c, ttl(q), 'Change (dB)', '');
    for k = 1:height(s)
        col = c.accent; if dv(k) > 0, col = c.alert; end
        patch(ax, [0 dv(k) dv(k) 0], k + [-0.35 -0.35 0.35 0.35], col, 'EdgeColor', 'none');
        text(ax, dv(k) + sign(dv(k) + eps) * 0.5, k, sprintf('%+.1f', dv(k)), 'FontName', c.font, 'FontSize', 8, 'Color', c.text, ...
            'HorizontalAlignment', ternary_align(dv(k)));
    end
    set(ax, 'YTick', 1:height(s), 'YTickLabel', s.change, 'YDir', 'reverse', 'FontSize', 8); xlim(ax, [-16 4]); ylim(ax, [0.4 height(s) + 0.6]);
    xline(ax, 0, '-', 'Color', c.text);
    text(ax, -15.5, height(s) + 0.45, sprintf('Base %.1f dB', b), 'FontName', c.font, 'FontSize', 8, 'Color', c.text, 'VerticalAlignment', 'top');
end
% (c) margin to each criterion, worst population, by short-path rule
ax3 = tg_axes_rev1(fig, [0.74 0.15 0.23 0.52], c, '(c) Margin to each criterion (worst case)', 'Margin (dB, positive = below)', '');
prop = containers.Map({'20', '0.00045', '4.5e-05', '0.03', '0.005'}, {"ITM, 20% of time", "ITM, 0.00045% of time, in-packet", ...
    "ITM, 4.5e-05% of time, in-packet", "ITM, 0.03% of time, in-packet", "ITM, 0.005% of time, in-packet"});
lbl = strings(height(C), 1);
for k = 1:height(C)
    pr = prop(char(string(C.time_pct(k))));
    for s = ["none", "hold"]
        sel = D.receiver == C.receiver(k) & D.propagation == pr & D.short_path_rule == s;
        up = groupsummary(D(sel, :), 'population', @(x) prctile(x, 97.5), 'IN_dB');
        m = C.IN_dB(k) - max(up{:, end});
        col = c.accent; if s == "hold", col = c.context; end
        plot(ax3, m, k, 'o', 'MarkerFaceColor', col, 'MarkerEdgeColor', 'w', 'MarkerSize', 7);
    end
    lbl(k) = upper(C.receiver(k)) + ": " + C.criterion(k);
end
xline(ax3, 0, '-', 'Criterion', 'Color', c.text, 'FontName', c.font, 'FontSize', 8, 'LabelVerticalAlignment', 'bottom');
xline(ax3, 10, ':', '10 dB', 'Color', c.text, 'FontName', c.font, 'FontSize', 8, 'LabelVerticalAlignment', 'bottom');
xline(ax3, 20, ':', '20 dB', 'Color', c.text, 'FontName', c.font, 'FontSize', 8, 'LabelVerticalAlignment', 'bottom');
set(ax3, 'YTick', 1:height(C), 'YTickLabel', lbl, 'YDir', 'reverse', 'FontSize', 8); ylim(ax3, [0.4 height(C) + 0.6]); xlim(ax3, [-8 45]);
text(ax3, 22, height(C) + 0.45, sprintf('Blue: no clutter < 0.25 km\nGray: 0.25 km loss held'), 'FontName', c.font, 'FontSize', 8, 'Color', c.text, 'VerticalAlignment', 'top');
sf = S(S.receiver == "fss", :); bf = sf.p97_5_IN_dB(sf.change == "Base");
hf = sf.p97_5_IN_dB(sf.change == "0.25 km clutter loss held") - bf;
df = sf.p97_5_IN_dB(sf.change == "Densities are totals at 5% activity") - bf;
viz_page_rev1(fig, sprintf("Two assumptions decide the ground result: holding the 0.25 km clutter loss moves the FSS worst case by %.1f dB, and counting densities as totals moves it by %.1f dB", hf, df), ...
    "Step 10. (a)-(b): one-at-a-time changes to the 97.5th-percentile long-term aggregate for indoor traditional devices with no clutter loss inside 0.25 km. (c): margin of the worst population to each criterion, both short-path rules.", ...
    "Source: nicklasorte/7GHz_UWB_NRPM, matlab/example_ground_figures_rev1.m and matlab/viz/tg10_verdict_rev1.m.", ...
    sprintf("Three panels. Two tornado charts of changes to the upper aggregate I/N; the short-path rule (%.1f dB at the FSS) and the density basis (%.1f dB) dominate. A dot chart of margins to each criterion for both short-path rules, with 10 and 20 dB apportionment lines.", hf, df), ...
    "tg10_verdict", out_dir);
close(fig);

function a = ternary_align(v)
%TERNARY_ALIGN Text alignment that keeps a bar label outside its bar.
if v < 0, a = 'right'; else, a = 'left'; end
end
