function out = pulsed_vs_gaussian_ser_rev1(i_sym, M, cn_dB, in_dB, opts)
%PULSED_VS_GAUSSIAN_SER_REV1 Uncoded QAM symbol error rate with a real interference waveform against Gaussian interference of equal power.
%   out = PULSED_VS_GAUSSIAN_SER_REV1(i_sym, M, cn_dB, in_dB) runs M-QAM
%   (unit mean power, Gray coded) at carrier-to-noise ratio cn_dB with an
%   interference sequence i_sym (complex, unit mean power, at the symbol
%   instants) scaled to in_dB relative to the noise. It repeats the run
%   with Gaussian interference of the same mean power, and finds the
%   Gaussian I/N that gives the same SER as the real waveform (the
%   noise-equivalent I/N). in_dB may be a vector.
%
%   Name-value options: n_sym (2e6 symbols per point), grid_step_dB (0.25,
%   spacing of the Gaussian reference grid), seed (1).
%   The interference is read cyclically from a random start, so its
%   time structure (bursts, run lengths) is kept.
%   Built-ins: qammod, qamdemod, RandStream, fzero (noise-equivalent I/N
%   from the analytic-free Monte Carlo curve via interp1 on a dense grid).
arguments
    i_sym (:,1) double
    M (1,1) double {mustBeInteger, mustBePositive}
    cn_dB (1,1) double
    in_dB (1,:) double
    opts.n_sym (1,1) double {mustBeInteger, mustBePositive} = 2e6
    opts.grid_step_dB (1,1) double {mustBePositive} = 0.25
    opts.seed (1,1) double = 1
end
rs = RandStream('mrg32k3a', Seed=opts.seed);
n = opts.n_sym;
tx = randi(rs, [0 M - 1], n, 1);
s = qammod(tx, M, 'gray', 'UnitAveragePower', true);
sig_n = 10^(-cn_dB / 20);                                    % noise rms relative to the unit-power carrier
w = sig_n * (randn(rs, n, 1) + 1i * randn(rs, n, 1)) / sqrt(2);
start = randi(rs, numel(i_sym));
idx = mod(start - 1 + (0:n - 1)', numel(i_sym)) + 1;
i_real = i_sym(idx) / sqrt(mean(abs(i_sym).^2));
g = (randn(rs, n, 1) + 1i * randn(rs, n, 1)) / sqrt(2);
ser = @(y) mean(qamdemod(y, M, 'gray', 'UnitAveragePower', true) ~= tx);
ser_real = zeros(size(in_dB)); ser_gauss = zeros(size(in_dB));
for k = 1:numel(in_dB)
    a = sig_n * 10^(in_dB(k) / 20);
    ser_real(k) = ser(s + w + a * i_real);
    ser_gauss(k) = ser(s + w + a * g);
end
% Noise-equivalent I/N: Gaussian I/N on a dense grid giving the same SER
grid_dB = -30:opts.grid_step_dB:10;
ser_grid = zeros(size(grid_dB));
for k = 1:numel(grid_dB)
    ser_grid(k) = ser(s + w + sig_n * 10^(grid_dB(k) / 20) * g);
end
[sg, iu] = unique(ser_grid);
eq_dB = NaN(size(in_dB));
ok = ser_real >= sg(1) & ser_real <= sg(end) & numel(sg) > 1;
eq_dB(ok) = interp1(sg, grid_dB(iu), ser_real(ok), 'linear');
out = table(in_dB', ser_real', ser_gauss', eq_dB', eq_dB' - in_dB', ...
    'VariableNames', {'in_dB', 'ser_real', 'ser_gauss', 'noise_equiv_in_dB', 'penalty_dB'});
out.Properties.Description = sprintf('%d-QAM, C/N %.1f dB, %g symbols', M, cn_dB, n);
end
