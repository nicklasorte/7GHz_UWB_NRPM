%NV06_WHERE_REV1 Plain view 6: where the interference comes from, by distance band.
[c, ~, res, out_dir] = tg_setup_rev1();
R = readtable(fullfile(res, 'tg_rings.csv'), 'TextType', 'string');
bands = [0 0.25 1 5 60]; blab = ["Within 250 m", "250 m to 1 km", "1 to 5 km", "Beyond 5 km"];
cases = struct('rx', {"fss", "fss", "fs", "fs"}, 'rule', {"none", "hold", "none", "hold"}, ...
    'lab', {"Satellite dish, cautious", "Satellite dish, buildings counted", "Fixed link, cautious", "Fixed link, buildings counted"});
sh = zeros(numel(cases), numel(blab));
for k = 1:numel(cases)
    r = R(R.receiver == cases(k).rx & R.population == "indoor_trad" & R.short_path_rule == cases(k).rule, :);
    cum = interp1(r.radius_km, r.cumulative_share, bands(2:end), 'linear', 1);
    sh(k, :) = diff([0 cum]) * 100;
end
cols = [c.alert; c.accent; c.context; c.light];
fig = figure('Visible', 'off', 'Units', 'inches', 'Position', [0 0 11 8.5], 'Color', 'w');
ax = tg_axes_rev1(fig, [0.30 0.20 0.64 0.42], c, '', 'Share of the indoor-device interference (%)', '');
b = barh(ax, 1:numel(cases), sh, 0.6, 'stacked', 'EdgeColor', 'none');
for j = 1:numel(blab), b(j).FaceColor = cols(j, :); end
for k = 1:numel(cases)
    x0 = 0;
    for j = 1:numel(blab)
        if sh(k, j) >= 7, text(ax, x0 + sh(k, j) / 2, k, sprintf('%.0f%%', sh(k, j)), 'HorizontalAlignment', 'center', 'FontName', c.font, 'FontSize', 10, 'Color', 'w', 'FontWeight', 'bold'); end
        x0 = x0 + sh(k, j);
    end
end
set(ax, 'YTick', 1:numel(cases), 'YTickLabel', [cases.lab], 'YDir', 'reverse', 'FontSize', 11, 'TickLength', [0 0]); xlim(ax, [0 100]); ylim(ax, [0.4 numel(cases) + 0.6]);
for j = 1:numel(blab)
    text(ax, (j - 1) * 25, numel(cases) + 0.95, blab(j), 'FontName', c.font, 'FontSize', 10, 'Color', cols(j, :) * 0.8, 'FontWeight', 'bold');
end
tg_page_rev1(fig, sprintf("At the satellite dish, devices within 250 m make up %.0f%% of the indoor-device interference under the cautious assumption; the question is what is next door, not what is across town", sh(1, 1)), ...
    "Mean aggregate from indoor devices (500 per km^2, traditional buildings), long-term, split by distance from the receiver. Cautious: no clutter loss within 250 m.", ...
    "Source: nicklasorte/7GHz_UWB_NRPM, terrestrial UWB analysis; matlab/viz/nv06_where_rev1.m.", ...
    sprintf("Stacked bars of the share of interference by distance band. Satellite dish, cautious: %.0f%% from within 250 m. Fixed link, cautious: %.0f%% from within 250 m.", sh(1, 1), sh(3, 1)), ...
    "nv06_where", out_dir);
close(fig);
