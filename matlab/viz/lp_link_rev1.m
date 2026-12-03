%LP_LINK_REV1 Figures for the terrestrial I/N-to-link-performance section (rungs 2-7).
%   lp01_acm_fs: fixed-link adaptive modulation with the ground aggregate held for a fade sweep.
%   lp02_waveform_fs, lp02_waveform_fss: peak-to-average of the aggregate waveform against the strongest device's share.
%   lp03_fec_fss: FSS aggregate I/N against the post-FEC failure points (Es/N0 6 dB).
%   Data: docs/dow_results/ground_link/ (example_ground_link_rev1.m).
[c, p, ~, out_dir] = tg_setup_rev1();
res = fullfile(fileparts(mfilename('fullpath')), '..', '..', 'docs', 'dow_results', 'ground_link');
A = readtable(fullfile(res, 'acm_ground_cases.csv'), 'TextType', 'string');
S = readtable(fullfile(res, 'acm_ground_sweep.csv'));
W = readtable(fullfile(res, 'agg_waveform.csv'), 'TextType', 'string');
B = readtable(fullfile(res, 'fss_fec_margin.csv'), 'TextType', 'string');
src = "Source: nicklasorte/7GHz_UWB_NRPM, matlab/example_ground_link_rev1.m and matlab/viz/lp_link_rev1.m.";

%% lp01: fixed-link ACM
fig = figure('Visible', 'off', 'Units', 'inches', 'Position', [0 0 11 8.5], 'Color', 'w');
ax = tg_axes_rev1(fig, [0.08 0.15 0.40 0.52], c, '(a) Throughput against fade depth', 'Fade depth (dB)', 'Throughput (Mbit/s)');
stairs(ax, S.fade_dB, S.no_interference_Mbps, '-', 'Color', c.context, 'LineWidth', 3);
stairs(ax, S.fade_dB, S.case4_Mbps, '-', 'Color', c.accent, 'LineWidth', 1.4);
text(ax, 1, 60, 'Gray: no interference', 'FontName', c.font, 'FontSize', 10, 'Color', c.context, 'FontWeight', 'bold');
text(ax, 1, 40, sprintf('Blue: worst ground case, rare peak (I/N %.1f dB)', A.IN_dB(4)), 'FontName', c.font, 'FontSize', 10, 'Color', c.accent, 'FontWeight', 'bold');
xlim(ax, [0 50]); ylim(ax, [0 280]);
ax2 = tg_axes_rev1(fig, [0.57 0.15 0.40 0.52], c, '(b) Throughput lost, by case', 'Fade depth (dB)', 'Throughput lost (Mbit/s)');
cl = [c.alert; c.context; c.text; c.accent];
lw = [3.5 0 0 1.4];
for k = [1 4]                                                     % everyday case wide underneath, rare peak thin on top
    loss = S.no_interference_Mbps - S.(sprintf('case%d_Mbps', k));
    stem(ax2, S.fade_dB(loss > 0), loss(loss > 0), 'Color', cl(k, :), 'Marker', 'none', 'LineWidth', lw(k));
end
text(ax2, 1, 42, sprintf('Rare peak (I/N %.1f dB): a step down in %.1f%% of fade depths', A.IN_dB(4), 100 * A.share_of_fades_0_40dB_with_a_step_down(4)), 'FontName', c.font, 'FontSize', 9.5, 'Color', c.accent, 'FontWeight', 'bold');
text(ax2, 1, 37, sprintf('Everyday upper (I/N %.1f dB): %.1f%% of fade depths', A.IN_dB(1), 100 * A.share_of_fades_0_40dB_with_a_step_down(1)), 'FontName', c.font, 'FontSize', 9.5, 'Color', c.alert, 'FontWeight', 'bold');
text(ax2, 1, 32, 'Buildings counted, ECC 327 densities, median: no step at any fade', 'FontName', c.font, 'FontSize', 9.5, 'Color', c.text);
xlim(ax2, [0 50]); ylim(ax2, [0 45]);
hl = sprintf("Ground devices cost the fixed link a modulation step only when a fade sits within %.2f dB of a boundary: %.1f%% of fade depths at the everyday worst case, an average of %.2f Mbit/s", ...
    A.threshold_rise_dB(1), 100 * A.share_of_fades_0_40dB_with_a_step_down(1), A.mean_throughput_loss_0_40dB_Mbps(1));
tg_page_rev1(fig, hl, ...
    "Rungs 2-4, fixed link. Cambium PTP 820C NTIA, 30 MHz, 40 km wanted link (paper 2). The ground aggregate's I/N is held over the sweep; noise-like interference raises every threshold by 10 log10(1 + I/N). Shares are over fade depths 0-40 dB.", src, ...
    sprintf("Two panels. (a) Throughput against fade depth with and without the worst rare-peak ground case; the curves nearly coincide. (b) Throughput lost: single one-step losses at %.1f%% of fade depths for the everyday worst case.", 100 * A.share_of_fades_0_40dB_with_a_step_down(1)), ...
    "lp01_acm_fs", out_dir);
close(fig);

