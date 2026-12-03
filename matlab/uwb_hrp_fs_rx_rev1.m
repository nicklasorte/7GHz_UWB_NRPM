function out = uwb_hrp_fs_rx_rev1(opts)
%UWB_HRP_FS_RX_REV1 What an IEEE 802.15.4z HRP UWB packet looks like inside a narrower victim receiver.
%   out = UWB_HRP_FS_RX_REV1() generates one HRP ranging packet with the
%   Communications Toolbox generator (lrwpanHRPConfig,
%   lrwpanWaveformGenerator), shifts it to the victim channel, passes it
%   through the victim's root-raised-cosine receive filter, and returns the
%   statistics a single-carrier QAM demodulator sees: the amplitude
%   probability distribution (APD) against Gaussian noise of equal mean
%   power, the peak-to-average ratio, the share of victim symbols hit hard,
%   and the run lengths of consecutive hit symbols.
%
%   Name-value options:
%     channel (8), mean_prf_MHz (62.4, BPRF), psdu_bytes (20), ranging (true),
%     sts_config (1), f_rx_MHz (7400), rx_bw_MHz (30), rolloff (0.25),
%     hit_dB (10: a symbol is "hit" when its interference power is this far
%     above the in-packet mean), seed (1).
%
%   The victim symbol rate is rx_bw_MHz/(1 + rolloff). The roll-off isn't
%   in the PTP 820C datasheet; 0.25 is an assumption (TODO: vendor value).
%   The UWB channel centre comes from the generator's channel number.
%   Built-ins: lrwpanHRPConfig and lrwpanWaveformGenerator (waveform),
%   resample (rate change with anti-alias filter), rcosdesign and filter
%   (receive filter), ecdf-free sorting for the APD.
arguments
    opts.channel (1,1) double = 8
    opts.mean_prf_MHz (1,1) double = 62.4
    opts.psdu_bytes (1,1) double {mustBeInteger, mustBePositive} = 20
    opts.ranging (1,1) logical = true
    opts.sts_config (1,1) double = 1
    opts.f_rx_MHz (1,1) double = 7400
    opts.rx_bw_MHz (1,1) double {mustBePositive} = 30
    opts.rolloff (1,1) double {mustBeInRange(opts.rolloff, 0, 1)} = 0.25
    opts.hit_dB (1,1) double = 10
    opts.seed (1,1) double = 1
end
fc_tab = containers.Map({5, 6, 8, 9, 10, 12, 13, 14}, ...
    {6489.6, 6988.8, 7488.0, 7987.2, 8486.4, 7987.2, 8486.4, 8985.6});   % IEEE 802.15.4 HRP channel centres, MHz [CONFIRM: IEEE Std 802.15.4-2020]
if ~isKey(fc_tab, opts.channel)
    error('uwb_hrp_fs_rx_rev1:channel', 'Channel %d not in the table.', opts.channel);
end
f_uwb = fc_tab(opts.channel);
cfg = lrwpanHRPConfig(Mode='BPRF', Channel=opts.channel, MeanPRF=opts.mean_prf_MHz, ...
    PSDULength=opts.psdu_bytes, Ranging=opts.ranging, STSPacketConfiguration=opts.sts_config);
rs = RandStream('mrg32k3a', Seed=opts.seed);
wf = lrwpanWaveformGenerator(randi(rs, [0 1], 8 * opts.psdu_bytes, 1), cfg);
fs = cfg.SampleRate;                                              % 1996.8 MHz with 4 samples per pulse
t = (0:numel(wf) - 1)' / fs;
x = wf .* exp(-1i * 2 * pi * (opts.f_rx_MHz - f_uwb) * 1e6 * t);  % victim channel to 0 Hz
r_sym = opts.rx_bw_MHz / (1 + opts.rolloff);                      % victim symbol rate, MHz
sps = 8;
[p_up, q_dn] = rat(sps * r_sym * 1e6 / fs, 1e-9);
y = resample(x, p_up, q_dn);                                      % to 8 samples per victim symbol
h = rcosdesign(opts.rolloff, 12, sps, 'sqrt');
z = filter(h, 1, y);
z = z(numel(h):end);                                              % drop the filter transient
pw = abs(z).^2;
on = pw > 1e-6 * max(pw);                                         % in-packet samples
m_in = mean(pw(on));
% APD: share of in-packet samples above each level, against Gaussian exp(-x)
lev_dB = -30:0.25:20;
apd = mean(pw(on) ./ m_in > 10.^(lev_dB / 10), 1);
apd_gauss = exp(-10.^(lev_dB / 10));
% Symbol-spaced view: best of the 8 phases is the receiver's sampling instant (phase 1 used)
s_pw = pw(1:sps:end) / m_in;
s_on = on(1:sps:end);
hit = s_pw > 10^(opts.hit_dB / 10) & s_on;
d = diff([0; hit(:); 0]);
run_len = find(d == -1) - find(d == 1);
out.cfg = cfg;
out.f_uwb_MHz = f_uwb;
out.offset_MHz = opts.f_rx_MHz - f_uwb;
out.symbol_rate_MHz = r_sym;
out.packet_us = 1e6 * numel(wf) / fs;
out.lev_dB = lev_dB;
out.apd = apd;
out.apd_gauss = apd_gauss;
out.papr_9999_dB = 10 * log10(prctile(pw(on), 99.99) / m_in);
out.papr_gauss_9999_dB = 10 * log10(-log(1e-4));                  % exp(-x) = 1e-4
out.share_hit = nnz(hit) / nnz(s_on);
out.share_hit_gauss = exp(-10^(opts.hit_dB / 10));
out.run_len_max = max([run_len; 0]);
out.run_len_mean = mean([run_len; 0]);
out.envelope_t_us = (0:numel(pw) - 1)' / (sps * r_sym);
out.envelope_dB = 10 * log10(pw / m_in + eps);
out.symbols_norm = z(1:sps:end) / sqrt(m_in);                     % interference at symbol instants, unit mean power in-packet
out.symbols_on = s_on;
end
