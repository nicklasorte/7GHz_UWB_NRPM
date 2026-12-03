%EXAMPLE_GROUND_LINK_REV1 From I/N to link performance for ground UWB devices (paper 2 rungs 2-7, terrestrial case).
%   Writes docs/dow_results/ground_link/:
%   A. acm_ground_cases.csv, acm_ground_sweep.csv: the fixed link's adaptive
%      modulation (Cambium PTP 820C NTIA, as in paper 2) with the ground
%      aggregate's I/N held for the whole fade sweep. The aggregate from
%      many fixed devices is quasi-static, unlike a drone crossing, so the
%      result is the mode change at each fade depth, not a time series.
%   B. fss_fec_margin.csv: the FSS aggregate against the post-FEC failure
%      points paper 2 found with the HRP waveform (DVB-S chain and DVB-S2
%      LDPC at Es/N0 6 dB; docs/dow_results/pulsed and ldpc).
%   C. agg_waveform.csv, agg_ser.csv, agg_ldpc.csv: is the aggregate of
%      many ground devices more noise-like than one device? The 21
%      realizations around the 97.5th percentile of the worst case supply
%      the device power shares (ground_aggregate_rev1 top_p); the aggregate
%      waveform sums independent HRP packets (simultaneously active, ECC
%      Report 327 Table 18) at those shares with random time offsets, plus
%      Gaussian noise for the remainder. Then the paper 2 rung 6 (uncoded
%      SER) and rung 7 (LDPC) runs with that waveform.
%   Run: matlab -batch "run('matlab/example_ground_link_rev1.m')"
here = fileparts(mfilename('fullpath'));
addpath(here);
res = fullfile(here, '..', 'docs', 'dow_results');
out = fullfile(res, 'ground_link');
if ~isfolder(out), mkdir(out); end
p = uwb_fs_fss_params_rev1();
D = readtable(fullfile(res, 'ground_fig', 'tg_draws.csv'), 'TextType', 'string');
E = readtable(fullfile(res, 'ground_ecc327', 'ecc_draws.csv'), 'TextType', 'string');
E = E(E.basis == "ECC 327, U.S. rules", :);
up = @(T, rx, prop, rule) max(groupsummary(T(T.receiver == rx & T.propagation == prop & T.short_path_rule == rule, :), ...
    'population', @(x) prctile(x, 97.5), 'IN_dB').fun1_IN_dB);
lt = "ITM, 20% of time";

%% A. fixed link adaptive modulation (wanted link as in viz13_fs_acm_rev1)
radio = p.fs.radio;
lambda_m = 299.792458 / p.fs.f_MHz;
den = 7.5;                                                % g/m^3, ITU-R P.835 mean annual reference atmosphere
e_hPa = den * (15 + 273.15) / 216.7;                      % ITU-R P.453 eq. 4
L_gas = gaspl(1000 * p.fs.link_km, 1e6 * p.fs.f_MHz, 15, 100 * (1013.25 - e_hPa), den);
path_gain = 2 * p.fs.g_dBi - fspl(1000 * p.fs.link_km, lambda_m) - L_gas - 2 * p.fs.feeder_dB;
st = "ITM, 4.5e-05% of time, in-packet";
cs = struct('name', {"Long-term upper, no clutter < 0.25 km", "Long-term upper, 0.25 km loss held", ...
    "Long-term upper, ECC 327 densities", "Short-term upper (in-packet), no clutter < 0.25 km", "Long-term median, no clutter < 0.25 km"}, ...
    'in_dB', {up(D, "fs", lt, "none"), up(D, "fs", lt, "hold"), up(E, "fs", lt, "none"), up(D, "fs", st, "none"), ...
    max(groupsummary(D(D.receiver == "fs" & D.propagation == lt & D.short_path_rule == "none", :), 'population', 'median', 'IN_dB').median_IN_dB)});
