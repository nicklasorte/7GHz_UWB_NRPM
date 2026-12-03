%TG08_RINGS_REV1 Step 8: where the aggregate comes from, by distance.
[c, ~, res, out_dir] = tg_setup_rev1();
R = readtable(fullfile(res, 'tg_rings.csv'), 'TextType', 'string');
fig = figure('Visible', 'off', 'Units', 'inches', 'Position', [0 0 11 8.5], 'Color', 'w');
rx = ["fs", "fss"]; ttl = ["(a) Fixed link", "(b) FSS earth station"];
pops = ["indoor_trad", "handheld"]; pl = ["Indoor", "Handheld"];
for q = 1:2
    ax = tg_axes_rev1(fig, [0.07 + 0.48 * (q - 1) 0.15 0.40 0.52], c, ttl(q), 'Radius from the receiver (km)', 'Cumulative share of the mean aggregate');
    for k = 1:2
        for s = ["none", "hold"]
            r = R(R.receiver == rx(q) & R.population == pops(k) & R.short_path_rule == s, :);
            col = c.accent; if k == 2, col = c.context; end
            st = "-"; if s == "hold", st = "--"; end
            semilogx(ax, r.radius_km, r.cumulative_share, st, 'Color', col, 'LineWidth', 1.8);
        end
    end
    xline(ax, 0.25, ':', '0.25 km', 'Color', c.text, 'FontName', c.font, 'FontSize', 8);
    set(ax, 'XScale', 'log'); xlim(ax, [0.02 60]); ylim(ax, [0 1.02]);
    text(ax, 0.025, 0.95, 'Blue: indoor; gray: handheld. Solid: no clutter < 0.25 km; dashed: held', 'FontName', c.font, 'FontSize', 8.5, 'Color', c.text);
    r = R(R.receiver == rx(q) & R.population == "indoor_trad" & R.short_path_rule == "none", :);
    [~, i] = min(abs(r.radius_km - 0.25)); s25(q) = r.cumulative_share(i); %#ok<SAGROW>
end
viz_page_rev1(fig, sprintf("Under the no-clutter rule, devices within 250 m give %.0f%% of the indoor aggregate at the fixed link and %.0f%% at the FSS earth station", 100 * s25(1), 100 * s25(2)), ...
    "Step 8. Mean aggregate (ITU-R SM.1757 integral method) built up by radius, ITM at 20% of time, P.2108 and P.2109 averaged in linear power, active densities 500/km^2 indoors and 7/km^2 handheld.", ...
    "Source: nicklasorte/7GHz_UWB_NRPM, matlab/example_ground_figures_rev1.m and matlab/viz/tg08_rings_rev1.m.", ...
    sprintf("Cumulative share of the mean aggregate against radius. With no clutter loss inside 0.25 km, the nearest devices dominate (%.0f and %.0f percent); with the 0.25 km loss held, the contribution spreads out to several kilometres.", 100 * s25), ...
    "tg08_rings", out_dir);
close(fig);
