%TG01_GEOMETRY_REV1 Step 1: where a ground device sits relative to each receiver's beam.
[c, p, ~, out_dir] = tg_setup_rev1();
ae = 1000 * p.geo.k_factor * p.geo.re_km;
el_fs = -rad2deg(p.fs.link_km * 1000 / (2 * ae));
hb = @(x_km, el) p.fs.h_m + 1000 * x_km * tand(el) + (1000 * x_km).^2 / (2 * ae);   % height above the curved ground
half = p.fs.beamwidth_deg / 2;
x_in = fzero(@(x) hb(x, el_fs - half) - 1.5, [0.5 20]);           % lower half-power edge reaches a 1.5 m device
half_fss = fzero(@(t) rr_ap7_gain_rev1(t, p.fss.diam_m, p.fss.f_MHz, p.fss.g_dBi) - (p.fss.g_dBi - 3), [0.01 5]);   % -3 dB angle of the Appendix 7/8 pattern
dep200 = atand((p.fss.h_m - 1.5) / 200);
fig = figure('Visible', 'off', 'Units', 'inches', 'Position', [0 0 11 8.5], 'Color', 'w');
ax = tg_axes_rev1(fig, [0.07 0.15 0.40 0.52], c, '(a) Fixed link: 55 m tower, first 10 km of a 40 km link', 'Distance along the link (km)', 'Height above ground (m)');
x = linspace(0, 10, 400);
patch(ax, [x fliplr(x)], [hb(x, el_fs + half) fliplr(hb(x, el_fs - half))], c.accent, 'FaceAlpha', 0.15, 'EdgeColor', 'none');
plot(ax, x, hb(x, el_fs), '-', 'Color', c.accent, 'LineWidth', 1.8);
plot(ax, [0 0], [0 p.fs.h_m], '-', 'Color', c.text, 'LineWidth', 3);
xr = x(x >= x_in); patch(ax, [xr fliplr(xr)], [zeros(size(xr)) 3 * ones(size(xr))], c.alert, 'FaceAlpha', 0.35, 'EdgeColor', 'none');
plot(ax, [0.6 2 x_in 8], 1.5 * ones(1, 4), 'o', 'MarkerFaceColor', c.text, 'MarkerEdgeColor', 'w', 'MarkerSize', 6);
text(ax, x_in + 0.2, 10, sprintf('Ground devices inside the half-power\nbeam beyond %.1f km', x_in), 'FontName', c.font, 'FontSize', 9, 'Color', c.alert, 'FontWeight', 'bold');
text(ax, 5.5, hb(5.5, el_fs) + 18, sprintf('Beam centerline and 1.5%s beamwidth', char(176)), 'FontName', c.font, 'FontSize', 9, 'Color', c.accent, 'FontWeight', 'bold');
text(ax, 0.8, p.fs.h_m + 4, '55 m', 'FontName', c.font, 'FontSize', 9, 'Color', c.text);
xlim(ax, [0 10]); ylim(ax, [0 120]);
ax2 = tg_axes_rev1(fig, [0.57 0.15 0.40 0.52], c, sprintf('(b) FSS earth station: 25 m rooftop, dish at %d%s', p.fss.el_deg, char(176)), 'Distance along the azimuth (m)', 'Height above ground (m)');
xm = linspace(0, 1000, 300);
patch(ax2, [xm fliplr(xm)], [p.fss.h_m + xm * tand(p.fss.el_deg + half_fss) fliplr(p.fss.h_m + xm * tand(p.fss.el_deg - half_fss))], c.accent, 'FaceAlpha', 0.15, 'EdgeColor', 'none');
plot(ax2, xm, p.fss.h_m + xm * tand(p.fss.el_deg), '-', 'Color', c.accent, 'LineWidth', 1.8);
plot(ax2, [0 0], [0 p.fss.h_m], '-', 'Color', c.text, 'LineWidth', 3);
plot(ax2, [0 200], [p.fss.h_m 1.5], ':', 'Color', c.text, 'LineWidth', 1.2);
plot(ax2, [100 200 500], 1.5 * ones(1, 3), 'o', 'MarkerFaceColor', c.text, 'MarkerEdgeColor', 'w', 'MarkerSize', 6);
text(ax2, 210, 10, sprintf('Device 200 m out: %.1f%s below the horizon,\n%.1f%s off the dish axis', dep200, char(176), dep200 + p.fss.el_deg, char(176)), 'FontName', c.font, 'FontSize', 9, 'Color', c.text);
text(ax2, 520, p.fss.h_m + 520 * tand(p.fss.el_deg) + 12, 'Beam never comes down to the ground', 'FontName', c.font, 'FontSize', 9, 'Color', c.accent, 'FontWeight', 'bold');
xlim(ax2, [0 1000]); ylim(ax2, [0 250]);
viz_page_rev1(fig, sprintf("A ground device sits inside the fixed link's beam beyond %.1f km, but always below the FSS dish's beam", x_in), ...
    sprintf("Step 1. Device at 1.5 m. Fixed link: 1.8 m dish at 55 m, 1.5%s beam pointed along a 40 km link (4/3 Earth). FSS: 1.2 m dish at 25 m, %d%s elevation. Vertical scales are exaggerated.", char(176), p.fss.el_deg, char(176)), ...
    "Source: nicklasorte/7GHz_UWB_NRPM, matlab/viz/tg01_geometry_rev1.m; parameters in matlab/uwb_fs_fss_params_rev1.m.", ...
    sprintf("Two side views. (a) The fixed link's beam slopes down toward a 1.5 m device and contains it beyond %.1f km. (b) The FSS dish points 10 degrees up from 25 m; a device 200 m out is %.1f degrees off the dish axis.", x_in, dep200 + p.fss.el_deg), ...
    "tg01_geometry", out_dir);
close(fig);
