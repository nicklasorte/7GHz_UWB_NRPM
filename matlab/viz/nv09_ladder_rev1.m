%NV09_LADDER_REV1 Plain view 9: the worst case as assumptions move from most cautious toward realistic.
[c, ~, res, out_dir] = tg_setup_rev1();
L = readtable(fullfile(res, 'nv_ladder.csv'), 'TextType', 'string');
fig = figure('Visible', 'off', 'Units', 'inches', 'Position', [0 0 11 8.5], 'Color', 'w');
short = ["Most cautious", "+ Clutter within 250 m", "+ Mixed buildings", "+ Measured EIRP", "+ Densities as totals (5% active)"];
rx = ["fss", "fs"]; cols = [c.alert; c.accent]; lab = ["Satellite dish", "Fixed link"];
ax = tg_axes_rev1(fig, [0.10 0.22 0.70 0.45], c, '', '', 'Worst-case I/N, everyday (dB)');
V = [L.p97_5_IN_dB(L.receiver == rx(1)), L.p97_5_IN_dB(L.receiver == rx(2))];
for q = 1:2
    v = V(:, q);
    stairs(ax, [0.5 (1:numel(v)) + 0.5], [v; v(end)], '-', 'Color', cols(q, :), 'LineWidth', 2.4);
    for k = 1:numel(v)
        up = v(k) >= max(V(k, :));
        text(ax, k, v(k) + 1.6 * (2 * up - 1), sprintf('%.1f', v(k)), 'HorizontalAlignment', 'center', 'FontName', c.font, 'FontSize', 9.5, 'Color', cols(q, :), 'FontWeight', 'bold');
    end
    up = v(end) >= max(V(end, :));
    text(ax, numel(v) + 0.6, v(end) + 1.6 * (2 * up - 1), lab(q), 'FontName', c.font, 'FontSize', 11, 'Color', cols(q, :), 'FontWeight', 'bold');
end
yline(ax, -20, '--', 'Everyday limit, -20 dB', 'Color', c.text, 'FontName', c.font, 'FontSize', 9, 'LabelHorizontalAlignment', 'right');
set(ax, 'XTick', 1:5, 'XTickLabel', short, 'XTickLabelRotation', 20, 'FontSize', 10); xlim(ax, [0.5 5.5]); ylim(ax, [-50 -10]);
vf = L.p97_5_IN_dB(L.receiver == "fss");
tg_page_rev1(fig, sprintf("The satellite dish's worst case falls from %.1f dB to %.1f dB, %.0f dB under the limit, as three cautious assumptions are relaxed, and to %.1f dB if the densities count all devices", vf(1), vf(4), -20 - vf(4), vf(5)), ...
    "Upper end (97.5%) of the indoor-device aggregate, long-term, with each change added on top of the previous ones. The last step applies only if the ECC Report 327 densities count all devices, not only active ones [CONFIRM].", ...
    "Source: nicklasorte/7GHz_UWB_NRPM, matlab/example_ground_plain_data_rev1.m and matlab/viz/nv09_ladder_rev1.m.", ...
    sprintf("Step lines of worst-case I/N as assumptions change cumulatively. Satellite dish: %.1f dB to %.1f dB. Fixed link: %.1f dB to %.1f dB.", vf(1), vf(end), L.p97_5_IN_dB(find(L.receiver == "fs", 1)), L.p97_5_IN_dB(find(L.receiver == "fs", 1, 'last'))), ...
    "nv09_ladder", out_dir);
close(fig);
