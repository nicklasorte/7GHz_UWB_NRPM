%TG07_MAP_REV1 Step 7: plan view of single-device I/N around each receiver.
[c, p, res, out_dir] = tg_setup_rev1();
fig = figure('Visible', 'off', 'Units', 'inches', 'Position', [0 0 11 8.5], 'Color', 'w');
rx = ["fs", "fss"]; ttl = ["(a) Fixed link (link points east)", "(b) FSS earth station (dish points north)"];
lev = {p.fs.in_long_dB, [p.fss.in_long_dB p.fss.in_long2_dB]};
cm = interp1([0 0.5 1], [1 1 1; c.light; c.accent], linspace(0, 1, 64));   % white to light gray to blue
for q = 1:2
    M = readtable(fullfile(res, "tg_map_" + rx(q) + ".csv"));
    n = sqrt(height(M));
    X = reshape(M.x_km, n, n); Y = reshape(M.y_km, n, n); Z = reshape(M.IN_dB, n, n);
    ax = tg_axes_rev1(fig, [0.06 + 0.47 * (q - 1) 0.15 0.36 0.52], c, ttl(q), 'East (km)', 'North (km)');
    imagesc(ax, X(1, :), Y(:, 1), Z); set(ax, 'YDir', 'normal'); colormap(ax, cm); clim(ax, [-80 0]);
    [~, hc] = contour(ax, X, Y, Z, [lev{q} lev{q}], 'LineColor', c.alert, 'LineWidth', 1.4); %#ok<ASGLU> handle unused
    plot(ax, 0, 0, '^', 'MarkerFaceColor', c.text, 'MarkerEdgeColor', 'w', 'MarkerSize', 8);
    axis(ax, 'equal'); axis(ax, 'tight');
    cb = colorbar(ax); cb.Label.String = 'I/N, long-term (dB)'; cb.FontName = c.font; cb.Color = c.text;
    pk = max(Z(:)); [i, j] = find(Z == pk, 1);
    text(ax, X(1, 1) + 0.04 * range(X(1, :)), Y(end, 1) - 0.06 * range(Y(:, 1)), sprintf('Peak %.1f dB at (%.2f, %.2f) km', pk, X(i, j), Y(i, j)), ...
        'FontName', c.font, 'FontSize', 8.5, 'Color', c.text, 'FontWeight', 'bold');
    share(q) = mean(Z(:) >= lev{q}(1)); %#ok<SAGROW> fraction of the mapped area at or above the long-term criterion
end
viz_page_rev1(fig, sprintf("One outdoor device reaches the long-term criterion only on tiny patches: %.2f%% of the mapped area at the fixed link and %.1f%% at the FSS earth station", 100 * share(1), 100 * share(2)), ...
    "Step 7. One device at 1.5 m, ITM at 20% of time over flat terrain, P.2108 at 50% of locations, no clutter loss inside 0.25 km. Purple contours: long-term criteria (-20 dB; FSS also -10.5 dB).", ...
    "Source: nicklasorte/7GHz_UWB_NRPM, matlab/example_ground_figures_rev1.m and matlab/viz/tg07_map_rev1.m.", ...
    sprintf("Two plan-view maps of single-device I/N. Exceedance is confined to the area close to each receiver where no clutter loss applies: %.2f percent of the 20 km square around the fixed link and %.1f percent of the 4 km square around the FSS earth station.", 100 * share(1), 100 * share(2)), ...
    "tg07_map", out_dir);
close(fig);
