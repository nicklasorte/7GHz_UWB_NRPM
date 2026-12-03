%EXAMPLE_PULSED_UWB_REV1 Is a pulsed HRP UWB signal noise-like in a fixed-link or FSS receiver, and does FEC help?
%   Four parts, written to docs/dow_results/pulsed/:
%   A. HRP packet through the fixed-link (7400 MHz, 30 MHz) and FSS
%      (7575 MHz, 25 MHz) receive filters: APD, peak-to-average ratio,
%      share of symbols hit, hit run lengths (hrp_in_receivers.csv,
%      hrp_apd.csv).
%   B. Uncoded QAM symbol error rate with the HRP waveform against Gaussian
%      interference of equal mean power: the noise-equivalent I/N and the
%      penalty (qam_penalty.csv).
%   C. Recreation of NTIA TR-02-393 (Sanders, 2002): post-FEC threshold of a
%      DVB-S-style QPSK chain for one-symbol pulses every 10, 100, and 1000
%      symbols, as peak I/C (sanders_recreation.csv).
%   D. The same FEC chain with the HRP waveform against Gaussian
%      interference at equal I/N (fec_hrp_vs_gauss.csv).
%   Run: matlab -batch "run('matlab/example_pulsed_uwb_rev1.m')"  (about 10 minutes; 2048 QAM uses 1e5 symbols)

here = fileparts(mfilename('fullpath'));
addpath(here);
out_dir = fullfile(here, '..', 'docs', 'dow_results', 'pulsed');
if ~isfolder(out_dir), mkdir(out_dir); end
log_file = fullfile(out_dir, 'run_log_pulsed_rev1.txt');
if isfile(log_file), delete(log_file); end
diary(log_file);
fprintf('Pulsed UWB run %s\n\n', string(datetime('now', 'TimeZone', 'UTC'), 'yyyy-MM-dd HH:mm:ss ''UTC'''));
p = uwb_fs_fss_params_rev1();

%% A. HRP packet in the two receivers
rx = struct('name', ["Fixed link, 7400 MHz, 30 MHz"; "FSS earth station, 7575 MHz, 25 MHz"], ...
    'f', [7400; 7575], 'bw', [30; 25]);
A = cell(2, 1); hrp = cell(2, 1);
for k = 1:2
    hrp{k} = uwb_hrp_fs_rx_rev1(f_rx_MHz = rx.f(k), rx_bw_MHz = rx.bw(k));
    A{k} = table(rx.name(k), hrp{k}.offset_MHz, hrp{k}.symbol_rate_MHz, hrp{k}.packet_us, ...
        hrp{k}.papr_9999_dB, hrp{k}.papr_gauss_9999_dB, hrp{k}.share_hit, hrp{k}.share_hit_gauss, ...
        hrp{k}.run_len_max, hrp{k}.run_len_mean, 'VariableNames', {'receiver', 'offset_from_uwb_centre_MHz', ...
        'symbol_rate_Msps', 'packet_us', 'papr_9999_dB', 'papr_gauss_9999_dB', 'share_symbols_10dB_above_mean', ...
        'share_gauss', 'longest_hit_run_symbols', 'mean_hit_run_symbols'});
end
TA = vertcat(A{:}); disp(TA);
writetable(TA, fullfile(out_dir, 'hrp_in_receivers.csv'));
writetable(table(hrp{1}.lev_dB', hrp{1}.apd', hrp{2}.apd', hrp{1}.apd_gauss', 'VariableNames', ...
    {'level_dB_re_mean', 'apd_fixed_link', 'apd_fss', 'apd_gaussian'}), fullfile(out_dir, 'hrp_apd.csv'));
writetable(table(hrp{1}.envelope_t_us, hrp{1}.envelope_dB, 'VariableNames', {'t_us', 'power_dB_re_mean'}), ...
    fullfile(out_dir, 'hrp_envelope_fixed_link.csv'));

%% B. Uncoded QAM: HRP against Gaussian at equal power (fixed link)
modes = ["256 QAM", "1024 QAM light FEC", "2048 QAM"]; Ms = [256 1024 2048];
n_rx = p.fs.n_dBm_MHz + 10 * log10(p.fs.radio.bw_MHz);
B = cell(numel(Ms), 1);
for k = 1:numel(Ms)
    cn = p.fs.radio.threshold_dBm(p.fs.radio.mode == modes(k)) - n_rx + 3;   % 3 dB above the mode's threshold C/N
    if Ms(k) == 2048
        n_k = 1e5; step_k = 1;                                    % 2048 QAM (cross) demodulates exhaustively: 2 s per 1e5 symbols in R2025b
    else
        n_k = 1e6; step_k = 0.25;
    end
    t = pulsed_vs_gaussian_ser_rev1(hrp{1}.symbols_norm(hrp{1}.symbols_on), Ms(k), cn, [-20 -10 -6 0], ...
        n_sym = n_k, grid_step_dB = step_k);
    t.mode = repmat(modes(k), height(t), 1); t.cn_dB = repmat(cn, height(t), 1);
    B{k} = t;
end
TB = vertcat(B{:}); disp(TB);
writetable(TB, fullfile(out_dir, 'qam_penalty.csv'));

%% C. Recreation of NTIA TR-02-393: one-symbol pulses, post-FEC threshold
cn_c = 6;                                                     % TODO: TR-02-393 doesn't give C/N; 6 dB is an assumed operating point
lev = -10:2.5:80; pri = [10 100 1000];
C = cell(numel(pri), 1);
for k = 1:numel(pri)
    r = fec_pulsed_dvbs_rev1(struct('type', "pulse", 'width_sym', 1, 'pri_sym', pri(k)), cn_c, lev, n_rs = 200);
    first = find(r.ber_post > 0, 1);
    thr = NaN; if ~isempty(first), thr = lev(first); end
    C{k} = table(pri(k), 100 / pri(k), thr, 'VariableNames', {'pri_symbols', 'share_symbols_hit_pct', 'threshold_peak_IC_dB'});
    fprintf('PRI %d symbols: first post-FEC error at peak I/C = %g dB\n', pri(k), thr);
end
TC = vertcat(C{:});
TC.published_threshold_dB = [0; 20; 70];                       % NTIA TR-02-393 sec. 3-4: about equal, about +20 dB, about +70 dB (overload-limited)
disp(TC);
writetable(TC, fullfile(out_dir, 'sanders_recreation.csv'));

%% D. FEC chain: HRP waveform (FSS receiver) against Gaussian at equal I/N
in_lev = -10:1:6;
rh = fec_pulsed_dvbs_rev1(struct('type', "wave", 'seq', hrp{2}.symbols_norm(hrp{2}.symbols_on)), cn_c, in_lev, n_rs = 200);
rg = fec_pulsed_dvbs_rev1(struct('type', "gauss"), cn_c, in_lev, n_rs = 200);
TD = table(in_lev', rh.ber_pre, rh.ber_post, rg.ber_pre, rg.ber_post, 'VariableNames', ...
    {'in_dB', 'ber_pre_hrp', 'ber_post_hrp', 'ber_pre_gauss', 'ber_post_gauss'});
disp(TD);
writetable(TD, fullfile(out_dir, 'fec_hrp_vs_gauss.csv'));
diary off
