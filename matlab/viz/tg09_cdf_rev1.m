%TG09_CDF_REV1 Step 9: aggregate I/N over location realizations against every criterion.
[c, ~, res, out_dir] = tg_setup_rev1();
D = readtable(fullfile(res, 'tg_draws.csv'), 'TextType', 'string');
C = readtable(fullfile(res, 'tg_criteria.csv'), 'TextType', 'string');
fig = figure('Visible', 'off', 'Units', 'inches', 'Position', [0 0 11 8.5], 'Color', 'w');
pan = struct('rx', {"fs", "fs", "fss", "fss"}, 'prop', {"ITM, 20% of time", "ITM, 4.5e-05% of time, in-packet", "ITM, 20% of time", "ITM, 0.03% of time, in-packet"}, ...
    'ttl', {"(a) Fixed link, long-term", "(b) Fixed link, short-term", "(c) FSS, long-term", "(d) FSS, short-term (0.03%)"}, ...
    'crit', {"Long-term, F.758", "Short-term, ECC 327", ["Long-term, S.1432", "Long-term, -10.5 dB"], "Short-term, -6 dB"});
pops = ["handheld", "indoor_trad", "indoor_mix"]; cl = [c.context; c.accent; c.text];
for k = 1:4
    ax = tg_axes_rev1(fig, [0.05 + 0.24 * (k - 1) 0.15 0.19 0.52], c, pan(k).ttl, 'Aggregate I/N (dB)', 'Share of location realizations');
    for j = 1:3
        for s = ["none", "hold"]
            v = sort(D.IN_dB(D.receiver == pan(k).rx & D.propagation == pan(k).prop & D.population == pops(j) & D.short_path_rule == s));
            st = "-"; if s == "hold", st = "--"; end
            plot(ax, v, (1:numel(v))' / numel(v), st, 'Color', cl(j, :), 'LineWidth', 1.5);
        end
    end
    for cc = pan(k).crit
        xv = C.IN_dB(C.receiver == pan(k).rx & C.criterion == cc);
        xline(ax, xv, '-', sprintf('%g dB', xv), 'Color', c.alert, 'LineWidth', 1.4, 'FontName', c.font, 'FontSize', 8, 'LabelVerticalAlignment', 'bottom');
    end
    xlim(ax, [-60 25]); ylim(ax, [0 1]);
end
axk = findobj(fig, 'Type', 'axes'); axk = axk(end - 1);                 % panel (b): empty right half
text(axk, -4, 0.45, sprintf('Gray: handheld\nBlue: indoor, trad.\nDark: indoor, mix\nDashed: 0.25 km\nloss held'), 'FontName', c.font, 'FontSize', 8, 'Color', c.text);
L = D(D.propagation == "ITM, 20% of time" & D.receiver == "fss" & D.short_path_rule == "none", :);
p975 = groupsummary(L, 'population', @(x) prctile(x, 97.5), 'IN_dB');
viz_page_rev1(fig, sprintf("Only the FSS long-term criteria are at risk: the worst 2.5%% of realizations reach %.1f dB, above -20 dB but below -10.5 dB; every short-term criterion is met", max(p975{:, end})), ...
    "Step 9. Aggregate I/N per location realization (1,000 per case), ITM over flat terrain, P.2108 and P.2109 draws, in-packet +7.3 dB for short-term. FSS criteria -10.5 dB (80%) and -6 dB (99.97%) as specified [CONFIRM source].", ...
    "Source: nicklasorte/7GHz_UWB_NRPM, matlab/example_ground_figures_rev1.m and matlab/viz/tg09_cdf_rev1.m.", ...
    sprintf("Four panels of cumulative distributions of aggregate I/N against criteria lines. At the FSS earth station under the no-clutter rule, the upper 2.5 percent reaches %.1f dB, above the -20 dB criterion and below -10.5 dB. Short-term criteria are met in every case.", max(p975{:, end})), ...
    "tg09_cdf", out_dir);
close(fig);
