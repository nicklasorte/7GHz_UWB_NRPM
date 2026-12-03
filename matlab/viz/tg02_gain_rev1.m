%TG02_GAIN_REV1 Step 2: receiver antenna gain toward a ground device.
[c, p, res, out_dir] = tg_setup_rev1();
G = readtable(fullfile(res, 'tg_gain.csv'));
fig = figure('Visible', 'off', 'Units', 'inches', 'Position', [0 0 11 8.5], 'Color', 'w');
rx = ["fs", "fss"]; ttl = ["(a) Fixed link (F.699 pattern, 40.1 dBi)", "(b) FSS earth station (Appendix 7/8 pattern)"];
pk = [p.fs.g_dBi p.fss.g_dBi];
for q = 1:2
    ax = tg_axes_rev1(fig, [0.07 + 0.48 * (q - 1) 0.15 0.40 0.52], c, ttl(q), 'Distance from the receiver (km)', 'Gain toward the device (dBi)');
    semilogx(ax, G.distance_km, G.(rx(q) + "_gain_dBi_azimuth"), '-', 'Color', c.accent, 'LineWidth', 2);
    semilogx(ax, G.distance_km, G.(rx(q) + "_gain_dBi_90deg"), '-', 'Color', c.context, 'LineWidth', 1.6);
    yline(ax, pk(q), ':', sprintf('Peak %.1f dBi', pk(q)), 'Color', c.text, 'FontName', c.font, 'FontSize', 8, 'LabelHorizontalAlignment', 'left');
    set(ax, 'XScale', 'log'); xlim(ax, [0.03 40]); ylim(ax, [-20 55]);
    set(ax, 'XTick', [0.03 0.1 0.3 1 3 10 30], 'XTickLabel', {'0.03', '0.1', '0.3', '1', '3', '10', '30'});
    [~, i2] = min(abs(G.distance_km - 2));
    text(ax, 2.2, G.(rx(q) + "_gain_dBi_azimuth")(i2) + 4, 'On the azimuth', 'FontName', c.font, 'FontSize', 9, 'Color', c.accent, 'FontWeight', 'bold');
    text(ax, 2.2, G.(rx(q) + "_gain_dBi_90deg")(i2) - 4, '90° off the azimuth', 'FontName', c.font, 'FontSize', 9, 'Color', c.context, 'FontWeight', 'bold');
end
ib = find(G.fs_phi_azimuth <= p.fs.beamwidth_deg / 2, 1, 'first');
gfss = max(G.fss_gain_dBi_azimuth);
viz_page_rev1(fig, sprintf("On its azimuth the fixed link points almost straight at ground devices beyond %.1f km; the FSS dish gives them at most %.1f dBi", G.distance_km(ib), gfss), ...
    "Step 2. Receiver gain toward a device at 1.5 m on the receiver's azimuth and 90 degrees off it, from the off-axis angle on a 4/3 Earth.", ...
    "Source: nicklasorte/7GHz_UWB_NRPM, matlab/example_ground_figures_rev1.m and matlab/viz/tg02_gain_rev1.m; ITU-R F.699 and RR Appendix 7/8 patterns.", ...
    sprintf("Two panels of gain against distance. The fixed link reaches its main beam toward ground devices on its azimuth beyond %.1f km; 90 degrees off, it stays in the far sidelobes. The FSS dish gives ground devices at most %.1f dBi.", G.distance_km(ib), gfss), ...
    "tg02_gain", out_dir);
close(fig);
