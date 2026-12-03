%NV01_DISTANCE_REV1 Plain view 1: how close one phone has to be to reach the everyday limit.
[c, ~, ~, out_dir] = tg_setup_rev1();
here = fileparts(mfilename('fullpath'));
Dd = readtable(fullfile(here, '..', '..', 'docs', 'dow_results', 'ground', 'ground_single_distances.csv'), 'TextType', 'string');
pick = @(rx, sc) Dd.farthest_km_at_or_above(Dd.receiver == rx & Dd.scenario == sc & Dd.criterion == "Long-term");
v = [pick("Fixed link", "No clutter"), pick("Fixed link", "Clutter 50%, 0.25 km loss held"), pick("FSS earth station", "No clutter"), pick("FSS earth station", "Clutter 50%, 0.25 km loss held")];
v(isnan(v)) = 0;
lab = ["Fixed link: phone in an open field,\nright on the link's path", "Fixed link: phone among buildings", "Satellite dish: phone in the open", "Satellite dish: phone among buildings"];
fig = figure('Visible', 'off', 'Units', 'inches', 'Position', [0 0 11 8.5], 'Color', 'w');
ax = tg_axes_rev1(fig, [0.30 0.18 0.62 0.48], c, '', 'Distance from the receiver (km)', '');
for k = 1:4
    col = c.context; if k == 1, col = c.accent; end
    barh(ax, k, v(k), 0.55, 'FaceColor', col, 'EdgeColor', 'none');
    if v(k) > 0, t = sprintf('%.1f km', v(k)); if v(k) < 1, t = sprintf('%.0f m', 1000 * v(k)); end, else, t = 'Never'; end
    text(ax, v(k) + 0.15, k, t, 'FontName', c.font, 'FontSize', 13, 'FontWeight', 'bold', 'Color', c.text);
end
set(ax, 'YTick', 1:4, 'YTickLabel', compose(lab), 'YDir', 'reverse', 'FontSize', 11, 'TickLength', [0 0]);
xlim(ax, [0 9]); ylim(ax, [0.4 4.6]);
tg_page_rev1(fig, sprintf("One phone can only reach the everyday limit if it is in the open and close: %.1f km on the fixed link's path, %.0f m from the dish", v(1), 1000 * v(3)), ...
    "Distance at which one handheld UWB device, transmitting at least 20% of the time, reaches I/N = -20 dB (the limit allowed 20% of the time). Among buildings, clutter loss is applied at 50% of locations.", ...
    "Source: nicklasorte/7GHz_UWB_NRPM, terrestrial UWB analysis; matlab/viz/nv01_distance_rev1.m.", ...
    sprintf("Horizontal bars. One phone in an open field on the fixed link's path reaches the limit out to %.1f km; among buildings it never does. Near the satellite dish it reaches the limit within %.0f m.", v(1), 1000 * v(3)), ...
    "nv01_distance", out_dir);
close(fig);
