%TG04_CLUTTER_REV1 Step 4: P.2108 clutter loss at the device end.
[c, ~, res, out_dir] = tg_setup_rev1();
T = readtable(fullfile(res, 'tg_clutter.csv'));
fig = figure('Visible', 'off', 'Units', 'inches', 'Position', [0 0 11 8.5], 'Color', 'w');
ax = tg_axes_rev1(fig, [0.10 0.15 0.80 0.52], c, 'P.2108 sec. 3.2 terrestrial clutter loss, 7.4 GHz', 'Distance (km)', 'Clutter loss (dB)');
patch(ax, [0.03 0.25 0.25 0.03], [0 0 50 50], c.panel, 'EdgeColor', 'none');
text(ax, 0.035, 47, 'P.2108 not defined below 0.25 km', 'FontName', c.font, 'FontSize', 9, 'Color', c.text);
cl = [c.context; c.accent; c.text]; pl = [5 50 95];
for k = 1:3
    semilogx(ax, T.distance_km, T.("loc" + pl(k) + "_none_dB"), '-', 'Color', cl(k, :), 'LineWidth', 1.8);
    semilogx(ax, T.distance_km, T.("loc" + pl(k) + "_hold_dB"), '--', 'Color', cl(k, :), 'LineWidth', 1.2);
    [~, i] = min(abs(T.distance_km - 10));
    text(ax, 11, T.("loc" + pl(k) + "_none_dB")(i) + 1.6, sprintf('%d%% of locations', pl(k)), 'FontName', c.font, 'FontSize', 9, 'Color', cl(k, :), 'FontWeight', 'bold');
end
text(ax, 0.035, 25, 'Dashed: 0.25 km loss held. Solid: no clutter loss', 'FontName', c.font, 'FontSize', 9, 'Color', c.text);
set(ax, 'XScale', 'log'); xlim(ax, [0.03 40]); ylim(ax, [0 50]);
set(ax, 'XTick', [0.03 0.1 0.25 1 3 10 30], 'XTickLabel', {'0.03', '0.1', '0.25', '1', '3', '10', '30'});
[~, i1] = min(abs(T.distance_km - 1)); [~, i25] = min(abs(T.distance_km - 0.25));
viz_page_rev1(fig, sprintf("Clutter takes %.0f dB off a ground device's signal at 1 km (50%% of locations), but nothing is defined inside 0.25 km, where the rule choice is worth %.0f dB", T.loc50_none_dB(i1), T.loc50_hold_dB(1)), ...
    "Step 4. ITU-R P.2108 section 3.2 statistical model, one terminal in clutter (the device), 5, 50, and 95 percent of locations. Two rules below 0.25 km bracket every result.", ...
    "Source: nicklasorte/7GHz_UWB_NRPM, matlab/viz/tg04_clutter_rev1.m; P.2108 from nicklasorte/itu_p2108 (p2108_terrestrial_rev1).", ...
    sprintf("Clutter loss against distance at three location percentages. At 1 km the median is %.1f dB; at 0.25 km it is %.1f dB. Below 0.25 km the model is undefined, so results use either no clutter loss or the 0.25 km value held.", T.loc50_none_dB(i1), T.loc50_none_dB(i25)), ...
    "tg04_clutter", out_dir);
close(fig);
