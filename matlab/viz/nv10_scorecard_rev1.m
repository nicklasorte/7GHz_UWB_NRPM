%NV10_SCORECARD_REV1 Plain view 10: scorecard of every limit, both assumptions.
[c, ~, res, out_dir] = tg_setup_rev1();
D = readtable(fullfile(res, 'tg_draws.csv'), 'TextType', 'string');
C = readtable(fullfile(res, 'tg_criteria.csv'), 'TextType', 'string');
name = ["Fixed link, everyday", "Fixed link, rare peak (ECC 251)", "Fixed link, rare peak (ECC 327)", ...
    "Satellite dish, everyday (-20 dB)", "Satellite dish, everyday (-10.5 dB)", "Satellite dish, rare peak (-6 dB)", "Satellite dish, rare peak (-1.33 dB)"];
fig = figure('Visible', 'off', 'Units', 'inches', 'Position', [0 0 11 8.5], 'Color', 'w');
ax = axes(fig, 'Position', [0.06 0.12 0.88 0.56], 'Visible', 'off'); hold(ax, 'on'); xlim(ax, [0 10]); ylim(ax, [0 height(C) + 1.2]);
text(ax, 5.3, height(C) + 0.7, 'Cautious: no clutter loss within 250 m', 'HorizontalAlignment', 'center', 'FontName', c.font, 'FontSize', 11, 'FontWeight', 'bold', 'Color', c.text);
text(ax, 8.4, height(C) + 0.7, 'Buildings counted', 'HorizontalAlignment', 'center', 'FontName', c.font, 'FontSize', 11, 'FontWeight', 'bold', 'Color', c.text);
rules = ["none", "hold"]; xc = [5.3 8.4];
npass = 0;
for k = 1:height(C)
    y = height(C) - k + 0.5;
    text(ax, 0, y, name(k), 'FontName', c.font, 'FontSize', 11, 'Color', c.text);
    pr = "ITM, 20% of time"; if C.time_pct(k) ~= 20, pr = "ITM, " + string(C.time_pct(k)) + "% of time, in-packet"; end
    for s = 1:2
        m = C.IN_dB(k) - tg_upper_rev1(D, C.receiver(k), pr, rules(s));
        if m >= 0.3
            col = c.accent; t = sprintf('Under by %.1f dB', m); npass = npass + 1;
        elseif m > -0.3
            col = c.context; t = 'At the limit';
        else
            col = c.alert; t = sprintf('Over by %.1f dB', -m);
        end
        rectangle(ax, 'Position', [xc(s) - 1.4 y - 0.38 2.8 0.76], 'FaceColor', col, 'EdgeColor', 'w', 'Curvature', 0.15);
        text(ax, xc(s), y, t, 'HorizontalAlignment', 'center', 'FontName', c.font, 'FontSize', 11, 'Color', 'w', 'FontWeight', 'bold');
    end
end
tg_page_rev1(fig, sprintf("Ground UWB devices are under the limit in %d of 14 checks; the other %d depend on assuming nothing blocks devices within 250 m", npass, 14 - npass), ...
    "Worst population at the upper end of 1,000 neighborhood layouts. Everyday limits apply 20% of the time; rare-peak limits apply a tiny fraction of the time at full in-packet power. 'At the limit' means within the run's ±0.3 dB noise.", ...
    "Source: nicklasorte/7GHz_UWB_NRPM, terrestrial UWB analysis; matlab/viz/nv10_scorecard_rev1.m.", ...
    sprintf("A scorecard of seven limits under two assumptions: %d of 14 checks are under the limit; the remaining checks all use the cautious no-clutter assumption.", npass), ...
    "nv10_scorecard", out_dir);
close(fig);
