%TG06_BUDGET_REV1 Step 6: link budget for one device 1 km out on the receiver's azimuth, one figure per receiver.
[c, ~, res, out_dir] = tg_setup_rev1();
T = readtable(fullfile(res, 'tg_budget.csv'), 'TextType', 'string');
rx = ["fs", "fss"]; nml = ["fixed link", "FSS earth station"];
labs = ["EIRP", "Feeder", "Antenna gain", "Basic loss (ITM)", "Clutter (50%)", "Building (indoor)", "Interference I"];
for q = 1:2
    fig = figure('Visible', 'off', 'Units', 'inches', 'Position', [0 0 11 8.5], 'Color', 'w');
    ax = tg_axes_rev1(fig, [0.10 0.17 0.80 0.50], c, '', '', 'Power density (dBm/MHz)');
    r = T(T.receiver == rx(q) & T.indoor, :);
    o = T(T.receiver == rx(q) & ~T.indoor, :);
    steps = [r.eirp_dBm_MHz, r.feeder_dB, r.gain_dBi, r.basic_loss_dB, r.clutter_dB, r.building_dB];
    lvl = cumsum(steps); prev = [0, lvl(1:end - 1)];
    for k = 1:numel(steps)
        y0 = prev(k); y1 = lvl(k); if k == 1, y0 = 0; end
        col = c.context; if steps(k) > 0 && k > 1, col = c.accent; end; if k == 1, col = c.text; end
        patch(ax, k + [-0.35 0.35 0.35 -0.35], [y0 y0 y1 y1], col, 'EdgeColor', 'none');
        text(ax, k, max(y0, y1) + 5, sprintf('%+.1f', steps(k)), 'HorizontalAlignment', 'center', 'FontName', c.font, 'FontSize', 10, 'Color', c.text);
    end
    patch(ax, 7 + [-0.35 0.35 0.35 -0.35], [-200 -200 lvl(end) lvl(end)], c.alert, 'EdgeColor', 'none');   % from the axis floor
    yline(ax, r.N_dBm_MHz, '--', sprintf('Noise N = %.1f dBm/MHz', r.N_dBm_MHz), 'Color', c.text, 'FontName', c.font, 'FontSize', 9, 'LabelHorizontalAlignment', 'left');
    text(ax, 3.6, 35, sprintf('Indoor: I/N = %.1f dB', r.IN_dB), 'FontName', c.font, 'FontSize', 11, 'Color', c.alert, 'FontWeight', 'bold');
    text(ax, 3.6, 22, sprintf('Outdoor (no building loss): I/N = %.1f dB', o.IN_dB), 'FontName', c.font, 'FontSize', 11, 'Color', c.alert, 'FontWeight', 'bold');
    set(ax, 'XTick', 1:7, 'XTickLabel', labs, 'XTickLabelRotation', 20, 'FontSize', 10); xlim(ax, [0.4 7.6]); ylim(ax, [-200 50]);
    hl = sprintf("One outdoor device 1 km out gives I/N = %.1f dB at the %s, %.0f dB below the -20 dB criterion; clutter is the term that keeps it low", o.IN_dB, nml(q), -20 - o.IN_dB);
    tg_page_rev1(fig, hl, ...
        sprintf("Step 6, %s. Device at 1.5 m, -41.3 dBm/MHz, 1 km out on the receiver's azimuth. ITM at 20%% of time, P.2108 at 50%% of locations, P.2109 traditional at 50%% for the indoor case.", nml(q)), ...
        "Source: nicklasorte/7GHz_UWB_NRPM, matlab/example_ground_figures_rev1.m and matlab/viz/tg06_budget_rev1.m.", ...
        sprintf("Waterfall from EIRP through feeder loss, antenna gain, basic loss, clutter, and building loss to the interference level, against the noise line, for the %s. Outdoor I/N %.1f dB; indoor %.1f dB.", nml(q), o.IN_dB, r.IN_dB), ...
        "tg06_budget_" + rx(q), out_dir);
    close(fig);
end
