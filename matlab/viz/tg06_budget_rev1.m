%TG06_BUDGET_REV1 Step 6: link budget for one device 1 km out on each receiver's azimuth.
[c, ~, res, out_dir] = tg_setup_rev1();
T = readtable(fullfile(res, 'tg_budget.csv'), 'TextType', 'string');
fig = figure('Visible', 'off', 'Units', 'inches', 'Position', [0 0 11 8.5], 'Color', 'w');
rx = ["fs", "fss"]; ttl = ["(a) Fixed link", "(b) FSS earth station"];
labs = ["EIRP", "Feeder", "Antenna gain", "Basic loss (ITM)", "Clutter (50%)", "Building (indoor)", "Interference I"];
for q = 1:2
    ax = tg_axes_rev1(fig, [0.07 + 0.48 * (q - 1) 0.15 0.40 0.52], c, ttl(q), '', 'Power density (dBm/MHz)');
    r = T(T.receiver == rx(q) & T.indoor, :);
    steps = [r.eirp_dBm_MHz, r.feeder_dB, r.gain_dBi, r.basic_loss_dB, r.clutter_dB, r.building_dB];
    lvl = cumsum(steps);
    prev = [0, lvl(1:end - 1)];
    for k = 1:numel(steps)
        y0 = prev(k); y1 = lvl(k); if k == 1, y0 = 0; end
        col = c.context; if steps(k) > 0 && k > 1, col = c.accent; end; if k == 1, col = c.text; end
        patch(ax, k + [-0.35 0.35 0.35 -0.35], [y0 y0 y1 y1], col, 'EdgeColor', 'none');
        text(ax, k, max(y0, y1) + 4, sprintf('%+.1f', steps(k)), 'HorizontalAlignment', 'center', 'FontName', c.font, 'FontSize', 8.5, 'Color', c.text);
    end
    patch(ax, 7 + [-0.35 0.35 0.35 -0.35], [-200 -200 lvl(end) lvl(end)], c.alert, 'EdgeColor', 'none');   % from the axis floor, so it doesn't cover the text
    yline(ax, r.N_dBm_MHz, '--', sprintf('Noise N = %.1f dBm/MHz', r.N_dBm_MHz), 'Color', c.text, 'FontName', c.font, 'FontSize', 8, 'LabelHorizontalAlignment', 'left');
    o = T(T.receiver == rx(q) & ~T.indoor, :);
    text(ax, 2.6, 35, sprintf('Indoor: I/N = %.1f dB\nOutdoor (no building loss): I/N = %.1f dB', r.IN_dB, o.IN_dB), 'FontName', c.font, 'FontSize', 9.5, 'Color', c.alert, 'FontWeight', 'bold');
    set(ax, 'XTick', 1:7, 'XTickLabel', labs, 'XTickLabelRotation', 30); xlim(ax, [0.4 7.6]); ylim(ax, [-200 50]);
end
fsr = T(T.receiver == "fs" & ~T.indoor, :); fssr = T(T.receiver == "fss" & ~T.indoor, :);
viz_page_rev1(fig, sprintf("One outdoor device 1 km out gives I/N = %.1f dB at the fixed link and %.1f dB at the FSS earth station; clutter is the term that keeps it low", fsr.IN_dB, fssr.IN_dB), ...
    "Step 6. Device at 1.5 m, -41.3 dBm/MHz, 1 km out on the receiver's azimuth. ITM at 20% of time, P.2108 at 50% of locations, P.2109 traditional at 50% for the indoor case.", ...
    "Source: nicklasorte/7GHz_UWB_NRPM, matlab/example_ground_figures_rev1.m and matlab/viz/tg06_budget_rev1.m.", ...
    sprintf("Two waterfall charts from EIRP through feeder loss, antenna gain, basic loss, clutter, and building loss to the interference level, against the noise line. Outdoor I/N is %.1f dB at the fixed link and %.1f dB at the FSS earth station.", fsr.IN_dB, fssr.IN_dB), ...
    "tg06_budget", out_dir);
close(fig);
