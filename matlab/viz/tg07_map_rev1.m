%TG07_MAP_REV1 Step 7: plan view of single-device I/N around the receiver, one figure per receiver.
[c, p, res, out_dir] = tg_setup_rev1();
rx = ["fs", "fss"]; nml = ["fixed link", "FSS earth station"]; pt = ["link points east", "dish points north"];
lev = {p.fs.in_long_dB, [p.fss.in_long_dB p.fss.in_long2_dB]};
crit_txt = ["-20 dB", "-20 dB and -10.5 dB"];
cm = interp1([0 0.5 1], [1 1 1; c.light; c.accent], linspace(0, 1, 64));   % white to light gray to blue
for q = 1:2
    M = readtable(fullfile(res, "tg_map_" + rx(q) + ".csv"));
    n = sqrt(height(M));
    X = reshape(M.x_km, n, n); Y = reshape(M.y_km, n, n); Z = reshape(M.IN_dB, n, n);
    fig = figure('Visible', 'off', 'Units', 'inches', 'Position', [0 0 11 8.5], 'Color', 'w');
    ax = tg_axes_rev1(fig, [0.25 0.12 0.50 0.56], c, '', 'East (km)', 'North (km)');
    imagesc(ax, X(1, :), Y(:, 1), Z); set(ax, 'YDir', 'normal'); colormap(ax, cm); clim(ax, [-70 -10]);
    contour(ax, X, Y, Z, [lev{q} lev{q}], 'LineColor', c.alert, 'LineWidth', 1.4);
    plot(ax, 0, 0, '^', 'MarkerFaceColor', c.text, 'MarkerEdgeColor', 'w', 'MarkerSize', 9);
    axis(ax, 'equal'); axis(ax, 'tight');
    cb = colorbar(ax); cb.Label.String = 'I/N, long-term (dB)'; cb.FontName = c.font; cb.Color = c.text;
    pk = max(Z(:)); [i, j] = find(Z == pk, 1);
    text(ax, X(1, 1) + 0.04 * range(X(1, :)), Y(end, 1) - 0.06 * range(Y(:, 1)), sprintf('Peak %.1f dB at (%.2f, %.2f) km', pk, X(i, j), Y(i, j)), ...
        'FontName', c.font, 'FontSize', 10, 'Color', c.text, 'FontWeight', 'bold');
    R = hypot(X, Y); rr = R(Z >= lev{q}(1));
    if isempty(rr)
        hl = sprintf("With clutter, one outdoor device never reaches the %s's -20 dB long-term criterion; the peak is %.1f dB", nml(q), pk);
    else
        hl = sprintf("One outdoor device reaches the %s's -20 dB long-term criterion only within %.0f m, where no clutter loss applies", nml(q), 1000 * max(rr));
    end
    tg_page_rev1(fig, hl, ...
        sprintf("Step 7, %s (%s, triangle). One device at 1.5 m, ITM at 20%% of time over flat terrain, P.2108 at 50%% of locations, no clutter loss inside 0.25 km. Purple contours: %s.", nml(q), pt(q), crit_txt(q)), ...
        "Source: nicklasorte/7GHz_UWB_NRPM, matlab/example_ground_figures_rev1.m and matlab/viz/tg07_map_rev1.m.", ...
        sprintf("Plan-view map of single-device I/N around the %s. %s.", nml(q), hl), "tg07_map_" + rx(q), out_dir);
    close(fig);
end
