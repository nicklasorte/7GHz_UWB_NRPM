%TG05_BEL_REV1 Step 5: P.2109 building entry loss for indoor devices.
[c, ~, res, out_dir] = tg_setup_rev1();
B = readtable(fullfile(res, 'tg_bel.csv'));
fig = figure('Visible', 'off', 'Units', 'inches', 'Position', [0 0 11 8.5], 'Color', 'w');
ax = tg_axes_rev1(fig, [0.10 0.15 0.80 0.52], c, 'P.2109 building entry loss, 7.4 GHz', 'Building entry loss (dB)', 'Probability the loss is not exceeded');
nm = ["traditional_0deg_dB", "traditional_30deg_dB", "thermally_efficient_0deg_dB", "thermally_efficient_30deg_dB"];
lb = ["Traditional, 0°", "Traditional, 30°", "Thermally efficient, 0°", "Thermally efficient, 30°"];
cl = [c.accent; c.accent; c.alert; c.alert]; st = ["-", "--", "-", "--"];
for k = 1:4
    plot(ax, B.(nm(k)), B.probability, st(k), 'Color', cl(k, :), 'LineWidth', 1.8);
    [~, i] = min(abs(B.probability - 0.5));
    text(ax, B.(nm(k))(i) + 1, 0.5 + 0.06 * (k - 2.5), lb(k), 'FontName', c.font, 'FontSize', 9, 'Color', cl(k, :), 'FontWeight', 'bold');
end
yline(ax, 0.5, ':', 'Color', c.text); xlim(ax, [0 80]); ylim(ax, [0 1]);
[~, i] = min(abs(B.probability - 0.5));
viz_page_rev1(fig, sprintf("Indoor devices lose a median %.0f dB getting out of a traditional building and %.0f dB from a thermally efficient one, with a wide spread", ...
        B.traditional_0deg_dB(i), B.thermally_efficient_0deg_dB(i)), ...
    "Step 5. ITU-R P.2109 building entry loss at 7.4 GHz for horizontal (0 deg) and 30 deg paths. Drawn per device in the aggregate; populations use all traditional or a 50/50 mix.", ...
    "Source: nicklasorte/7GHz_UWB_NRPM, matlab/viz/tg05_bel_rev1.m; P.2109 from nicklasorte/BEL_itu_p2109 (bel_itu_p2109_rev1).", ...
    sprintf("Cumulative distributions of building entry loss. Medians: %.1f dB traditional and %.1f dB thermally efficient at 0 degrees.", B.traditional_0deg_dB(i), B.thermally_efficient_0deg_dB(i)), ...
    "tg05_bel", out_dir);
close(fig);
