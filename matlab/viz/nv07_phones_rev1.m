%NV07_PHONES_REV1 Plain view 7: how many phones it would take to reach the everyday limit.
[c, ~, res, out_dir] = tg_setup_rev1();
T = readtable(fullfile(res, 'nv_single.csv'));
fig = figure('Visible', 'off', 'Units', 'inches', 'Position', [0 0 11 8.5], 'Color', 'w');
ax = tg_axes_rev1(fig, [0.10 0.15 0.80 0.52], c, '', 'Distance of every phone from the receiver (km)', 'Phones transmitting at once to reach the limit');
loglog(ax, T.distance_km, T.fs_devices_to_criterion_outdoor, '-', 'Color', c.accent, 'LineWidth', 2.4);
loglog(ax, T.distance_km, T.fss_devices_to_criterion_outdoor, '-', 'Color', c.context, 'LineWidth', 2.4);
set(ax, 'XScale', 'log', 'YScale', 'log'); xlim(ax, [0.3 20]); ylim(ax, [1 1e8]);
set(ax, 'XTick', [0.3 0.5 1 2 5 10 20], 'XTickLabel', {'0.3', '0.5', '1', '2', '5', '10', '20'}, 'YTick', 10.^(0:2:8), 'YTickLabel', {'1', '100', '10,000', '1 million', '100 million'}, 'FontSize', 10);
[~, i1] = min(abs(T.distance_km - 1));
nfs = T.fs_devices_to_criterion_outdoor(i1); nfss = T.fss_devices_to_criterion_outdoor(i1);
plot(ax, [1 1], [nfs nfss], 'o', 'MarkerFaceColor', c.text, 'MarkerEdgeColor', 'w', 'MarkerSize', 8);
text(ax, 1.08, nfs / 4, sprintf('Fixed link: %s phones at 1 km', local_fmt(nfs)), 'FontName', c.font, 'FontSize', 11, 'Color', c.accent, 'FontWeight', 'bold');
text(ax, 1.08, nfss * 4, sprintf('Satellite dish: %s phones at 1 km', local_fmt(nfss)), 'HorizontalAlignment', 'left', 'VerticalAlignment', 'bottom', 'FontName', c.font, 'FontSize', 11, 'Color', c.context, 'FontWeight', 'bold');
tg_page_rev1(fig, sprintf("It would take about %s phones transmitting at once, all 1 km from the fixed link on its path, to reach its everyday limit, and about %s for the satellite dish", local_fmt(nfs), local_fmt(nfss)), ...
    "Number of identical outdoor handheld devices, all at the same distance on the receiver's azimuth and all transmitting, whose combined power reaches I/N = -20 dB. ITM at 20% of time, clutter at 50% of locations.", ...
    "Source: nicklasorte/7GHz_UWB_NRPM, terrestrial UWB analysis; matlab/viz/nv07_phones_rev1.m.", ...
    sprintf("Log-log lines of phones needed against distance. At 1 km: %s for the fixed link and %s for the satellite dish.", local_fmt(nfs), local_fmt(nfss)), ...
    "nv07_phones", out_dir);
close(fig);

function s = local_fmt(x)
%LOCAL_FMT Round to two significant figures with thousands separators.
s = char(string(round(x, 2, 'significant')));
s = regexprep(s, '(\d)(?=(\d{3})+$)', '$1,');
end
