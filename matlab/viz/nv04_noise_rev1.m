%NV04_NOISE_REV1 Plain view 4: how much the receiver's noise floor rises.
[c, ~, res, out_dir] = tg_setup_rev1();
D = readtable(fullfile(res, 'tg_draws.csv'), 'TextType', 'string');
rise = @(in) 10 * log10(1 + 10.^(in / 10));
lab = ["Reference: I/N = -20 dB limit", "Fixed link, worst case, cautious", "Fixed link, worst case, buildings counted", ...
    "Satellite dish, worst case, cautious", "Satellite dish, worst case, buildings counted", "Reference: I/N = -6 dB limit"];
v = [-20, tg_upper_rev1(D, "fs", "ITM, 20% of time", "none"), tg_upper_rev1(D, "fs", "ITM, 20% of time", "hold"), ...
    tg_upper_rev1(D, "fss", "ITM, 20% of time", "none"), tg_upper_rev1(D, "fss", "ITM, 20% of time", "hold"), -6];
r = rise(v);
fig = figure('Visible', 'off', 'Units', 'inches', 'Position', [0 0 11 8.5], 'Color', 'w');
ax = tg_axes_rev1(fig, [0.36 0.18 0.56 0.48], c, '', 'Rise of the receiver noise floor (dB)', '');
for k = 1:numel(v)
    col = c.accent; if k == 1 || k == numel(v), col = c.light; end
    barh(ax, k, r(k), 0.55, 'FaceColor', col, 'EdgeColor', 'none');
    text(ax, r(k) + 0.02, k, sprintf('%.2f dB (%.1f%%)', r(k), 100 * (10^(r(k) / 10) - 1)), 'FontName', c.font, 'FontSize', 11, 'FontWeight', 'bold', 'Color', c.text);
end
set(ax, 'YTick', 1:numel(v), 'YTickLabel', lab, 'YDir', 'reverse', 'FontSize', 10.5, 'TickLength', [0 0]); xlim(ax, [0 1.4]); ylim(ax, [0.4 numel(v) + 0.6]);
tg_page_rev1(fig, sprintf("Even the worst ground case raises the satellite dish's noise floor by %.2f dB, about %.0f%%, for 20%% of the time", r(4), 100 * (10^(r(4) / 10) - 1)), ...
    "Noise-floor rise = 10 log10(1 + I/N), for the worst population at the upper end of 1,000 neighborhood layouts, long-term (20% of time). Cautious: no clutter loss within 250 m.", ...
    "Source: nicklasorte/7GHz_UWB_NRPM, terrestrial UWB analysis; matlab/viz/nv04_noise_rev1.m.", ...
    sprintf("Bars of noise-floor rise. The -20 dB limit itself is a %.2f dB rise; the worst ground case at the satellite dish is %.2f dB; the -6 dB limit is %.2f dB.", r(1), r(4), r(end)), ...
    "nv04_noise", out_dir);
close(fig);
