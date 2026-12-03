%TG03_LOSS_REV1 Step 3: basic transmission loss, ITM over flat terrain against free space, one figure per receiver.
[c, p, res, out_dir] = tg_setup_rev1();
L = readtable(fullfile(res, 'tg_loss.csv'));
ae_km = p.geo.k_factor * p.geo.re_km;
hz = @(h) sqrt(2 * ae_km * h / 1000);
rx = ["fs", "fss"]; nml = ["fixed link", "FSS earth station"];
hrx = [p.fs.h_m p.fss.h_m]; fr = [p.fs.f_MHz p.fss.f_MHz];
xt = {'XTick', [1 2 5 10 20 50], 'XTickLabel', {'1', '2', '5', '10', '20', '50'}};
for q = 1:2
    hzn = hz(1.5) + hz(hrx(q));
    fsl = L.(rx(q) + "_FS_dB"); i20 = L.(rx(q) + "_ITM20_dB");
    d0 = L.distance_km(find(i20 - fsl > 0.5, 1));
    fig = figure('Visible', 'off', 'Units', 'inches', 'Position', [0 0 11 8.5], 'Color', 'w');
    ax = tg_axes_rev1(fig, [0.08 0.15 0.40 0.52], c, sprintf('(a) Loss, 1.5 m to %g m, %g MHz', hrx(q), fr(q)), 'Distance (km)', 'Basic transmission loss (dB)');
    semilogx(ax, L.distance_km, fsl, '-', 'Color', c.context, 'LineWidth', 2.5);
    semilogx(ax, L.distance_km, L.(rx(q) + "_ITM50_dB"), '-', 'Color', c.text, 'LineWidth', 1.4);
    semilogx(ax, L.distance_km, i20, '-', 'Color', c.accent, 'LineWidth', 1.8);
    semilogx(ax, L.distance_km, L.(rx(q) + "_ITM0p005_dB"), '--', 'Color', c.alert, 'LineWidth', 1.4);
    xline(ax, hzn, ':', sprintf('Radio horizon %.1f km', hzn), 'Color', c.text, 'FontName', c.font, 'FontSize', 8);
    set(ax, 'XScale', 'log', xt{:}); xlim(ax, [1 60]); ylim(ax, [100 230]);
    text(ax, 1.15, 222, 'Free space (gray), ITM 50% (dark),', 'FontName', c.font, 'FontSize', 9, 'Color', c.text);
    text(ax, 1.15, 214, 'ITM 20% (blue), ITM 0.005% (dashed)', 'FontName', c.font, 'FontSize', 9, 'Color', c.text);
    ax2 = tg_axes_rev1(fig, [0.57 0.15 0.40 0.52], c, '(b) What ITM adds over free space, 20% of time', 'Distance (km)', 'ITM minus free space (dB)');
    semilogx(ax2, L.distance_km, i20 - fsl, '-', 'Color', c.accent, 'LineWidth', 2);
    xline(ax2, hzn, ':', 'Color', c.text);
    set(ax2, 'XScale', 'log', xt{:}); xlim(ax2, [1 60]); ylim(ax2, [-1 60]);
    text(ax2, 1.15, 8, sprintf('ITM equals free space to %.0f km', d0), 'FontName', c.font, 'FontSize', 10, 'Color', c.accent, 'FontWeight', 'bold');
    hl = sprintf("Over flat terrain, ITM equals free space out to %.0f km for the %s, then adds loss toward the %.1f km radio horizon", d0, nml(q), hzn);
    tg_page_rev1(fig, hl, ...
        sprintf("Step 3, %s. NTIA ITM v1.4 point-to-point over a flat profile (climate 5, N0 301, vertical polarization, mode 13, 50%% confidence), never below free space. No P.452.", nml(q)), ...
        "Source: nicklasorte/7GHz_UWB_NRPM, matlab/ground_path_loss_rev1.m and matlab/viz/tg03_loss_rev1.m; ITM from nicklasorte/matlab_itm.", ...
        sprintf("Two panels for the %s. (a) Loss against distance for free space and ITM at 50, 20, and 0.005 percent of time. (b) ITM minus free space: zero to %.0f km, then rising past the radio horizon at %.1f km.", nml(q), d0, hzn), ...
        "tg03_loss_" + rx(q), out_dir);
    close(fig);
end
