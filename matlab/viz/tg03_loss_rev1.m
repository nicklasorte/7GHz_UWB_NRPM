%TG03_LOSS_REV1 Step 3: basic transmission loss, ITM over flat terrain against free space.
[c, p, res, out_dir] = tg_setup_rev1();
L = readtable(fullfile(res, 'tg_loss.csv'));
ae_km = p.geo.k_factor * p.geo.re_km;
hz = @(h) sqrt(2 * ae_km * h / 1000);
hzn = [hz(1.5) + hz(p.fs.h_m), hz(1.5) + hz(p.fss.h_m)];
fig = figure('Visible', 'off', 'Units', 'inches', 'Position', [0 0 11 8.5], 'Color', 'w');
ax = tg_axes_rev1(fig, [0.07 0.15 0.40 0.52], c, '(a) Fixed link, 1.5 m to 55 m, 7400 MHz', 'Distance (km)', 'Basic transmission loss (dB)');
semilogx(ax, L.distance_km, L.fs_FS_dB, '-', 'Color', c.context, 'LineWidth', 2.5);
semilogx(ax, L.distance_km, L.fs_ITM50_dB, '-', 'Color', c.text, 'LineWidth', 1.4);
semilogx(ax, L.distance_km, L.fs_ITM20_dB, '-', 'Color', c.accent, 'LineWidth', 1.8);
semilogx(ax, L.distance_km, L.fs_ITM0p005_dB, '--', 'Color', c.alert, 'LineWidth', 1.4);
xline(ax, hzn(1), ':', sprintf('Radio horizon %.1f km', hzn(1)), 'Color', c.text, 'FontName', c.font, 'FontSize', 8);
set(ax, 'XScale', 'log'); xlim(ax, [1 60]); ylim(ax, [100 230]);
set(ax, 'XTick', [1 2 5 10 20 50], 'XTickLabel', {'1', '2', '5', '10', '20', '50'});
text(ax, 1.2, 214, 'Free space (gray), ITM 50% (dark), 20% (blue), 0.005% (dashed)', 'FontName', c.font, 'FontSize', 8.5, 'Color', c.text);
ax2 = tg_axes_rev1(fig, [0.57 0.15 0.40 0.52], c, '(b) What ITM adds over free space', 'Distance (km)', 'ITM minus free space (dB)');
semilogx(ax2, L.distance_km, L.fs_ITM20_dB - L.fs_FS_dB, '-', 'Color', c.accent, 'LineWidth', 1.8);
semilogx(ax2, L.distance_km, L.fss_ITM20_dB - L.fss_FS_dB, '-', 'Color', c.context, 'LineWidth', 1.8);
xline(ax2, hzn(1), ':', 'Color', c.accent); xline(ax2, hzn(2), ':', 'Color', c.context);
set(ax2, 'XScale', 'log'); xlim(ax2, [1 60]); ylim(ax2, [-1 60]);
set(ax2, 'XTick', [1 2 5 10 20 50], 'XTickLabel', {'1', '2', '5', '10', '20', '50'});
d0 = L.distance_km(find(L.fs_ITM20_dB - L.fs_FS_dB > 0.5, 1)); d1 = L.distance_km(find(L.fss_ITM20_dB - L.fss_FS_dB > 0.5, 1));
text(ax2, 1.2, 8, sprintf('Fixed link: ITM equals free space to %.0f km', d0), 'FontName', c.font, 'FontSize', 9, 'Color', c.accent, 'FontWeight', 'bold');
text(ax2, 1.2, 3, sprintf('FSS: ITM equals free space to %.0f km', d1), 'FontName', c.font, 'FontSize', 9, 'Color', c.context, 'FontWeight', 'bold');
viz_page_rev1(fig, sprintf("Over flat terrain ITM equals free space to %.0f km for the fixed link and %.0f km for the FSS earth station, then adds loss toward the radio horizon", d0, d1), ...
    "Step 3. NTIA ITM v1.4 point-to-point over a flat profile (climate 5, N0 301, vertical polarization, mode 13, 50% confidence), never below free space. 20% of time shown in (b). No P.452.", ...
    "Source: nicklasorte/7GHz_UWB_NRPM, matlab/ground_path_loss_rev1.m and matlab/viz/tg03_loss_rev1.m; ITM from nicklasorte/matlab_itm.", ...
    sprintf("Two panels. (a) Loss against distance for free space and ITM at 50, 20, and 0.005 percent of time. (b) ITM minus free space: zero to %.0f km for the fixed link and %.0f km for the FSS earth station, then rising past the radio horizons at %.1f and %.1f km.", d0, d1, hzn), ...
    "tg03_loss", out_dir);
close(fig);
