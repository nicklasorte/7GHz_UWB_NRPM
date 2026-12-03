%VIZ16_LDPC_REV1 Figure: the DVB-S2 LDPC code against the real HRP UWB waveform in the FSS receiver.
%   Reads docs/dow_results/ldpc/*.csv written by example_ldpc_uwb_rev1.m.
%   (a), (b) frame error rate against I/N at Es/N0 = 6 dB for QPSK 1/2 and
%   3/4: Gaussian interference, HRP with each noise estimator, and HRP with
%   blanking. (c) First failing peak level for one-symbol pulses on 10%,
%   1%, and 0.1% of symbols: LDPC variants, the DVB-S chain, and the
%   NTIA TR-02-393 measurement.
%   Writes docs/figures/viz/viz16_ldpc.{png,pdf,alt.txt}.

here = fileparts(mfilename('fullpath'));
addpath(fullfile(here, '..'));
out_dir = string(fullfile(here, '..', '..', 'docs', 'figures', 'viz'));
res = fullfile(here, '..', '..', 'docs', 'dow_results', 'ldpc');
c = viz_colors_rev1();
B = readtable(fullfile(res, 'ldpc_hrp_vs_gauss.csv'), 'TextType', 'string');
F = readtable(fullfile(res, 'ldpc_failure_in.csv'), 'TextType', 'string');
C = readtable(fullfile(res, 'ldpc_pulse_duty.csv'), 'TextType', 'string');
dv = readtable(fullfile(here, '..', '..', 'docs', 'dow_results', 'pulsed', 'sanders_recreation.csv'));
cases = ["Gaussian", "HRP, total-noise LLR", "HRP, thermal-noise LLR", "HRP, blanking 6 dB"];
lab = ["Gaussian noise", "HRP", "HRP, floor-tracking receiver", "HRP, blanked"];
cols = [c.context; c.accent; c.alert; c.text];
sty = ["-", "-", "--", ":"];
rates = ["1/2", "3/4"];

fig = figure('Visible', 'off', 'Units', 'inches', 'Position', [0 0 11 8.5], 'Color', 'w');
pos = [0.07 0.15 0.25 0.55; 0.39 0.15 0.25 0.55];
for q = 1:2
    ax = axes(fig, 'Position', pos(q, :)); hold(ax, 'on');
    for k = 1:numel(cases)
        s = B(B.rate == rates(q) & B.scenario == cases(k), :);
        plot(ax, s.level_dB, s.fer, sty(k), 'Color', cols(k, :), 'LineWidth', 1.8 + 0.8 * (k == 1));
    end
    g = F.gaussian_prediction_IN_dB(F.rate == rates(q) & F.scenario == cases(1));
    xline(ax, g, ':', 'Color', c.text);
    text(ax, g - 0.2, 0.55, sprintf('Gaussian\nprediction\n%+.1f dB', g), 'FontName', c.font, 'FontSize', 8, ...
        'Color', c.text, 'HorizontalAlignment', 'right');
    xlim(ax, round(g) + [-3 3]); ylim(ax, [0 1.05]);           % zoom on the cliff around the Gaussian prediction
    xlabel(ax, 'I/N (dB)'); ylabel(ax, 'Frame error rate after LDPC');
    title(ax, sprintf('(%c) QPSK %s, Es/N0 = 6 dB', 'a' + q - 1, rates(q)), 'FontWeight', 'normal', 'FontSize', 10);
    set(ax, 'FontName', c.font, 'FontSize', 9, 'XColor', c.text, 'YColor', c.text); box(ax, 'off');
    if q == 1
        for k = 1:numel(cases)
            text(ax, round(g) - 2.9, 0.97 - 0.07 * (k - 1), lab(k), 'FontName', c.font, 'FontSize', 8.5, ...
                'Color', cols(k, :), 'FontWeight', 'bold');
        end
    end
end
% (c) pulse duty
ax3 = axes(fig, 'Position', [0.72 0.15 0.25 0.55]); hold(ax3, 'on');
pri = [10 100 1000];
pc = ["LDPC, total-noise LLR", "LDPC, thermal-noise LLR", "LDPC, blanking 6 dB"];
mk = ["o", "s", "d", "^", "v"];
series = zeros(numel(pri), 5);
for k = 1:numel(pri)
    for m = 1:3
        series(k, m) = C.first_failing_peak_IC_dB(C.pri_symbols == pri(k) & C.scenario == pc(m));
    end
    series(k, 4) = dv.threshold_peak_IC_dB(dv.pri_symbols == pri(k));
    series(k, 5) = dv.published_threshold_dB(dv.pri_symbols == pri(k));
end
same = isequaln(series(:, 1), series(:, 2));              % the two noise estimators gave identical thresholds
assert(same, 'viz16:estimators', 'Noise estimators differ in the pulse test; panel (c) shows them as one line.');
show = [1 3 4 5];
ccol = [c.accent; c.alert; c.text; c.context; c.context];
lsty = ["-", "-", "-", "--", ":"];
slab = ["LDPC", "", "LDPC, blanked", "DVB-S chain (model)", "Measured (TR-02-393)"];
top = 85;                                                  % plotted at the top: no failure up to +80 dB
for m = show
    v = series(:, m); v(isnan(v)) = top;
    face = ccol(m, :); if m == 5, face = 'w'; end
    plot(ax3, 100 ./ pri, v, [char(lsty(m)) char(mk(m))], 'Color', ccol(m, :), 'MarkerFaceColor', face, ...
        'LineWidth', 1.6, 'MarkerSize', 7);
end
yline(ax3, 80, ':', 'No failure up to +80 dB above this line', 'Color', c.text, 'FontName', c.font, 'FontSize', 8, ...
    'LabelVerticalAlignment', 'bottom', 'LabelHorizontalAlignment', 'left');
set(ax3, 'XScale', 'log', 'XDir', 'reverse'); xlim(ax3, [0.05 14]); ylim(ax3, [-5 92]);
set(ax3, 'XTick', [0.1 1 10], 'XTickLabel', {'0.1%', '1%', '10%'});
xlabel(ax3, 'Share of symbols hit by a pulse'); ylabel(ax3, 'First failing peak I/C (dB)');
title(ax3, '(c) Pulses on a share of symbols', 'FontWeight', 'normal', 'FontSize', 10);
slab(4) = "DVB-S chain, model (dashed)"; slab(5) = "Measured, TR-02-393 (dotted)";
for q = 1:numel(show)                                      % stacked key in the empty upper left of the panel
    m = show(q);
    text(ax3, 13, 74 - 6 * (q - 1), slab(m), 'FontName', c.font, 'FontSize', 8, 'Color', ccol(m, :), ...
        'FontWeight', 'bold', 'HorizontalAlignment', 'left');
end
set(ax3, 'FontName', c.font, 'FontSize', 9, 'XColor', c.text, 'YColor', c.text); box(ax3, 'off');

f12 = F(F.rate == "1/2", :);
pick = @(cs) f12.first_failing_IN_dB(f12.scenario == cs);
viz_page_rev1(fig, ...
    sprintf("DVB-S2 LDPC fails at the same I/N for the HRP packet as for Gaussian noise (%+.0f dB at QPSK 1/2); rare strong pulses break it from %+.0f dB unless the receiver blanks them", ...
        pick(cases(2)), series(3, 1)), ...
    "DVB-S2 LDPC, normal 64800-bit frames, layered belief propagation, 50 iterations, no BCH outer code. FSS receiver 7575 MHz, 25 MHz, roll-off 0.25 (assumed). Es/N0 = 6 dB (assumed operating point). 20 frames per level.", ...
    "Source: nicklasorte/7GHz_UWB_NRPM, matlab/ldpc_pulsed_dvbs2_rev1.m, example_ldpc_uwb_rev1.m, viz/viz16_ldpc_rev1.m; code from ETSI EN 302 307-1 via MATLAB dvbsLDPCPCM; measurement from NTIA TR-02-393.", ...
    sprintf("Three panels. (a) and (b): frame error rate after LDPC decoding against I/N for Gaussian interference and the real HRP UWB waveform, with a noise-estimating receiver, a floor-tracking receiver, and blanking. At QPSK 1/2 the link fails at I/N %+.1f dB with Gaussian noise and %+.1f dB with HRP. (c): the first failing peak level for one-symbol pulses on 10, 1, and 0.1 percent of symbols, for the LDPC variants, the DVB-S chain model, and the NTIA measurement.", ...
        pick(cases(1)), pick(cases(2))), ...
    "viz16_ldpc", out_dir);
close(fig);
