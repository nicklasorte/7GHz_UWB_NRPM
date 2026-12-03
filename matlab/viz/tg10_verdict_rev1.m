%TG10_VERDICT_REV1 Step 10: what moves the result, and the margin to every criterion, one figure per receiver.
[c, ~, res, out_dir] = tg_setup_rev1();
S = readtable(fullfile(res, 'tg_sensitivity.csv'), 'TextType', 'string');
D = readtable(fullfile(res, 'tg_draws.csv'), 'TextType', 'string');
C = readtable(fullfile(res, 'tg_criteria.csv'), 'TextType', 'string');
rx = ["fs", "fss"]; nml = ["fixed link", "FSS earth station"];
for q = 1:2
    fig = figure('Visible', 'off', 'Units', 'inches', 'Position', [0 0 11 8.5], 'Color', 'w');
    s = S(S.receiver == rx(q), :);
    b = s.p97_5_IN_dB(s.change == "Base");
    hd = s.p97_5_IN_dB(s.change == "0.25 km clutter loss held") - b;
    dd = s.p97_5_IN_dB(s.change == "Densities are totals at 5% activity") - b;
    s = s(s.change ~= "Base", :);
    dv = s.p97_5_IN_dB - b;
    [~, o] = sort(abs(dv), 'descend'); s = s(o, :); dv = dv(o);
    ax = tg_axes_rev1(fig, [0.27 0.15 0.22 0.52], c, '(a) Change in upper long-term I/N, indoor', 'Change (dB)', '');
    for k = 1:height(s)
        col = c.accent; if dv(k) > 0, col = c.alert; end
        patch(ax, [0 dv(k) dv(k) 0], k + [-0.35 -0.35 0.35 0.35], col, 'EdgeColor', 'none');
        al = 'left'; if dv(k) < 0, al = 'right'; end
        text(ax, dv(k) + sign(dv(k) + eps) * 0.5, k, sprintf('%+.1f', dv(k)), 'FontName', c.font, 'FontSize', 9, 'Color', c.text, 'HorizontalAlignment', al);
    end
    set(ax, 'YTick', 1:height(s), 'YTickLabel', s.change, 'YDir', 'reverse', 'FontSize', 9); xlim(ax, [-20 4]); ylim(ax, [0.4 height(s) + 0.6]);
    xline(ax, 0, '-', 'Color', c.text);
    text(ax, -19.5, height(s) + 0.45, sprintf('Base %.1f dB', b), 'FontName', c.font, 'FontSize', 9, 'Color', c.text, 'VerticalAlignment', 'top');
    Cq = C(C.receiver == rx(q), :);
    ax3 = tg_axes_rev1(fig, [0.70 0.15 0.26 0.52], c, '(b) Margin to each criterion, worst case', 'Margin (dB, positive = below)', '');
    for k = 1:height(Cq)
        if Cq.time_pct(k) == 20, pr = "ITM, 20% of time"; else, pr = "ITM, " + string(Cq.time_pct(k)) + "% of time, in-packet"; end
        for sr = ["none", "hold"]
            m = Cq.IN_dB(k) - tg_upper_rev1(D, rx(q), pr, sr);
            col = c.accent; if sr == "hold", col = c.context; end
            plot(ax3, m, k, 'o', 'MarkerFaceColor', col, 'MarkerEdgeColor', 'w', 'MarkerSize', 8);
        end
    end
    xline(ax3, 0, '-', 'Criterion', 'Color', c.text, 'FontName', c.font, 'FontSize', 8, 'LabelVerticalAlignment', 'bottom');
    xline(ax3, 10, ':', '10 dB', 'Color', c.text, 'FontName', c.font, 'FontSize', 8, 'LabelVerticalAlignment', 'bottom');
    xline(ax3, 20, ':', '20 dB', 'Color', c.text, 'FontName', c.font, 'FontSize', 8, 'LabelVerticalAlignment', 'bottom');
    set(ax3, 'YTick', 1:height(Cq), 'YTickLabel', Cq.criterion, 'YDir', 'reverse', 'FontSize', 9); ylim(ax3, [0.4 height(Cq) + 0.6]); xlim(ax3, [-8 45]);
    text(ax3, 24, height(Cq) + 0.45, sprintf('Blue: no clutter < 0.25 km\nGray: 0.25 km loss held'), 'FontName', c.font, 'FontSize', 8.5, 'Color', c.text, 'VerticalAlignment', 'top');
    hl = sprintf("Two assumptions decide the %s's worst case: holding the 0.25 km clutter loss lowers it by %.1f dB, and counting densities as totals lowers it by %.1f dB", nml(q), -hd, -dd);
    tg_page_rev1(fig, hl, ...
        sprintf("Step 10, %s. (a) One-at-a-time changes to the 97.5th-percentile long-term aggregate for indoor traditional devices with no clutter loss inside 0.25 km. (b) Margin of the worst population to each criterion, both short-path rules.", nml(q)), ...
        "Source: nicklasorte/7GHz_UWB_NRPM, matlab/example_ground_figures_rev1.m and matlab/viz/tg10_verdict_rev1.m.", ...
        sprintf("Tornado chart of changes to the upper aggregate I/N and a dot chart of margins to each criterion for the %s. %s.", nml(q), hl), "tg10_verdict_" + rx(q), out_dir);
    close(fig);
end