fade = (0:0.05:50)';
b = acm_select_rev1(radio, path_gain, fade, -inf);
sweep = table(fade, b.throughput_Mbps, 'VariableNames', {'fade_dB', 'no_interference_Mbps'});
rows = cell(numel(cs), 1);
for k = 1:numel(cs)
    r = acm_select_rev1(radio, path_gain, fade, cs(k).in_dB);
    sweep.(sprintf('case%d_Mbps', k)) = r.throughput_Mbps;
    drop = r.index < b.index;
    m = @(f) string(radio.mode(max(r.index(abs(fade - f) < 1e-9), 1)));
    m0 = @(f) string(radio.mode(b.index(abs(fade - f) < 1e-9)));
    rows{k} = table(cs(k).name, cs(k).in_dB, r.rise_dB(1), mean(drop(fade <= 40)), max(b.throughput_Mbps - r.throughput_Mbps), ...
        mean(b.throughput_Mbps(fade <= 40) - r.throughput_Mbps(fade <= 40)), m0(0), m(0), m0(20), m(20), m0(30), m(30), ...
        'VariableNames', {'scenario', 'IN_dB', 'threshold_rise_dB', 'share_of_fades_0_40dB_with_a_step_down', 'max_throughput_loss_Mbps', ...
        'mean_throughput_loss_0_40dB_Mbps', 'mode_0dB_without', 'mode_0dB_with', 'mode_20dB_without', 'mode_20dB_with', 'mode_30dB_without', 'mode_30dB_with'});
end
A = vertcat(rows{:}); disp(A);
writetable(A, fullfile(out, 'acm_ground_cases.csv'));
writetable(sweep, fullfile(out, 'acm_ground_sweep.csv'));

%% B. FSS against the post-FEC failure points (Es/N0 6 dB, HRP waveform)
F = readtable(fullfile(res, 'pulsed', 'fec_hrp_vs_gauss.csv'));
jbad = find(F.ber_post_hrp > 0, 1, 'first');
dvbs_ok = F.in_dB(jbad - 1);                              % highest I/N with no post-FEC errors
L = readtable(fullfile(res, 'ldpc', 'ldpc_failure_in.csv'), 'TextType', 'string');
Lh = L(startsWith(L.scenario, "HRP"), :);
l12 = min(Lh.first_failing_IN_dB(Lh.rate == "1/2")); l34 = min(Lh.first_failing_IN_dB(Lh.rate == "3/4"));
fc = struct('name', {"Long-term upper, no clutter < 0.25 km", "Long-term upper, 0.25 km loss held", "Long-term upper, ECC 327 densities", ...
    "Short-term upper (in-packet, 0.03%), no clutter < 0.25 km", "Short-term upper (in-packet, 0.005%), no clutter < 0.25 km"}, ...
    'in_dB', {up(D, "fss", lt, "none"), up(D, "fss", lt, "hold"), up(E, "fss", lt, "none"), ...
    up(D, "fss", "ITM, 0.03% of time, in-packet", "none"), up(D, "fss", "ITM, 0.005% of time, in-packet", "none")});
