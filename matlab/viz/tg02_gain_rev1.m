%TG02_GAIN_REV1 Step 2: receiver antenna gain toward a ground device, one figure per receiver.
[c, p, res, out_dir] = tg_setup_rev1();
G = readtable(fullfile(res, 'tg_gain.csv'));
rx = ["fs", "fss"]; nml = ["fixed link", "FSS earth station"]; pat = ["ITU-R F.699 pattern", "RR Appendix 7/8 pattern"];
pk = [p.fs.g_dBi p.fss.g_dBi];
ib = find(G.fs_phi_azimuth <= p.fs.beamwidth_deg / 2, 1, 'first');
gfss = max(G.fss_gain_dBi_azimuth);
hl = [sprintf("On its azimuth the fixed link points almost straight at ground devices beyond %.1f km; 90%s off, they sit in its far sidelobes", G.distance_km(ib), char(176)), ...
      sprintf("The FSS dish gives a ground device at most %.1f dBi, %.1f dB below its %.1f dBi peak", gfss, p.fss.g_dBi - gfss, p.fss.g_dBi)];
for q = 1:2
    fig = figure('Visible', 'off', 'Units', 'inches', 'Position', [0 0 11 8.5], 'Color', 'w');
    ax = tg_axes_rev1(fig, [0.10 0.15 0.80 0.52], c, '', 'Distance from the receiver (km)', 'Gain toward the device (dBi)');
    semilogx(ax, G.distance_km, G.(rx(q) + "_gain_dBi_azimuth"), '-', 'Color', c.accent, 'LineWidth', 2.2);
    semilogx(ax, G.distance_km, G.(rx(q) + "_gain_dBi_90deg"), '-', 'Color', c.context, 'LineWidth', 1.8);
    yline(ax, pk(q), ':', sprintf('Peak %.1f dBi', pk(q)), 'Color', c.text, 'FontName', c.font, 'FontSize', 9, 'LabelHorizontalAlignment', 'left');
    set(ax, 'XScale', 'log'); xlim(ax, [0.03 40]); ylim(ax, [-20 55]);
    set(ax, 'XTick', [0.03 0.1 0.3 1 3 10 30], 'XTickLabel', {'0.03', '0.1', '0.3', '1', '3', '10', '30'});
    [~, i2] = min(abs(G.distance_km - 2));
    text(ax, 2.2, G.(rx(q) + "_gain_dBi_azimuth")(i2) + 4, 'On the azimuth', 'FontName', c.font, 'FontSize', 10, 'Color', c.accent, 'FontWeight', 'bold');
    text(ax, 2.2, G.(rx(q) + "_gain_dBi_90deg")(i2) - 4, sprintf('90%s off the azimuth', char(176)), 'FontName', c.font, 'FontSize', 10, 'Color', c.context, 'FontWeight', 'bold');
    tg_page_rev1(fig, hl(q), ...
        sprintf("Step 2, %s (%s). Gain toward a device at 1.5 m on the receiver's azimuth and 90 degrees off it, from the off-axis angle on a 4/3 Earth.", nml(q), pat(q)), ...
        "Source: nicklasorte/7GHz_UWB_NRPM, matlab/example_ground_figures_rev1.m and matlab/viz/tg02_gain_rev1.m.", ...
        sprintf("Gain against distance for the %s, on its azimuth and 90 degrees off. %s.", nml(q), hl(q)), "tg02_gain_" + rx(q), out_dir);
    close(fig);
end
