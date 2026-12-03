%TG09_CDF_REV1 Step 9: aggregate I/N over location realizations, one figure per receiver and criterion (tg09a-tg09e).
[c, ~, res, out_dir] = tg_setup_rev1();
D = readtable(fullfile(res, 'tg_draws.csv'), 'TextType', 'string');
C = readtable(fullfile(res, 'tg_criteria.csv'), 'TextType', 'string');
pan = struct('stem', {"tg09a_fs_long", "tg09b_fs_short", "tg09c_fss_long", "tg09d_fss_short_6", "tg09e_fss_short_133"}, ...
    'rx', {"fs", "fs", "fss", "fss", "fss"}, ...
    'prop', {"ITM, 20% of time", "ITM, 4.5e-05% of time, in-packet", "ITM, 20% of time", "ITM, 0.03% of time, in-packet", "ITM, 0.005% of time, in-packet"}, ...
    'crit', {"Long-term, F.758", "Short-term, ECC 327", ["Long-term, S.1432", "Long-term, -10.5 dB"], "Short-term, -6 dB", "Short-term, ECC 327"}, ...
    'what', {"Fixed link, long-term (20% of time)", "Fixed link, short-term (4.5x10^-5% of time, in-packet power)", ...
    "FSS earth station, long-term (20% of time)", "FSS earth station, short-term (0.03% of time, in-packet power)", ...
    "FSS earth station, short-term (0.005% of time, in-packet power)"});
pops = ["handheld", "indoor_trad", "indoor_mix"]; plab = ["Handheld outdoors", "Indoor, traditional", "Indoor, 50/50 mix"];
cl = [c.context; c.accent; c.text];
for k = 1:numel(pan)
    fig = figure('Visible', 'off', 'Units', 'inches', 'Position', [0 0 11 8.5], 'Color', 'w');
    ax = tg_axes_rev1(fig, [0.10 0.15 0.62 0.52], c, pan(k).what, 'Aggregate I/N (dB)', 'Share of location realizations at or below');
    yy = 0.93;
    for j = 1:3
        for s = ["none", "hold"]
            v = sort(D.IN_dB(D.receiver == pan(k).rx & D.propagation == pan(k).prop & D.population == pops(j) & D.short_path_rule == s));
            st = "-"; if s == "hold", st = "--"; end
            plot(ax, v, (1:numel(v))' / numel(v), st, 'Color', cl(j, :), 'LineWidth', 2);
        end
    end
    cv = zeros(1, numel(pan(k).crit));
    for m = 1:numel(pan(k).crit)
        cv(m) = C.IN_dB(C.receiver == pan(k).rx & C.criterion == pan(k).crit(m));
        xline(ax, cv(m), '-', sprintf('Criterion %+g dB', cv(m)), 'Color', c.alert, 'LineWidth', 1.6, 'FontName', c.font, 'FontSize', 9, 'LabelVerticalAlignment', 'bottom');
    end
    yline(ax, 0.975, ':', '97.5%', 'Color', c.text, 'FontName', c.font, 'FontSize', 8, 'LabelHorizontalAlignment', 'left');
    xlim(ax, [min(-60, min(cv) - 10) max(25, max(cv) + 8)]); ylim(ax, [0 1]);
    % key to the right of the axes
    axk = axes(fig, 'Position', [0.75 0.15 0.22 0.52], 'Visible', 'off'); hold(axk, 'on'); xlim(axk, [0 1]); ylim(axk, [0 1]);
    for j = 1:3
        plot(axk, [0 0.18], [yy yy], '-', 'Color', cl(j, :), 'LineWidth', 2);
        text(axk, 0.22, yy, plab(j), 'FontName', c.font, 'FontSize', 9.5, 'Color', cl(j, :), 'FontWeight', 'bold');
        yy = yy - 0.08;
    end
    plot(axk, [0 0.18], [yy yy], '-', 'Color', c.text, 'LineWidth', 1.5); text(axk, 0.22, yy, 'No clutter loss within 250 m', 'FontName', c.font, 'FontSize', 9, 'Color', c.text);
    plot(axk, [0 0.18], [yy - 0.08 yy - 0.08], '--', 'Color', c.text, 'LineWidth', 1.5); text(axk, 0.22, yy - 0.08, '0.25 km clutter loss held', 'FontName', c.font, 'FontSize', 9, 'Color', c.text);
    [wn, wpn] = tg_upper_rev1(D, pan(k).rx, pan(k).prop, "none");
    wh = tg_upper_rev1(D, pan(k).rx, pan(k).prop, "hold");
    m0 = min(cv) - wn; mh = min(cv) - wh;
    if abs(m0) < 0.3
        hl = sprintf("%s: the worst case (%s) sits at the criterion with no clutter loss within 250 m, and %.1f dB below it with the 0.25 km loss held", pan(k).what, plab(pops == wpn), mh);
    elseif m0 < 0
        hl = sprintf("%s: the worst case (%s) exceeds the %+g dB criterion by %.1f dB with no clutter loss within 250 m, and is %.1f dB below it with the 0.25 km loss held", pan(k).what, plab(pops == wpn), min(cv), -m0, mh);
    else
        hl = sprintf("%s: every case is below the criterion, by at least %.1f dB with no clutter loss within 250 m and %.1f dB with the 0.25 km loss held", pan(k).what, m0, mh);
    end
    if numel(cv) > 1
        hl = hl + sprintf("; all are %.1f dB below the %+g dB criterion", max(cv) - wn, max(cv));
    end
    tg_page_rev1(fig, hl, ...
        "Step 9. Aggregate I/N per location realization (1,000 per case) at active densities of 7/km^2 handheld outdoors and 500/km^2 indoors. ITM over flat terrain, P.2108 and P.2109 draws; short-term at in-packet power (+7.3 dB).", ...
        "Source: nicklasorte/7GHz_UWB_NRPM, matlab/example_ground_figures_rev1.m and matlab/viz/tg09_cdf_rev1.m.", ...
        "Cumulative distributions of aggregate I/N for three populations under two short-path rules, with criterion lines. " + hl + ".", ...
        pan(k).stem, out_dir);
    close(fig);
end
