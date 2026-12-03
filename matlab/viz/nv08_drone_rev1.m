%NV08_DRONE_REV1 Plain view 8: a phone compared with a drone at the same distance from the fixed link.
[c, p, res, out_dir] = tg_setup_rev1();
T = readtable(fullfile(res, 'nv_drone.csv'));
fig = figure('Visible', 'off', 'Units', 'inches', 'Position', [0 0 11 8.5], 'Color', 'w');
ax = tg_axes_rev1(fig, [0.10 0.15 0.62 0.52], c, '', 'Distance from the fixed-link receiver (km)', 'I/N (dB)');
S = {T.drone_beam_centerline_dB, T.drone_122m_dB, T.phone_outdoor_dB, T.phone_indoor_dB};
lab = ["Drone in the beam", "Drone at 122 m (400 ft)", "Phone outdoors", "Phone indoors"];
cols = [c.alert; c.text; c.accent; c.context];
ynud = [4 -4 0 0];
for k = 1:4
    semilogx(ax, T.distance_km, S{k}, '-o', 'Color', cols(k, :), 'MarkerFaceColor', cols(k, :), 'LineWidth', 2, 'MarkerSize', 6);
    text(ax, T.distance_km(end) * 1.12, S{k}(end) + ynud(k), lab(k), 'FontName', c.font, 'FontSize', 11, 'Color', cols(k, :), 'FontWeight', 'bold');
end
yline(ax, p.fs.in_long_dB, '--', 'Everyday limit, -20 dB', 'Color', c.text, 'FontName', c.font, 'FontSize', 9, 'LabelHorizontalAlignment', 'left');
set(ax, 'XScale', 'log'); xlim(ax, [0.4 14]); ylim(ax, [-90 30]);
set(ax, 'XTick', [0.5 1 2 5 10], 'XTickLabel', {'0.5', '1', '2', '5', '10'});
[~, i2] = min(abs(T.distance_km - 2));
gap = T.drone_beam_centerline_dB(i2) - T.phone_outdoor_dB(i2);
tg_page_rev1(fig, sprintf("At 2 km a drone flying in the fixed link's beam is %.0f dB stronger than a phone on the ground: the drone, not the phone, is what the limits need to manage", gap), ...
    "One device at the regulatory limit (-41.3 dBm/MHz). Drone: free space (paper 2). Phone: ITM over flat terrain with clutter at 50% of locations; indoor adds median building loss.", ...
    "Source: nicklasorte/7GHz_UWB_NRPM, matlab/fs_drone_approach_rev1.m and the terrestrial UWB analysis; matlab/viz/nv08_drone_rev1.m.", ...
    sprintf("Four lines of I/N against distance. At 2 km: drone in the beam %.1f dB, drone at 122 m %.1f dB, phone outdoors %.1f dB, phone indoors %.1f dB.", ...
        T.drone_beam_centerline_dB(i2), T.drone_122m_dB(i2), T.phone_outdoor_dB(i2), T.phone_indoor_dB(i2)), ...
    "nv08_drone", out_dir);
close(fig);
