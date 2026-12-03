%VIZ14_PULSED_FEC_REV1 Figure: is HRP UWB noise-like inside the victim receivers, and does FEC help?
%   Reads docs/dow_results/pulsed/*.csv written by example_pulsed_uwb_rev1.m.
%   (a) APD of one HRP packet in the fixed-link and FSS receivers against
%       Gaussian noise, (b) the packet's power envelope in the fixed-link
%       receiver, (c) recreation of NTIA TR-02-393 thresholds, (d) post-FEC
%       BER with the HRP waveform against Gaussian interference.
%   Writes docs/figures/viz/viz14_pulsed_fec.{png,pdf,alt.txt}.

here = fileparts(mfilename('fullpath'));
addpath(fullfile(here, '..'));
res = fullfile(here, '..', '..', 'docs', 'dow_results', 'pulsed');
out_dir = string(fullfile(here, '..', '..', 'docs', 'figures', 'viz'));
c = viz_colors_rev1();
A = readtable(fullfile(res, 'hrp_apd.csv'));
E = readtable(fullfile(res, 'hrp_envelope_fixed_link.csv'));
R = readtable(fullfile(res, 'hrp_in_receivers.csv'), 'TextType', 'string');
C = readtable(fullfile(res, 'sanders_recreation.csv'));
D = readtable(fullfile(res, 'fec_hrp_vs_gauss.csv'));
Q = readtable(fullfile(res, 'qam_penalty.csv'), 'TextType', 'string');

fig = figure('Visible', 'off', 'Units', 'inches', 'Position', [0 0 11 8.5], 'Color', 'w');
% (a) APD
ax1 = axes(fig, 'Position', [0.07 0.44 0.38 0.25]); hold(ax1, 'on');
semilogy(ax1, A.level_dB_re_mean, A.apd_gaussian, '-', 'Color', c.context, 'LineWidth', 3);
semilogy(ax1, A.level_dB_re_mean, A.apd_fixed_link, '-', 'Color', c.accent, 'LineWidth', 1.8);
semilogy(ax1, A.level_dB_re_mean, A.apd_fss, '--', 'Color', c.text, 'LineWidth', 1.4);
set(ax1, 'YScale', 'log'); xlim(ax1, [-10 20]); ylim(ax1, [1e-5 1]);
text(ax1, 11.2, 4e-5, 'Gaussian noise', 'FontName', c.font, 'FontSize', 8.5, 'Color', c.context, 'FontWeight', 'bold');
text(ax1, 3, 3e-4, sprintf('HRP packet: fixed link (solid), FSS (dashed)\n%.1f dB peak-to-average at 99.99%%', R.papr_9999_dB(1)), ...
    'FontName', c.font, 'FontSize', 8.5, 'Color', c.accent, 'FontWeight', 'bold');
xlabel(ax1, 'Instantaneous power above the in-packet mean (dB)'); ylabel(ax1, 'Share of time exceeded');
title(ax1, '(a) Amplitude probability distribution in the receiver', 'FontWeight', 'normal', 'FontSize', 10);
set(ax1, 'FontName', c.font, 'FontSize', 9, 'XColor', c.text, 'YColor', c.text); box(ax1, 'off');
% (b) envelope
ax2 = axes(fig, 'Position', [0.56 0.44 0.40 0.25]); hold(ax2, 'on');
plot(ax2, E.t_us, max(E.power_dB_re_mean, -30), '-', 'Color', c.accent, 'LineWidth', 0.5);
yline(ax2, 10, '--', 'Color', c.text);
text(ax2, 2, 12.5, sprintf('10 dB above the mean: %.2f%% of symbols, at most %d in a row', ...
    100 * R.share_symbols_10dB_above_mean(1), R.longest_hit_run_symbols(1)), 'FontName', c.font, 'FontSize', 8.5, 'Color', c.text);
xlim(ax2, [0 max(E.t_us)]); ylim(ax2, [-30 20]);
xlabel(ax2, 'Time in the packet (\mus)'); ylabel(ax2, 'Power above the mean (dB)');
title(ax2, sprintf('(b) One %.0f \\mus ranging packet in a 30 MHz fixed-link receiver', R.packet_us(1)), 'FontWeight', 'normal', 'FontSize', 10);
text(ax2, 5, -26, 'Preamble', 'FontName', c.font, 'FontSize', 8.5, 'Color', c.text);
text(ax2, 70, -26, 'Timestamp sequence', 'FontName', c.font, 'FontSize', 8.5, 'Color', c.text);
text(ax2, 124, -26, 'Header and payload', 'FontName', c.font, 'FontSize', 8.5, 'Color', c.text);
set(ax2, 'FontName', c.font, 'FontSize', 9, 'XColor', c.text, 'YColor', c.text); box(ax2, 'off');
% (c) Sanders recreation
ax3 = axes(fig, 'Position', [0.07 0.10 0.38 0.24]); hold(ax3, 'on');
semilogx(ax3, C.pri_symbols, C.published_threshold_dB, 's', 'MarkerSize', 9, 'MarkerFaceColor', c.context, 'MarkerEdgeColor', c.context);
semilogx(ax3, C.pri_symbols, C.threshold_peak_IC_dB, 'o-', 'MarkerSize', 7, 'Color', c.accent, 'MarkerFaceColor', c.accent, 'LineWidth', 1.5);
none = isnan(C.threshold_peak_IC_dB);
plot(ax3, C.pri_symbols(none), 80 * ones(nnz(none), 1), '^', 'MarkerSize', 8, 'Color', c.accent, 'MarkerFaceColor', c.accent);
if any(none)
    text(ax3, C.pri_symbols(find(none, 1)) * 0.55, 87, 'No errors up to +80 dB', 'FontName', c.font, 'FontSize', 8.5, ...
        'Color', c.accent, 'FontWeight', 'bold', 'HorizontalAlignment', 'right');
end
set(ax3, 'XScale', 'log'); xlim(ax3, [5 2000]); ylim(ax3, [-10 95]);
text(ax3, 12, 75, 'Gray: measured, NTIA TR-02-393', 'FontName', c.font, 'FontSize', 8.5, 'Color', c.context, 'FontWeight', 'bold');
text(ax3, 12, 64, 'Blue: recreated, DVB-S FEC chain', 'FontName', c.font, 'FontSize', 8.5, 'Color', c.accent, 'FontWeight', 'bold');
xlabel(ax3, 'One-symbol pulse every N symbols'); ylabel(ax3, 'Peak I/C at first error (dB)');
title(ax3, '(c) FEC tolerates rare pulses far above the carrier', 'FontWeight', 'normal', 'FontSize', 10);
set(ax3, 'FontName', c.font, 'FontSize', 9, 'XColor', c.text, 'YColor', c.text); box(ax3, 'off');
% (d) post-FEC with HRP against Gaussian
ax4 = axes(fig, 'Position', [0.56 0.10 0.40 0.24]); hold(ax4, 'on');
floor_ber = 1e-7;
semilogy(ax4, D.in_dB, max(D.ber_post_gauss, floor_ber), '-', 'Color', c.context, 'LineWidth', 3);
semilogy(ax4, D.in_dB, max(D.ber_post_hrp, floor_ber), '-', 'Color', c.accent, 'LineWidth', 1.8);
set(ax4, 'YScale', 'log'); ylim(ax4, [floor_ber 1]);
text(ax4, D.in_dB(1) + 0.3, 3e-7, 'Error-free in the run (plotted at 10^{-7})', 'FontName', c.font, 'FontSize', 8.5, 'Color', c.text);
xlabel(ax4, 'I/N (dB), QPSK at C/N = 6 dB'); ylabel(ax4, 'Post-FEC bit error rate');
title(ax4, '(d) HRP against Gaussian interference after FEC (FSS receiver)', 'FontWeight', 'normal', 'FontSize', 10);
set(ax4, 'FontName', c.font, 'FontSize', 9, 'XColor', c.text, 'YColor', c.text); box(ax4, 'off');

i2048 = Q.mode == "2048 QAM" & Q.in_dB == -6;
viz_page_rev1(fig, ...
    sprintf("Inside a 30 MHz receiver an HRP packet is spikier than noise (%.0f dB vs %.0f dB peak-to-average), but the hits are short and FEC absorbs them", ...
        R.papr_9999_dB(1), R.papr_gauss_9999_dB(1)), ...
    sprintf("One IEEE 802.15.4z HRP ranging packet (BPRF, 20-byte payload, STS) generated with lrwpanWaveformGenerator, shifted to the victim channel and passed through a 0.25 roll-off receive filter. Uncoded 2048 QAM at I/N = -6 dB: %.2f dB worse than Gaussian noise of equal power.", ...
        Q.penalty_dB(i2048)), ...
    "Source: nicklasorte/7GHz_UWB_NRPM, matlab/example_pulsed_uwb_rev1.m and matlab/viz/viz14_pulsed_fec_rev1.m; NTIA TR-02-393 (Sanders, 2002) for the measured thresholds.", ...
    "Four panels. The amplitude distribution of an HRP packet in the fixed-link and FSS receivers has a heavier tail than Gaussian noise. The power envelope shows short spikes. A recreation of NTIA TR-02-393 shows an FEC chain tolerating rare pulses far above the carrier. After FEC, HRP and Gaussian interference of equal power give similar error rates.", ...
    "viz14_pulsed_fec", out_dir);
close(fig);
