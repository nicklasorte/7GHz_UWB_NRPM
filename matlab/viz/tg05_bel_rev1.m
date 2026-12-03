%TG05_BEL_REV1 Step 5: P.2109 building entry loss for indoor devices, at each receiver's frequency.
%   Computed here at each receiver's frequency with bel_itu_p2109_rev1
%   (nicklasorte/BEL_itu_p2109); tg_bel.csv holds 7.4 GHz only.
[c, p, ~, out_dir] = tg_setup_rev1();
root = string(fileparts(fileparts(fileparts(fileparts(mfilename('fullpath'))))));   % folder holding the sibling clones
ground_uwb_deps_rev1(root, false, false, true);
rx = ["fs", "fss"]; nml = ["fixed link", "FSS earth station"]; fr = [p.fs.f_MHz p.fss.f_MHz];
pb = (0.01:0.01:0.99)';
ty = ["traditional", "traditional", "thermally_efficient", "thermally_efficient"]; th = [0 30 0 30];
lb = ["Traditional, 0°", "Traditional, 30°", "Thermally efficient, 0°", "Thermally efficient, 30°"];
for q = 1:2
    cl = [c.accent; c.accent; c.alert; c.alert]; st = ["-", "--", "-", "--"];
    B = zeros(numel(pb), 4);
    for k = 1:4, B(:, k) = bel_itu_p2109_rev1(fr(q), pb, th(k), ty(k)); end
    fig = figure('Visible', 'off', 'Units', 'inches', 'Position', [0 0 11 8.5], 'Color', 'w');
    ax = tg_axes_rev1(fig, [0.10 0.15 0.80 0.52], c, '', 'Building entry loss (dB)', 'Probability the loss is not exceeded');
    [~, i] = min(abs(pb - 0.5));
    for k = 1:4
        plot(ax, B(:, k), pb, st(k), 'Color', cl(k, :), 'LineWidth', 1.8);
        yk = 0.32 - 0.06 * (k - 1);   % key block in the empty lower right
        plot(ax, [57 62], [yk yk], st(k), 'Color', cl(k, :), 'LineWidth', 1.8);
        text(ax, 63, yk, lb(k), 'FontName', c.font, 'FontSize', 10, 'Color', cl(k, :), 'FontWeight', 'bold');
    end
    yline(ax, 0.5, ':', 'Color', c.text); xlim(ax, [0 80]); ylim(ax, [0 1]);
    hl = sprintf("Indoor devices lose a median %.0f dB getting out of a traditional building and %.0f dB from a thermally efficient one at the %s's frequency, with a wide spread", B(i, 1), B(i, 3), nml(q));
    tg_page_rev1(fig, hl, ...
        sprintf("Step 5, %s. ITU-R P.2109 building entry loss at %g MHz for horizontal (0 deg) and 30 deg paths. Drawn per device in the aggregate; populations use all traditional or a 50/50 mix.", nml(q), fr(q)), ...
        "Source: nicklasorte/7GHz_UWB_NRPM, matlab/viz/tg05_bel_rev1.m; P.2109 from nicklasorte/BEL_itu_p2109 (bel_itu_p2109_rev1).", ...
        sprintf("Cumulative distributions of building entry loss at %g MHz. Medians at 0 degrees: %.1f dB traditional and %.1f dB thermally efficient.", fr(q), B(i, 1), B(i, 3)), ...
        "tg05_bel_" + rx(q), out_dir);
    close(fig);
end
