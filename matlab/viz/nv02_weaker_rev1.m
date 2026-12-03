%NV02_WEAKER_REV1 Plain view 2: how much weaker a phone's signal gets on the way to the fixed link.
[c, ~, res, out_dir] = tg_setup_rev1();
B = readtable(fullfile(res, 'tg_budget.csv'), 'TextType', 'string');
r = B(B.receiver == "fs" & B.indoor == 0, :);
ri = B(B.receiver == "fs" & B.indoor == 1, :);
steps = [-r.basic_loss_dB, -r.clutter_dB, -ri.building_dB];
lab = ["Distance (1 km of open air)", "Buildings and trees around the phone", "A building wall (phone indoors)"];
fig = figure('Visible', 'off', 'Units', 'inches', 'Position', [0 0 11 8.5], 'Color', 'w');
ax = tg_axes_rev1(fig, [0.32 0.20 0.58 0.44], c, '', 'Loss (dB)', '');
for k = 1:3
    col = c.context; if k == 2, col = c.accent; end
    barh(ax, k, steps(k), 0.55, 'FaceColor', col, 'EdgeColor', 'none');
    text(ax, steps(k) + 2, k, sprintf('%.0f dB = %s times weaker', steps(k), local_times(steps(k))), 'FontName', c.font, 'FontSize', 12, 'FontWeight', 'bold', 'Color', c.text);
end
set(ax, 'YTick', 1:3, 'YTickLabel', lab, 'YDir', 'reverse', 'FontSize', 11, 'TickLength', [0 0]); xlim(ax, [0 170]); ylim(ax, [0.4 3.6]);
tg_page_rev1(fig, sprintf("Buildings and trees alone make a phone's signal %s times weaker before it reaches the fixed link", local_times(steps(2))), ...
    sprintf("Losses for one phone 1 km from the fixed link, on its path. Net result outdoors: I/N = %.1f dB, %s times below the receiver's own noise.", r.IN_dB, local_times(-r.IN_dB)), ...
    "Source: nicklasorte/7GHz_UWB_NRPM, terrestrial UWB analysis; matlab/viz/nv02_weaker_rev1.m.", ...
    sprintf("Three bars of loss in dB with plain equivalents: distance %.0f dB, clutter %.0f dB (%s times), building wall %.0f dB.", steps(1), steps(2), local_times(steps(2)), steps(3)), ...
    "nv02_weaker", out_dir);
close(fig);

function s = local_times(dB)
%LOCAL_TIMES Plain-language power ratio for a dB value, rounded to two significant figures.
x = 10^(dB / 10);
if x >= 1e9, s = sprintf('%.2g billion', x / 1e9);
elseif x >= 1e6, s = sprintf('%.2g million', x / 1e6);
else, s = char(string(round(x, 2, 'significant'))); s = regexprep(s, '(\d)(?=(\d{3})+$)', '$1,');
end
end
