function out = ldpc_pulsed_dvbs2_rev1(interf, esn0_dB, scale_dB, opts)
%LDPC_PULSED_DVBS2_REV1 Post-FEC errors of a DVB-S2 LDPC QPSK link under pulsed, UWB, or Gaussian interference.
%   out = LDPC_PULSED_DVBS2_REV1(interf, esn0_dB, scale_dB) returns bit and
%   frame error rates before and after LDPC decoding for QPSK with the
%   DVB-S2 LDPC code (ETSI EN 302 307-1), optionally with blanking: symbols
%   received far above the mean power are erased (LLR = 0) before decoding.
%
%   interf    struct, same convention as fec_pulsed_dvbs_rev1:
%             .type "pulse"  rectangular pulses .width_sym wide every
%                            .pri_sym symbols; scale_dB is peak I/C (dB).
%             .type "wave"   recorded sequence .seq read cyclically;
%                            scale_dB is I/N (dB, mean power).
%             .type "gauss"  Gaussian; scale_dB is I/N (dB).
%   esn0_dB   Es/N0 per QPSK symbol, thermal noise only (dB).
%   scale_dB  vector of interference levels; -Inf for none.
%
%   Name-value options:
%     rate ("1/2"), frame ("normal", 64800 bits), n_frames (20),
%     max_iter (50), blank_dB (Inf: off; otherwise erase symbols whose
%     received power exceeds the frame's mean received power by this many
%     dB), seed (1).
%
%     noise_est ("total": the LLRs use thermal noise plus the mean
%     interference power over the symbols that are decoded, as a receiver
%     that estimates its noise from the signal would; "thermal": the LLRs
%     use thermal noise only, as a receiver that tracks the noise floor
%     between pulses would). Sparse strong pulses inflate a "total"
%     estimate and shrink every LLR; a "thermal" estimate leaves the hit
%     symbols with large, wrong LLRs. The two bracket real estimators.
%
%   The DVB-S2 BCH outer code is not modeled: it
%   corrects up to 8-12 bit errors per frame and removes the LDPC error
%   floor, so post-LDPC BER here is before BCH and FER is conservative.
%   QPSK has no DVB-S2 bit interleaver. Reference: EN 302 307-1 Table 13,
%   QEF Es/N0 for normal frames, QPSK 1/2 = 1.00 dB, 3/4 = 4.03 dB.
%   Built-ins: dvbsLDPCPCM (Satellite Communications Toolbox; replaces the
%   deprecated dvbs2ldpc), ldpcEncoderConfig/ldpcEncode, ldpcDecoderConfig/
%   ldpcDecode (layered belief propagation). QPSK is mapped directly, so
%   the LLRs are scaled real and imaginary parts (pskdemod not needed).
arguments
    interf struct
    esn0_dB (1,1) double
    scale_dB (1,:) double
    opts.rate (1,1) string = "1/2"
    opts.frame (1,1) string {mustBeMember(opts.frame, ["normal", "medium", "short"])} = "normal"
    opts.n_frames (1,1) double {mustBeInteger, mustBePositive} = 20
    opts.max_iter (1,1) double {mustBeInteger, mustBePositive} = 50
    opts.blank_dB (1,1) double = Inf
    opts.noise_est (1,1) string {mustBeMember(opts.noise_est, ["total", "thermal"])} = "total"
    opts.seed (1,1) double = 1
end
if ~ismember(interf.type, ["pulse", "wave", "gauss"])
    error('ldpc_pulsed_dvbs2_rev1:type', 'Unknown interference type "%s".', interf.type);
end
H = dvbsLDPCPCM(opts.rate, opts.frame);
enc = ldpcEncoderConfig(H);
dec = ldpcDecoderConfig(H, 'layered-bp');
K = enc.NumInformationBits;
N = enc.BlockLength;
n0 = 10^(-esn0_dB / 10);                                       % thermal noise power per symbol (Es = 1)
vn = {'level_dB', 'ber_pre', 'ber_post', 'fer', 'share_blanked', 'share_symbols_hit', 'mean_iter'};
out = table('Size', [numel(scale_dB) numel(vn)], 'VariableTypes', repmat("double", 1, numel(vn)), 'VariableNames', vn);
for k = 1:numel(scale_dB)
    rs = RandStream('mrg32k3a', Seed=opts.seed);              % same data and noise at every level
    msg = randi(rs, [0 1], K, opts.n_frames) > 0;
    cw = ldpcEncode(msg, enc);
    b = double(cw(:));
    sym = ((1 - 2 * b(1:2:end)) + 1i * (1 - 2 * b(2:2:end))) / sqrt(2);
    ns = numel(sym);
    w = sqrt(n0 / 2) * (randn(rs, ns, 1) + 1i * randn(rs, ns, 1));
    switch interf.type
        case "pulse"
            on = mod((0:ns - 1)', interf.pri_sym) < interf.width_sym;
            i_t = 10^(scale_dB(k) / 20) * on .* exp(1i * 2 * pi * rand(rs, ns, 1));
        case "wave"
            q = interf.seq(:) / sqrt(mean(abs(interf.seq(:)).^2));
            start = randi(rs, numel(q));
            i_t = sqrt(n0) * 10^(scale_dB(k) / 20) * q(mod(start - 1 + (0:ns - 1)', numel(q)) + 1);
            on = abs(i_t).^2 > 10 * mean(abs(i_t).^2);
        case "gauss"
            i_t = sqrt(n0 / 2) * 10^(scale_dB(k) / 20) * (randn(rs, ns, 1) + 1i * randn(rs, ns, 1));
            on = abs(i_t).^2 > 10 * mean(abs(i_t).^2);
    end
    y = sym + w + i_t;
    blanked = false(ns, 1);
    if isfinite(opts.blank_dB)
        p_y = abs(reshape(y, [], opts.n_frames)).^2;
        blanked = reshape(p_y > 10^(opts.blank_dB / 10) * mean(p_y, 1), [], 1);
    end
    switch opts.noise_est
        case "total"
            n_est = n0 + mean(abs(i_t(~blanked)).^2);        % thermal plus interference on the symbols decoded
        case "thermal"
            n_est = n0;                                       % receiver tracks the noise floor between pulses
    end
    llr = zeros(2 * ns, 1);
    llr(1:2:end) = 2 * sqrt(2) * real(y) / n_est;             % log(P(0)/P(1)), Gaussian noise assumed
    llr(2:2:end) = 2 * sqrt(2) * imag(y) / n_est;
    hard_pre = llr < 0;
    llr(2 * find(blanked) - 1) = 0;                           % erase both bits of a blanked symbol
    llr(2 * find(blanked)) = 0;
    [dbits, n_it] = ldpcDecode(reshape(llr, N, opts.n_frames), dec, opts.max_iter);
    err = dbits ~= msg;
    out.level_dB(k) = scale_dB(k);
    out.ber_pre(k) = mean(hard_pre ~= b);
    out.ber_post(k) = mean(err(:));
    out.fer(k) = mean(any(err, 1));
    out.share_blanked(k) = mean(blanked);
    out.share_symbols_hit(k) = mean(on);
    out.mean_iter(k) = mean(n_it);
end
end
