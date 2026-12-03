%TG08_RINGS_REV1 Step 8: where the aggregate comes from, by distance, one figure per receiver.
[c, ~, res, out_dir] = tg_setup_rev1();
R = readtable(fullfile(res, 'tg_rings.csv'), 'TextType', 'string');
rx = ["fs", "fss"]; nml = ["fixed link", "FSS earth station"];
pops = ["indoor_trad", "handheld"]; pl = ["Indoor", "Handheld"];
for q = 1:2
    fig = figure('Visible', 'off', 'Units', 'inches', 'Position', [0 0 11 8.5], 'Color', 'w');
    ax = tg_axes_rev1(fig, [0.10 0.15 0.70 0.52], c, '', 'Radius from the receiver (km)', 'Cumulative share of the mean aggregate');
    for k = 1:2
        for s = ["none", "hold"]
            r = R(R.receiver == rx(q) & R.population == pops(k) & R.short_path_rule == s, :);
            col = c.accent; if k == 2, col = c.context; end
            st = "-"; if s == "hold", st = "--"; end
            semilogx(ax, r.radius_km, r.cumulative_share, st, 'Color', col, 'LineWidth', 2);
            lab = pl(k) + ", no clutter < 0.25 km"; if s == "hold", lab = pl(k) + ", 0.25 km loss held"; end
            yk = 0.62 - 0.06 * (2 * (k - 1) + (s == "hold"));   % key block in the empty middle of the plot
            semilogx(ax, [0.35 0.55], [yk yk], st, 'Color', col, 'LineWidth', 2);
            text(ax, 0.6, yk, lab, 'FontName', c.font, 'FontSize', 10, 'Color', col, 'FontWeight', 'bold');
        end
    end
    xline(ax, 0.25, ':', '0.25 km', 'Color', c.text, 'FontName', c.font, 'FontSize', 9);
    set(ax, 'XScale', 'log'); xlim(ax, [0.02 60]); ylim(ax, [0 1.02]);
    r = R(R.receiver == rx(q) & R.population == "indoor_trad" & R.short_path_rule == "none", :);
    [~, i] = min(abs(r.radius_km - 0.25)); s25 = r.cumulative_share(i);
    rh = R(R.receiver == rx(q) & R.population == "indoor_trad" & R.short_path_rule == "hold", :);
    [~, i] = min(abs(rh.radius_km - 5)); h5 = rh.cumulative_share(i);
    hl = sprintf("With no clutter loss inside 0.25 km, devices within 250 m give %.0f%% of the indoor aggregate at the %s; with the 0.25 km loss held, devices within 5 km give %.0f%%", 100 * s25, nml(q), 100 * h5);
    tg_page_rev1(fig, hl, ...
        sprintf("Step 8, %s. Mean aggregate (ITU-R SM.1757 integral method) built up by radius, ITM at 20%% of time, P.2108 and P.2109 averaged in linear power, densities 500/km^2 indoors and 7/km^2 handheld.", nml(q)), ...
        "Source: nicklasorte/7GHz_UWB_NRPM, matlab/example_ground_figures_rev1.m and matlab/viz/tg08_rings_rev1.m.", ...
        sprintf("Cumulative share of the mean aggregate against radius for the %s, indoor and handheld populations, both short-path rules. %s.", nml(q), hl), "tg08_rings_" + rx(q), out_dir);
    close(fig);
end
