%TG01_GEOMETRY_REV1 Step 1: where a ground device sits relative to the receiver's beam, one figure per receiver.
[c, p, ~, out_dir] = tg_setup_rev1();
ae = 1000 * p.geo.k_factor * p.geo.re_km;
el_fs = -rad2deg(p.fs.link_km * 1000 / (2 * ae));
hb = @(x_km, el) p.fs.h_m + 1000 * x_km * tand(el) + (1000 * x_km).^2 / (2 * ae);   % height above the curved ground
half = p.fs.beamwidth_deg / 2;
x_in = fzero(@(x) hb(x, el_fs - half) - 1.5, [0.5 20]);           % lower half-power edge reaches a 1.5 m device
half_fss = fzero(@(t) rr_ap7_gain_rev1(t, p.fss.diam_m, p.fss.f_MHz, p.fss.g_dBi) - (p.fss.g_dBi - 3), [0.01 5]);   % -3 dB angle of the Appendix 7/8 pattern
dep200 = atand((p.fss.h_m - 1.5) / 200);
src = "Source: nicklasorte/7GHz_UWB_NRPM, matlab/viz/tg01_geometry_rev1.m; parameters in matlab/uwb_fs_fss_params_rev1.m.";

%% fixed link
fig = figure('Visible', 'off', 'Units', 'inches', 'Position', [0 0 11 8.5], 'Color', 'w');
ax = tg_axes_rev1(fig, [0.10 0.15 0.80 0.52], c, '', 'Distance along the link (km)', 'Height above ground (m)');
x = linspace(0, 10, 400);
patch(ax, [x fliplr(x)], [hb(x, el_fs + half) fliplr(hb(x, el_fs - half))], c.accent, 'FaceAlpha', 0.15, 'EdgeColor', 'none');
plot(ax, x, hb(x, el_fs), '-', 'Color', c.accent, 'LineWidth', 1.8);
plot(ax, [0 0], [0 p.fs.h_m], '-', 'Color', c.text, 'LineWidth', 3);
xr = x(x >= x_in); patch(ax, [xr fliplr(xr)], [zeros(size(xr)) 3 * ones(size(xr))], c.alert, 'FaceAlpha', 0.35, 'EdgeColor', 'none');
plot(ax, [0.6 2 x_in 8], 1.5 * ones(1, 4), 'o', 'MarkerFaceColor', c.text, 'MarkerEdgeColor', 'w', 'MarkerSize', 6);
text(ax, x_in + 0.2, 10, sprintf('Ground devices inside the half-power beam beyond %.1f km', x_in), 'FontName', c.font, 'FontSize', 10, 'Color', c.alert, 'FontWeight', 'bold');
text(ax, 5.5, hb(5.5, el_fs) + 14, sprintf('Beam centerline and 1.5%s beamwidth', char(176)), 'FontName', c.font, 'FontSize', 10, 'Color', c.accent, 'FontWeight', 'bold');
text(ax, 0.15, p.fs.h_m + 4, '55 m tower', 'FontName', c.font, 'FontSize', 10, 'Color', c.text);
xlim(ax, [0 10]); ylim(ax, [0 120]);
tg_page_rev1(fig, sprintf("A ground device on the fixed link's path sits inside its beam beyond %.1f km", x_in), ...
    sprintf("Step 1, fixed link. Device at 1.5 m. 1.8 m dish at 55 m, 1.5%s beam pointed along a 40 km link (4/3 Earth); first 10 km shown. Vertical scale exaggerated.", char(176)), src, ...
    sprintf("Side view of the fixed link's beam sloping down toward 1.5 m devices; it contains them beyond %.1f km.", x_in), "tg01_geometry_fs", out_dir);
close(fig);

%% FSS earth station
fig = figure('Visible', 'off', 'Units', 'inches', 'Position', [0 0 11 8.5], 'Color', 'w');
ax = tg_axes_rev1(fig, [0.10 0.15 0.80 0.52], c, '', 'Distance along the azimuth (m)', 'Height above ground (m)');
xm = linspace(0, 1000, 300);
patch(ax, [xm fliplr(xm)], [p.fss.h_m + xm * tand(p.fss.el_deg + half_fss) fliplr(p.fss.h_m + xm * tand(p.fss.el_deg - half_fss))], c.accent, 'FaceAlpha', 0.15, 'EdgeColor', 'none');
plot(ax, xm, p.fss.h_m + xm * tand(p.fss.el_deg), '-', 'Color', c.accent, 'LineWidth', 1.8);
plot(ax, [0 0], [0 p.fss.h_m], '-', 'Color', c.text, 'LineWidth', 3);
plot(ax, [0 200], [p.fss.h_m 1.5], ':', 'Color', c.text, 'LineWidth', 1.2);
plot(ax, [100 200 500], 1.5 * ones(1, 3), 'o', 'MarkerFaceColor', c.text, 'MarkerEdgeColor', 'w', 'MarkerSize', 6);
text(ax, 215, 12, sprintf('Device 200 m out: %.1f%s below the horizon, %.1f%s off the dish axis', dep200, char(176), dep200 + p.fss.el_deg, char(176)), 'FontName', c.font, 'FontSize', 10, 'Color', c.text);
text(ax, 520, p.fss.h_m + 520 * tand(p.fss.el_deg) + 14, 'The beam never comes down to the ground', 'FontName', c.font, 'FontSize', 10, 'Color', c.accent, 'FontWeight', 'bold');
text(ax, 10, p.fss.h_m + 8, '25 m rooftop', 'FontName', c.font, 'FontSize', 10, 'Color', c.text);
xlim(ax, [0 1000]); ylim(ax, [0 250]);
tg_page_rev1(fig, sprintf("A ground device always sits below the FSS dish's beam; one 200 m out is %.1f%s off the dish axis", dep200 + p.fss.el_deg, char(176)), ...
    sprintf("Step 1, FSS earth station. Device at 1.5 m. 1.2 m dish at 25 m, %d%s elevation. Vertical scale exaggerated.", p.fss.el_deg, char(176)), src, ...
    sprintf("Side view of the FSS dish pointed %d degrees up from 25 m; a device 200 m out is %.1f degrees off the dish axis.", p.fss.el_deg, dep200 + p.fss.el_deg), "tg01_geometry_fss", out_dir);
close(fig);
