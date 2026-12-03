%EXAMPLE_LDPC_UWB_REV1 Does a modern LDPC code (DVB-S2) ride through pulsed HRP UWB interference in an FSS receiver?
%   Three parts, written to docs/dow_results/ldpc/:
%   A. Validation: AWGN waterfall of the DVB-S2 LDPC code against ETSI
%      EN 302 307-1 Table 13 (QPSK 1/2 and 3/4, normal frames) (ldpc_validation.csv).
%   B. The real HRP waveform in the 25 MHz FSS receiver against Gaussian
%      interference of equal power, with and without blanking, for both
%      noise estimators, at Es/N0 = 6 dB (the C/N used for the DVB-S run)
%      (ldpc_hrp_vs_gauss.csv, ldpc_failure_in.csv).
%   C. One-symbol pulses on 10%, 1%, and 0.1% of symbols (the NTIA
%      TR-02-393 test), LDPC rate 1/2 at Es/N0 = 6 dB, beside the DVB-S
%      chain (ldpc_pulse_duty.csv).
%   Run: matlab -batch "run('matlab/example_ldpc_uwb_rev1.m')"  (about 20 minutes)

here = fileparts(mfilename('fullpath'));
addpath(here);
out_dir = fullfile(here, '..', 'docs', 'dow_results', 'ldpc');
if ~isfolder(out_dir), mkdir(out_dir); end
log_file = fullfile(out_dir, 'run_log_ldpc_rev1.txt');
if isfile(log_file), delete(log_file); end
diary(log_file);
p = uwb_fs_fss_params_rev1();
esn0 = 6;                                     % dB; same C/N as the DVB-S run (TODO: DoW FSS operating point)
n_fr = 20;                                    % 20 frames = 0.65 Mbit (rate 1/2) per level

%% A. Validation against EN 302 307-1 Table 13
ref = table(["1/2"; "3/4"], [1.00; 4.03], 'VariableNames', {'rate', 'table13_esn0_dB'});
grid = -0.6:0.05:0.6;
sim = zeros(height(ref), 1);
for k = 1:height(ref)
    esn = ref.table13_esn0_dB(k) + grid;
    ber = zeros(size(esn));
    for j = 1:numel(esn)
        r = ldpc_pulsed_dvbs2_rev1(struct('type', "gauss"), esn(j), -inf, rate = ref.rate(k), n_frames = n_fr);
        ber(j) = r.ber_post;
    end
    j0 = find(ber > 0, 1, 'last');            % error-free above the last failing level
    sim(k) = esn(min(j0 + 1, numel(esn)));
end
ref.simulated_error_free_from_dB = sim;
ref.difference_dB = sim - ref.table13_esn0_dB;
writetable(ref, fullfile(out_dir, 'ldpc_validation.csv'));
disp(ref);

%% B. HRP in the FSS receiver against Gaussian, with and without blanking
hrp = uwb_hrp_fs_rx_rev1(f_rx_MHz = p.fss.f_MHz, rx_bw_MHz = 25);
seq = hrp.symbols_norm(hrp.symbols_on);
in_lev = -4:0.5:7;
cases = struct('label', {"Gaussian", "HRP, total-noise LLR", "HRP, thermal-noise LLR", "HRP, blanking 6 dB"}, ...
    'interf', {struct('type', "gauss"), struct('type', "wave", 'seq', seq), struct('type', "wave", 'seq', seq), struct('type', "wave", 'seq', seq)}, ...
    'est', {"total", "total", "thermal", "total"}, 'blank', {Inf, Inf, Inf, 6});
rates = ["1/2", "3/4"];
rows = {}; fail = {};
for q = 1:numel(rates)
    for k = 1:numel(cases)
        r = ldpc_pulsed_dvbs2_rev1(cases(k).interf, esn0, in_lev, rate = rates(q), n_frames = n_fr, ...
            noise_est = cases(k).est, blank_dB = cases(k).blank);
        r.rate = repmat(rates(q), height(r), 1);
        r.scenario = repmat(cases(k).label, height(r), 1);
        rows{end + 1, 1} = r; %#ok<SAGROW> eight runs
        jf = find(r.fer > 0, 1, 'first');
        f_in = NaN; if ~isempty(jf), f_in = r.level_dB(jf); end
        fail{end + 1, 1} = table(rates(q), cases(k).label, f_in, 'VariableNames', {'rate', 'scenario', 'first_failing_IN_dB'}); %#ok<SAGROW>
    end
end
TB = vertcat(rows{:});
TB = movevars(TB, {'rate', 'scenario'}, 'Before', 1);
writetable(TB, fullfile(out_dir, 'ldpc_hrp_vs_gauss.csv'));
F = vertcat(fail{:});
% Gaussian prediction: fails where Es/(N+I) falls below the Table 13 threshold
thr = ref.table13_esn0_dB(match_rate(F.rate, ref.rate));
F.gaussian_prediction_IN_dB = 10 * log10(10.^((esn0 - thr) / 10) - 1);
writetable(F, fullfile(out_dir, 'ldpc_failure_in.csv'));
disp(F);

%% C. Pulse duty (TR-02-393 test), rate 1/2
pri = [10 100 1000];
pk = 0:5:80;
pc = struct('label', {"LDPC, total-noise LLR", "LDPC, thermal-noise LLR", "LDPC, blanking 6 dB"}, ...
    'est', {"total", "thermal", "total"}, 'blank', {Inf, Inf, 6});
rows = {};
for k = 1:numel(pri)
    for m = 1:numel(pc)
        r = ldpc_pulsed_dvbs2_rev1(struct('type', "pulse", 'width_sym', 1, 'pri_sym', pri(k)), esn0, pk, ...
            n_frames = 10, noise_est = pc(m).est, blank_dB = pc(m).blank);
        jf = find(r.fer > 0, 1, 'first');
        t1 = NaN; if ~isempty(jf), t1 = r.level_dB(jf); end
        rows{end + 1, 1} = table(pri(k), 100 / pri(k), pc(m).label, t1, any(r.fer(jf:end) == 0), ...
            'VariableNames', {'pri_symbols', 'share_symbols_hit_pct', 'scenario', 'first_failing_peak_IC_dB', 'recovers_at_higher_level'}); %#ok<SAGROW>
    end
end
TC = vertcat(rows{:});
dvbs = readtable(fullfile(here, '..', 'docs', 'dow_results', 'pulsed', 'sanders_recreation.csv'));
TC.dvbs_first_error_peak_IC_dB = dvbs.threshold_peak_IC_dB(match_rate(string(TC.pri_symbols), string(dvbs.pri_symbols)));
writetable(TC, fullfile(out_dir, 'ldpc_pulse_duty.csv'));
disp(TC);
diary off;

function idx = match_rate(a, b)
%MATCH_RATE Index into b of each element of a (exact string match); error if any is missing.
[ok, idx] = ismember(a, b);
if ~all(ok), error('example_ldpc_uwb_rev1:match', 'Unmatched key.'); end
end
