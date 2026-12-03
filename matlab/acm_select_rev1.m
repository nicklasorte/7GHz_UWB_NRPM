function r = acm_select_rev1(radio, path_gain_dB, fade_dB, in_dB)
%ACM_SELECT_REV1 Adaptive coding and modulation (ACM) mode of a fixed link with UWB interference.
%   r = ACM_SELECT_REV1(radio, path_gain_dB, fade_dB, in_dB) returns the
%   highest modulation the link holds and its throughput.
%
%   radio         struct with fields mode (string, ordered from most
%                 robust to highest order), ptx_dBm, threshold_dBm, and
%                 throughput_Mbps (one value per mode).
%   path_gain_dB  Gt + Gr - path loss - feeder losses for the wanted link
%                 (negative), clear sky.
%   fade_dB       fade depth (dB); any size.
%   in_dB         UWB interference-to-noise ratio in the receiver
%                 bandwidth (dB); -Inf for no interference. fade_dB and
%                 in_dB expand implicitly.
%
%   Mode k holds if Ptx(k) + path_gain - fade >= Th(k) + 10 log10(1 + I/N).
%   The datasheet threshold is measured against thermal noise alone, so
%   noise-like interference raises it by 10 log10(1 + I/N). The radio
%   transmits at the datasheet power for each mode (ACM without ATPC).
%   Switching delay and hysteresis aren't modeled (not in the datasheet).
%
%   r fields: mode (string, "outage" if none holds), index (0 for outage),
%   throughput_Mbps, margin_dB (margin of the selected mode; NaN at
%   outage), rise_dB (threshold rise from interference).
%
%   Built-ins considered: discretize and interp1 need monotone edges, but
%   the per-mode transmit power makes the margins non-monotone in mode, so
%   the test is done for every mode and the last passing one kept.
arguments
    radio struct
    path_gain_dB (1,1) double
    fade_dB double
    in_dB double
end
n_mode = numel(radio.mode);
rise = 10 * log10(1 + 10.^(in_dB / 10));
grid = zeros(size(fade_dB)) + zeros(size(in_dB));   % implicit-expansion size of the two inputs
idx = zeros(size(grid));
margin = NaN(size(grid));
for k = 1:n_mode
    m_k = radio.ptx_dBm(k) + path_gain_dB - fade_dB - radio.threshold_dBm(k) - rise + grid;
    ok = m_k >= 0;
    idx(ok) = k;                                 % modes are ordered, so the last passing one is the highest
    margin(ok) = m_k(ok);
end
r.index = idx;
r.rise_dB = rise + grid;
r.margin_dB = margin;
tp = [0; radio.throughput_Mbps(:)];
r.throughput_Mbps = reshape(tp(idx + 1), size(idx));
names = ["outage"; radio.mode(:)];
r.mode = reshape(names(idx + 1), size(idx));
end
