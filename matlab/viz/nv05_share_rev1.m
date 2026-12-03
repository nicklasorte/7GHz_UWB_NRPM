%NV05_SHARE_REV1 Plain view 5: share of neighborhood layouts over the everyday limit.
[c, ~, res, out_dir] = tg_setup_rev1();
D = readtable(fullfile(res, 'tg_draws.csv'), 'TextType', 'string');
L = D(D.propagation == "ITM, 20% of time", :);
G = groupsummary(L, {'receiver', 'population', 'short_path_rule'}, @(x) 100 * mean(x > -20), 'IN_dB');
G.lab = replace(replace(G.receiver, "fss", "Satellite dish"), "fs", "Fixed link") + ", " + ...
    replace(replace(replace(G.population, "handheld", "phones outdoors"), "indoor_trad", "indoor devices"), "indoor_mix", "indoor, mixed buildings") + ...
    replace(replace(G.short_path_rule, "none", " (cautious)"), "hold", " (buildings counted)");
G = sortrows(G, size(G, 2) - 1, 'descend');
v = G{:, end - 1};
fig = figure('Visible', 'off', 'Units', 'inches', 'Position', [0 0 11 8.5], 'Color', 'w');
ax = tg_axes_rev1(fig, [0.40 0.15 0.52 0.52], c, '', 'Neighborhood layouts over the limit (%)', '');
for k = 1:height(G)
    col = c.context; if v(k) > 0, col = c.alert; end
    barh(ax, k, v(k), 0.6, 'FaceColor', col, 'EdgeColor', 'none');
    text(ax, v(k) + 1, k, sprintf('%.1f%%', v(k)), 'FontName', c.font, 'FontSize', 9.5, 'Color', c.text, 'FontWeight', 'bold');
end
set(ax, 'YTick', 1:height(G), 'YTickLabel', G.lab, 'YDir', 'reverse', 'FontSize', 9.5, 'TickLength', [0 0]); xlim(ax, [0 105]); ylim(ax, [0.4 height(G) + 0.6]);
nz = nnz(v == 0);
over = G(v > 0, :);
if all(over.short_path_rule == "none")
    tail = "; every case that does go over assumes no clutter loss within 250 m";
else
    tail = "";
end
tg_page_rev1(fig, sprintf("In %d of %d cases, none of 1,000 neighborhood layouts goes over the everyday limit%s", nz, height(G), tail), ...
    "Share of 1,000 random layouts of devices (positions, clutter, buildings) whose aggregate I/N exceeds -20 dB at 20% of time. Cautious: no clutter loss within 250 m.", ...
    "Source: nicklasorte/7GHz_UWB_NRPM, terrestrial UWB analysis; matlab/viz/nv05_share_rev1.m.", ...
    sprintf("Sorted bars of the percentage of layouts over the limit. %d of %d cases have none; the highest is %.1f%% (%s).", nz, height(G), v(1), G.lab(1)), ...
    "nv05_share", out_dir);
close(fig);
