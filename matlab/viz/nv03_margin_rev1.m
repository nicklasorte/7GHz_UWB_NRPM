%NV03_MARGIN_REV1 Plain view 3: room left under each limit, worst case.
[c, ~, res, out_dir] = tg_setup_rev1();
D = readtable(fullfile(res, 'tg_draws.csv'), 'TextType', 'string');
C = readtable(fullfile(res, 'tg_criteria.csv'), 'TextType', 'string');
prop = @(t) string(ifelse(t == 20, "ITM, 20% of time", "ITM, " + string(t) + "% of time, in-packet"));
name = ["Fixed link, everyday limit", "Fixed link, rare-peak limit (ECC 251)", "Fixed link, rare-peak limit (ECC 327)", ...
    "Satellite dish, everyday limit (-20 dB)", "Satellite dish, everyday limit (-10.5 dB)", "Satellite dish, rare-peak limit (-6 dB)", "Satellite dish, rare-peak limit (-1.33 dB)"];
m = zeros(height(C), 2);
for k = 1:height(C)
    for s = 1:2
        rl = ["none", "hold"]; m(k, s) = C.IN_dB(k) - tg_upper_rev1(D, C.receiver(k), prop(C.time_pct(k)), rl(s));
    end
end
fig = figure('Visible', 'off', 'Units', 'inches', 'Position', [0 0 11 8.5], 'Color', 'w');
ax = tg_axes_rev1(fig, [0.36 0.15 0.58 0.52], c, '', 'Room left under the limit (dB); negative = over', '');
for k = 1:height(C)
    col = c.accent; if m(k, 1) < -0.3, col = c.alert; end
    barh(ax, k - 0.18, m(k, 1), 0.34, 'FaceColor', col, 'EdgeColor', 'none');
    barh(ax, k + 0.18, m(k, 2), 0.34, 'FaceColor', c.context, 'EdgeColor', 'none');
    text(ax, max(m(k, 1), 0) + 0.8, k - 0.18, sprintf('%+.1f', m(k, 1)), 'FontName', c.font, 'FontSize', 9.5, 'Color', c.text, 'FontWeight', 'bold');
end
xline(ax, 0, '-', 'Color', c.text, 'LineWidth', 1.2);
set(ax, 'YTick', 1:height(C), 'YTickLabel', name, 'YDir', 'reverse', 'FontSize', 10, 'TickLength', [0 0]); ylim(ax, [0.4 height(C) + 0.6]); xlim(ax, [-8 45]);
text(ax, 30, 0.9, sprintf('Colored: no clutter loss\nwithin 250 m\nGray: 0.25 km loss held'), 'FontName', c.font, 'FontSize', 9, 'Color', c.text);
nover = nnz(m(:, 1) < -0.3);
if nover == 1 && m(4, 1) < -0.3
    hl = sprintf("Ground devices stay under 6 of 7 limits even with the most cautious assumption; the exception, the dish's -20 dB everyday limit, has %.1f dB of room once nearby buildings count", m(4, 2));
else
    hl = sprintf("With the most cautious assumption ground devices exceed %d of 7 limits; with nearby buildings counted all 7 have at least %.1f dB of room", nover, min(m(:, 2)));
end
tg_page_rev1(fig, hl, ...
    "Worst population (handheld outdoors or indoor), upper end of 1,000 neighborhood layouts. Everyday limit: allowed 20% of the time. Rare-peak limit: allowed a tiny fraction of the time, at full in-packet power.", ...
    "Source: nicklasorte/7GHz_UWB_NRPM, terrestrial UWB analysis; matlab/viz/nv03_margin_rev1.m.", ...
    sprintf("Paired bars of margin for seven limits under two short-path rules. With no clutter loss within 250 m, %d limit is exceeded (the satellite dish's -20 dB everyday limit, by %.1f dB); with the 0.25 km loss held, all seven have at least %.1f dB of room.", nover, -m(4, 1), min(m(:, 2))), ...
    "nv03_margin", out_dir);
close(fig);

function y = ifelse(t, a, b)
%IFELSE Scalar choice.
if t, y = a; else, y = b; end
end