B = table([fc.name]', [fc.in_dB]', 10 * log10(1 + 10.^([fc.in_dB]' / 10)), dvbs_ok - [fc.in_dB]', l12 - [fc.in_dB]', l34 - [fc.in_dB]', ...
    'VariableNames', {'scenario', 'IN_dB', 'noise_rise_dB', 'margin_to_dvbs_error_free_limit_dB', 'margin_to_ldpc_half_failure_dB', 'margin_to_ldpc_3q_failure_dB'});
B.Properties.Description = sprintf('DVB-S error-free to %+g dB; LDPC 1/2 first fails at %+g dB, 3/4 at %+g dB (HRP, Es/N0 6 dB)', dvbs_ok, l12, l34);
disp(B); writetable(B, fullfile(out, 'fss_fec_margin.csv'));

%% C. aggregate waveform: how noise-like is the sum of many ground devices?
rxs = struct('rx', {"fs", "fss"}, 'f', {p.fs.f_MHz, p.fss.f_MHz}, 'bw', {30, 25});
popw = struct('name', "indoor_trad", 'density_per_km2', 500, 'building', "traditional");   % the worst population in both receivers
n_pk = 20;
rs = RandStream('mrg32k3a', Seed = 7);
wrows = {}; agg_seq = cell(2, 1); single_seq = cell(2, 1);
for q = 1:2
    o = ground_aggregate_rev1(rxs(q).rx, popw, n_iter = 1000, seed = 1);    % same draws as tg_draws
    rk = tiedrank(o.in_dB);
    near = find(abs(rk - 975) <= 10);                        % 21 realizations around the 97.5th percentile
    pk = cell(n_pk, 1);
    for s = 1:n_pk
        h = uwb_hrp_fs_rx_rev1(f_rx_MHz = rxs(q).f, rx_bw_MHz = rxs(q).bw, seed = s);
        pk{s} = h.symbols_norm(h.symbols_on);
    end
    n = min(cellfun(@numel, pk));
    pk = cellfun(@(x) x(1:n), pk, 'UniformOutput', false);
    single_seq{q} = pk{1};
    stats = @(x) [10 * log10(prctile(abs(x).^2, 99.99) / mean(abs(x).^2)), mean(abs(x).^2 > 10 * mean(abs(x).^2))];
    s1 = stats(pk{1});
    wrows{end + 1, 1} = table(rxs(q).rx, "One device", 1, s1(1), s1(2), 'VariableNames', {'receiver', 'scenario', 'top_share', 'papr_9999_dB', 'share_symbols_10dB_above_mean'}); %#ok<SAGROW>
    for K = [2 5 20]
        x = zeros(n, 1);
        for s = 1:K, x = x + circshift(pk{s}, randi(rs, n)) / sqrt(K); end
        sk = stats(x);
        wrows{end + 1, 1} = table(rxs(q).rx, sprintf("%d equal devices", K), 1 / K, sk(1), sk(2), 'VariableNames', {'receiver', 'scenario', 'top_share', 'papr_9999_dB', 'share_symbols_10dB_above_mean'}); %#ok<SAGROW>
    end
    best = 0;
    for j = near'
        w = o.top_p(j, :);
        x = sqrt(o.rest_share(j)) * (randn(rs, n, 1) + 1i * randn(rs, n, 1)) / sqrt(2);
        for s = 1:n_pk, x = x + sqrt(w(s)) * circshift(pk{s}, randi(rs, n)); end
        sj = stats(x);
        wrows{end + 1, 1} = table(rxs(q).rx, "97.5th-percentile realization", w(1), sj(1), sj(2), 'VariableNames', {'receiver', 'scenario', 'top_share', 'papr_9999_dB', 'share_symbols_10dB_above_mean'}); %#ok<SAGROW>
        if w(1) > best, best = w(1); agg_seq{q} = x / sqrt(mean(abs(x).^2)); end   % keep the least noise-like (largest top share)
    end
end
W = vertcat(wrows{:}); disp(W);
writetable(W, fullfile(out, 'agg_waveform.csv'));

%% C2. rung 6 with the aggregate waveform (fixed link, 1024 QAM light FEC, 3 dB above threshold)
n_rx = p.fs.n_dBm_MHz + 10 * log10(radio.bw_MHz);
cn = radio.threshold_dBm(radio.mode == "1024 QAM light FEC") - n_rx + 3;
s6 = pulsed_vs_gaussian_ser_rev1(agg_seq{1}, 1024, cn, [-10 -6], n_sym = 1e6);
s6.waveform = repmat("Aggregate, least noise-like 97.5th-percentile realization", height(s6), 1);
s6b = pulsed_vs_gaussian_ser_rev1(single_seq{1}, 1024, cn, [-10 -6], n_sym = 1e6);
s6b.waveform = repmat("One device (same seed set)", height(s6b), 1);
S6 = [s6; s6b]; disp(S6);
writetable(S6, fullfile(out, 'agg_ser.csv'));

%% C3. rung 7 with the aggregate waveform (FSS, DVB-S2 LDPC, Es/N0 6 dB, floor-tracking receiver)
lv = {2:0.5:5, -3.5:0.5:-0.5}; rates = ["1/2", "3/4"];
lrows = {};
for k = 1:2
    for wv = 1:2
        if wv == 1, seq = agg_seq{2}; lab = "Aggregate"; else, seq = single_seq{2}; lab = "One device"; end
        r = ldpc_pulsed_dvbs2_rev1(struct('type', "wave", 'seq', seq), 6, lv{k}, rate = rates(k), n_frames = 20, noise_est = "thermal");
        r.rate = repmat(rates(k), height(r), 1); r.waveform = repmat(lab, height(r), 1);
        lrows{end + 1, 1} = r; %#ok<SAGROW>
        jf = find(r.fer > 0, 1); f_in = NaN; if ~isempty(jf), f_in = r.level_dB(jf); end
        fprintf('LDPC %s, %s: first failing I/N %+.1f dB\n', rates(k), lab, f_in);
    end
end
writetable(vertcat(lrows{:}), fullfile(out, 'agg_ldpc.csv'));
disp('DONE');
