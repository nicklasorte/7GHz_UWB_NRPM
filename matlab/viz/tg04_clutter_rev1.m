%TG04_CLUTTER_REV1 Step 4: P.2108 clutter loss at the device end, at each receiver's frequency.
%   Computed here at each receiver's frequency with p2108_terrestrial_rev1
%   (nicklasorte/itu_p2108); tg_clutter.csv holds 7.4 GHz only.
[c, p, ~, out_dir] = tg_setup_rev1();
root = string(fileparts(fileparts(fileparts(fileparts(mfilename('fullpath'))))));   % folder holding the sibling clones
ground_uwb_deps_rev1(root, false, true, false);
rx = ["fs", "fss"]; nml = ["fixed link", "FSS earth station"]; fr = [p.fs.f_MHz p.fss.f_MHz];
d = logspace(log10(0.03), log10(40), 200)'; pl = [5 50 95]; cl = [c.context; c.accent; c.text];
xt = {'XTick', [0.03 0.1 0.25 1 3 10 30], 'XTickLabel', {'0.03', '0.1', '0.25', '1', '3', '10', '30'}};
for q = 1:2
    Ln = zeros(numel(d), 3); Lh = Ln;
    for k = 1:3
        ok = d >= 0.25;
        Ln(ok, k) = p2108_terrestrial_rev1(fr(q) / 1000, d(ok), pl(k) + zeros(nnz(ok), 1));   % none: no clutter loss below 0.25 km
        Lh(:, k) = p2108_terrestrial_rev1(fr(q) / 1000, max(d, 0.25), pl(k) + zeros(numel(d), 1));   % hold: 0.25 km value below it
    end
    fig = figure('Visible', 'off', 'Units', 'inches', 'Position', [0 0 11 8.5], 'Color', 'w');
    ax = tg_axes_rev1(fig, [0.10 0.15 0.80 0.52], c, '', 'Distance (km)', 'Clutter loss (dB)');
    patch(ax, [0.03 0.25 0.25 0.03], [0 0 50 50], c.panel, 'EdgeColor', 'none');
    text(ax, 0.034, 47, 'P.2108 not defined below 0.25 km', 'FontName', c.font, 'FontSize', 10, 'Color', c.text);
    text(ax, 0.034, 43, 'Dashed: 0.25 km loss held', 'FontName', c.font, 'FontSize', 10, 'Color', c.text);
    text(ax, 0.034, 39.5, 'Solid: no clutter loss', 'FontName', c.font, 'FontSize', 10, 'Color', c.text);
    for k = 1:3
        semilogx(ax, d, Ln(:, k), '-', 'Color', cl(k, :), 'LineWidth', 1.8);
        semilogx(ax, d, Lh(:, k), '--', 'Color', cl(k, :), 'LineWidth', 1.2);
        [~, i] = min(abs(d - 10));
        text(ax, 11, Ln(i, k) + 1.6, sprintf('%d%% of locations', pl(k)), 'FontName', c.font, 'FontSize', 10, 'Color', cl(k, :), 'FontWeight', 'bold');
    end
    set(ax, 'XScale', 'log', xt{:}); xlim(ax, [0.03 40]); ylim(ax, [0 50]);
    [~, i1] = min(abs(d - 1));
    hl = sprintf("Clutter takes %.0f dB off a ground device's signal 1 km from the %s (50%% of locations); inside 0.25 km nothing is defined, and the rule choice is worth %.0f dB", Ln(i1, 2), nml(q), Lh(1, 2));
    tg_page_rev1(fig, hl, ...
        sprintf("Step 4, %s. ITU-R P.2108 section 3.2 at %g MHz, one terminal in clutter (the device), 5, 50, and 95 percent of locations. Two rules below 0.25 km bracket every result.", nml(q), fr(q)), ...
        "Source: nicklasorte/7GHz_UWB_NRPM, matlab/viz/tg04_clutter_rev1.m; P.2108 from nicklasorte/itu_p2108 (p2108_terrestrial_rev1).", ...
        sprintf("Clutter loss against distance at three location percentages, %g MHz. Median %.1f dB at 1 km and %.1f dB at 0.25 km; undefined below 0.25 km.", fr(q), Ln(i1, 2), Lh(1, 2)), ...
        "tg04_clutter_" + rx(q), out_dir);
    close(fig);
end
