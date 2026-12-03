function out = fec_pulsed_dvbs_rev1(interf, cn_dB, scale_dB, opts)
%FEC_PULSED_DVBS_REV1 Post-FEC bit errors of a DVB-S-style QPSK chain under pulsed or UWB interference.
%   out = FEC_PULSED_DVBS_REV1(interf, cn_dB, scale_dB) returns the bit
%   error rate before and after FEC for a QPSK link with the DVB-S
%   concatenated code: Reed-Solomon RS(204,188) outer code, Forney
%   convolutional interleaver (I = 12, M = 17), and the K = 7 rate-1/2
%   convolutional inner code (171, 133 octal) with soft-decision Viterbi
%   decoding that assumes Gaussian noise. ETSI EN 300 421 (DVB-S) defines
%   this chain; the 4 GHz TVRO in NTIA TR-02-393 used Viterbi, Reed-Solomon,
%   and interleaving.
%
%   interf    struct describing the interference at the symbol instants:
%             .type "pulse"   rectangular pulses, .width_sym symbols wide,
%                             every .pri_sym symbols; scale_dB is the peak
%                             interference-to-carrier ratio (I/C, dB).
%             .type "wave"    a recorded sequence .seq (unit mean power),
%                             read cyclically; scale_dB is I/N (dB).
%             .type "gauss"   Gaussian; scale_dB is I/N (dB).
%   cn_dB     carrier-to-noise ratio per QPSK symbol (dB).
%   scale_dB  vector of levels to run.
%
%   Name-value options: n_rs (RS codewords per level, 400), seed (1).
%   Built-ins: comm.RSEncoder/comm.RSDecoder, comm.ConvolutionalInterleaver
%   and comm.ConvolutionalDeinterleaver, convenc and vitdec (poly2trellis),
%   pskmod/pskdemod not used: QPSK is mapped directly so the soft
%   values are the real and imaginary parts.
arguments
    interf struct
    cn_dB (1,1) double
    scale_dB (1,:) double
    opts.n_rs (1,1) double {mustBeInteger, mustBePositive} = 400
    opts.seed (1,1) double = 1
end
trel = poly2trellis(7, [171 133]);
tb = 96;                                                       % traceback depth, about 5 times the constraint span
rs_n = 204; rs_k = 188;
sig_n = 10^(-cn_dB / 20);
out = table('Size', [numel(scale_dB) 4], 'VariableTypes', repmat("double", 1, 4), ...
    'VariableNames', {'level_dB', 'ber_pre', 'ber_post', 'share_symbols_hit'});
for k = 1:numel(scale_dB)
    rs = RandStream('mrg32k3a', Seed=opts.seed);              % same data and noise at every level
    enc = comm.RSEncoder(255, 239, ShortMessageLength=rs_k, BitInput=false);
    dec = comm.RSDecoder(255, 239, ShortMessageLength=rs_k, BitInput=false);
    il = comm.ConvolutionalInterleaver(NumRegisters=12, RegisterLengthStep=17);
    dl = comm.ConvolutionalDeinterleaver(NumRegisters=12, RegisterLengthStep=17);
    msg = randi(rs, [0 255], rs_k * opts.n_rs, 1);
    cw = enc(msg);
    ci = il(cw);
    bits = reshape(de2bi(ci, 8, 'left-msb').', [], 1);
    cbits = convenc([bits; zeros(6, 1)], trel);                % six tail bits flush the encoder
    sym = ((1 - 2 * cbits(1:2:end)) + 1i * (1 - 2 * cbits(2:2:end))) / sqrt(2);
    ns = numel(sym);
    w = sig_n * (randn(rs, ns, 1) + 1i * randn(rs, ns, 1)) / sqrt(2);
    switch interf.type
        case "pulse"
            on = mod((0:ns - 1)', interf.pri_sym) < interf.width_sym;
            ph = exp(1i * 2 * pi * rand(rs, ns, 1));
            i_t = 10^(scale_dB(k) / 20) * on .* ph;
        case "wave"
            start = randi(rs, numel(interf.seq));
            idx = mod(start - 1 + (0:ns - 1)', numel(interf.seq)) + 1;
            q = interf.seq(:) / sqrt(mean(abs(interf.seq(:)).^2));
            i_t = sig_n * 10^(scale_dB(k) / 20) * q(idx);
            on = abs(i_t).^2 > 10 * mean(abs(i_t).^2);
        case "gauss"
            i_t = sig_n * 10^(scale_dB(k) / 20) * (randn(rs, ns, 1) + 1i * randn(rs, ns, 1)) / sqrt(2);
            on = abs(i_t).^2 > 10 * mean(abs(i_t).^2);
        otherwise
            error('fec_pulsed_dvbs_rev1:type', 'Unknown interference type "%s".', interf.type);
    end
    y = sym + w + i_t;
    llr = zeros(2 * ns, 1);
    llr(1:2:end) = real(y); llr(2:2:end) = imag(y);           % soft values; Viterbi assumes Gaussian noise
    hard_pre = llr < 0;
    dbits = vitdec(llr, trel, tb, 'term', 'unquant');         % 'unquant': +1 is bit 0 (checked in R2025b)
    dbits = dbits(1:numel(bits));
    dby = bi2de(reshape(dbits, 8, []).', 'left-msb');
    dd = dl(dby);
    delay = 12 * 11 * 17;                                      % Forney interleaver end-to-end delay, bytes
    rx_cw = dd(delay + 1:end);
    n_full = floor(numel(rx_cw) / rs_n);
    rx_msg = dec(rx_cw(1:n_full * rs_n));
    ref = msg(1:numel(rx_msg));
    err_post = sum(sum(de2bi(bitxor(rx_msg, ref), 8)));
    out.level_dB(k) = scale_dB(k);
    out.ber_pre(k) = mean(hard_pre ~= cbits);
    out.ber_post(k) = err_post / (8 * numel(ref));
    out.share_symbols_hit(k) = mean(on);
end
end