%% lp02: aggregate waveform, per receiver
rx = ["fs", "fss"]; nml = ["fixed link", "FSS earth station"];
for q = 1:2
    w = W(W.receiver == rx(q), :);
    one = w(w.scenario == "One device", :); eq = w(endsWith(w.scenario, "equal devices"), :); re = w(w.scenario == "97.5th-percentile realization", :);
    fig = figure('Visible', 'off', 'Units', 'inches', 'Position', [0 0 11 8.5], 'Color', 'w');
    ax = tg_axes_rev1(fig, [0.10 0.15 0.80 0.52], c, '', 'Strongest device''s share of the total interference', 'Peak-to-average ratio, 99.99% (dB)');
    yline(ax, 9.64, '--', 'Gaussian noise, 9.6 dB', 'Color', c.text, 'FontName', c.font, 'FontSize', 9, 'LabelHorizontalAlignment', 'left');
    plot(ax, re.top_share, re.papr_9999_dB, 'o', 'MarkerFaceColor', c.accent, 'MarkerEdgeColor', 'w', 'MarkerSize', 8);
    plot(ax, eq.top_share, eq.papr_9999_dB, 's', 'MarkerFaceColor', c.context, 'MarkerEdgeColor', 'w', 'MarkerSize', 9);
    plot(ax, one.top_share, one.papr_9999_dB, 'd', 'MarkerFaceColor', c.alert, 'MarkerEdgeColor', 'w', 'MarkerSize', 11);
    text(ax, 0.97, one.papr_9999_dB + 0.5, 'One device', 'FontName', c.font, 'FontSize', 10, 'Color', c.alert, 'FontWeight', 'bold', 'HorizontalAlignment', 'right');
    for k = 1:height(eq), text(ax, eq.top_share(k) * 1.08, eq.papr_9999_dB(k) + 0.35, eq.scenario(k), 'FontName', c.font, 'FontSize', 9, 'Color', c.context); end
    text(ax, 0.012, 15.5, 'Blue: the 21 realizations around the worst case''s 97.5th percentile', 'FontName', c.font, 'FontSize', 10, 'Color', c.accent, 'FontWeight', 'bold');
    set(ax, 'XScale', 'log', 'XTick', [0.01 0.03 0.1 0.3 1], 'XTickLabel', {'1%', '3%', '10%', '30%', '100%'}); xlim(ax, [0.01 1.1]); ylim(ax, [8 17]);
    hl = sprintf("At the %s, the worst-case aggregate is close to noise: rare peaks %.1f dB above the mean, against %.1f dB for one device and 9.6 dB for Gaussian noise", nml(q), median(re.papr_9999_dB), one.papr_9999_dB);
    tg_page_rev1(fig, hl, ...
        sprintf("Rung 5, %s. Sum of independent IEEE 802.15.4z HRP packets (simultaneously active, random time offsets) weighted by the device power shares of the worst case (indoor, no clutter < 0.25 km), plus Gaussian noise for the remainder, through the receive filter.", nml(q)), src, ...
        sprintf("Scatter of the 99.99%% peak-to-average ratio against the strongest device's share. Worst-case realizations: median share %.0f%%, median ratio %.1f dB. One device: %.1f dB.", 100 * median(re.top_share), median(re.papr_9999_dB), one.papr_9999_dB), ...
        "lp02_waveform_" + rx(q), out_dir);
    close(fig);
end

%% lp03: FSS against post-FEC failure
fig = figure('Visible', 'off', 'Units', 'inches', 'Position', [0 0 11 8.5], 'Color', 'w');
ax = tg_axes_rev1(fig, [0.36 0.15 0.58 0.52], c, '', 'Aggregate I/N (dB)', '');
n = height(B);
for k = 1:n
    col = c.accent; if contains(B.scenario(k), "held"), col = c.context; end
    plot(ax, [-40 B.IN_dB(k)], [k k], '-', 'Color', col, 'LineWidth', 6);
    text(ax, B.IN_dB(k) + 0.4, k, sprintf('%.1f dB', B.IN_dB(k)), 'FontName', c.font, 'FontSize', 10, 'Color', c.text);
end
lim = B.IN_dB(1) + [B.margin_to_dvbs_error_free_limit_dB(1), B.margin_to_ldpc_half_failure_dB(1), B.margin_to_ldpc_3q_failure_dB(1)];
lb = ["DVB-S error-free to here", "LDPC 1/2 fails", "LDPC 3/4 fails"];
for k = 1:3
    xline(ax, lim(k), ':', sprintf('%s (%+.0f dB)', lb(k), lim(k)), 'Color', c.alert, 'FontName', c.font, 'FontSize', 9, 'LabelVerticalAlignment', 'top', 'LineWidth', 1.4);
end
set(ax, 'YTick', 1:n, 'YTickLabel', B.scenario, 'YDir', 'reverse', 'FontSize', 9.5); ylim(ax, [0.4 n + 0.6]); xlim(ax, [-40 6]);
hl = sprintf("Even the satellite dish's worst rare peak sits %.1f dB below where the most fragile modeled decoder fails; the everyday worst case sits %.1f dB below", min(B.margin_to_ldpc_3q_failure_dB), B.margin_to_ldpc_3q_failure_dB(1));
tg_page_rev1(fig, hl, ...
    "Rung 7, FSS earth station. Failure points from paper 2 with the real HRP waveform in the 25 MHz receiver at Es/N0 = 6 dB: DVB-S (RS + Viterbi) and DVB-S2 LDPC rates 1/2 and 3/4, worst of the receiver designs modeled. The satellite operating point is assumed [CONFIRM: modem and C/N].", src, ...
    sprintf("Bars of FSS aggregate I/N by case against vertical lines at the post-FEC failure points (%+.0f, %+.0f, and %+.0f dB). Smallest margin %.1f dB.", lim, min(B.margin_to_ldpc_3q_failure_dB)), ...
    "lp03_fec_fss", out_dir);
close(fig);
