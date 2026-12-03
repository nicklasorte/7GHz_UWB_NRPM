function out = ecc327_studyb_rev1(opts)
%ECC327_STUDYB_REV1 Recreation of ECC Report 327 section 5.2.3 (Study B): indoor and outdoor UWB into a fixed link.
%   out = ECC327_STUDYB_REV1() simulates n_dep spatial deployments of UWB
%   devices in a 15 km x 15 km square around a fixed-link receiver and, for
%   each, n_time time instances in which each device transmits with its
%   activity factor. It returns, per deployment, the share of time instances
%   with aggregate I/N above -20 dB (the long-term criterion) and above
%   +5 dB (the peak criterion).
%
%   Inputs from ECC Report 327 (1 October 2021):
%   - Fixed link (Table 34): 6500 MHz, 30 MHz, feeder 1.3 dB, 38.7 dBi,
%     1.8 m, ITU-R F.1245 (f1245_gain_rev1), 25 m, NF 5 dB, N = -109 dBm/MHz.
%     Pointing isn't stated: horizontal, fixed azimuth [ASSUMPTION].
%   - Devices (Table 18, urban; 1/5 per channel, sec. 4 text; Table 36:
%     share 1/5 for scenarios a, 2/5 for b): totals per km^2 and activity
%     factors; heights Table 43 (outdoor, per class) and Table 28 (indoor,
%     ECC Report 302 urban column); 20 m exclusion; height capped at 10.5 m
%     within 200 m (sec. 5.2.3.3).
%   - Mean e.i.r.p. (scenario 1): -41.3 dBm/MHz, high-power indoor
%     -31.3 dBm/MHz (Tables 20, 23); 4 dB body loss on 50% of portable
%     devices (sec. 5.2.2.3). Peak (scenario 2): +22.1 dB at 0.62% of the
%     activity (sec. 5.2.2.2; Tables 21, 24: 0 dBm/50 MHz = -4.4 dBm/30 MHz
%     against -26.5 dBm/30 MHz mean).
%   - Propagation (Table 35): P.452-16 at a time percentage uniform from
%     0.001% to 50%, redrawn each time instance. This recreation uses NTIA
%     ITM over flat terrain with a free-space floor (ground_path_loss_rev1)
%     instead, because this work doesn't use P.452 [DEVIATION]. Clutter:
%     P.2108 extended to 40 m (p2108_extended_rev1), location uniform
%     0.001-99.999%, fixed per deployment, only below 12 m. Indoor:
%     P.2109, 70% traditional / 30% thermally efficient, probability uniform.
%   - Polarization: not stated for study B; pol_dB (0) is applied to every
%     device.
%
%   Name-value options: scenario ("mean" or "peak"), density_scale (1 =
%   1/5 of the devices in the channel; 2 = 2/5), n_dep (100), n_time (5000),
%   pol_dB (0), weak_dB (-45: devices whose largest possible I/N is below
%   this are added as their mean, sum of AF * I), seed (1).
%   out: exceed_lt, exceed_pk, in_dB_p50 (n_dep-by-1), weak_dB_mean (mean
%   of the weak-device term), n_strong_mean.
%   Built-ins: RandStream, griddedInterpolant, fspl via ground_path_loss_rev1.
arguments
    opts.scenario (1,1) string {mustBeMember(opts.scenario, ["mean", "peak"])} = "mean"
    opts.density_scale (1,1) double {mustBeNonnegative} = 1
    opts.n_dep (1,1) double {mustBeInteger, mustBePositive} = 100
    opts.n_time (1,1) double {mustBeInteger, mustBePositive} = 5000
    opts.pol_dB (1,1) double = 0
    opts.weak_dB (1,1) double = -45
    opts.seed (1,1) double = 1
end
here = fileparts(mfilename('fullpath'));
addpath(fileparts(here));
ground_uwb_deps_rev1(string(fileparts(fileparts(fileparts(here)))), true, true, true);
f = 6500; h_rx = 25; g_max = 38.7; diam = 1.8; feeder = 1.3; n_dBm = -109;
ae_m = 4 / 3 * 6371e3;
half = 7.5;                                                       % km, half side of the square
% device classes: total per km^2 per channel (Table 18 / 5), activity, EIRP, body loss, indoor, heights
cls = struct( ...
    'name',   {"Indoor, existing", "Indoor, high power", "Outdoor, existing", "Parking", "Logistics", "PACS", "Vehicular fixed", "Vehicular mobile"}, ...
    'dens',   {500, 500, 80, 80, 10, 40, 80, 200}, ...
    'af',     {0.01, 0.01, 0.01, 0.0025, 0.003, 0.0001, 0.05, 0.01}, ...
    'eirp',   {-41.3, -31.3, -41.3, -41.3, -41.3, -41.3, -41.3, -41.3}, ...
    'body',   {true, true, true, false, false, false, false, false}, ...
    'indoor', {true, true, false, false, false, false, false, false}, ...
    'h',      {[], [], 1.5, [5 10], [5 10], 2, [5 10], 1.5}, ...
    'hp',     {[], [], 1, [0.9 0.1], [0.8 0.2], 1, [0.95 0.05], 1});
h_in = 1.5:3:28.5;                                                % Table 28, ECC Report 302 urban column
p_in = [77.85 17.85 2.85 0.52 0.36 0.24 0.16 0.09 0.05 0.02]; p_in = p_in / sum(p_in);
if opts.scenario == "peak", pk_db = 22.1; pk_af = 0.0062; else, pk_db = 0; pk_af = 1; end
% ITM base-loss tables per device height (flat terrain, free-space floor)
hs = unique([h_in 1.5 2 5 10]);
dg = logspace(log10(0.02), log10(11), 60)';
tg = logspace(log10(0.001), log10(50), 12);
F = cell(numel(hs), 1);
for ih = 1:numel(hs)
    Lt = zeros(numel(dg), numel(tg));
    for it = 1:numel(tg)
        Lt(:, it) = ground_path_loss_rev1(dg, f, h_rx, tg(it), 50, model = "itm", clutter = false, h_tx_m = hs(ih));
    end
    F{ih} = griddedInterpolant({log10(dg), log10(tg)}, Lt, 'linear', 'nearest');
end
% P.2109 tables (probability x elevation) for the two building types
pb = linspace(1e-5, 1 - 1e-5, 201)'; th = 0:1:90;
Tb = {griddedInterpolant({pb, th}, bel_itu_p2109_rev1(f, pb, th, "traditional"), 'linear', 'nearest'), ...
      griddedInterpolant({pb, th}, bel_itu_p2109_rev1(f, pb, th, "thermally_efficient"), 'linear', 'nearest')};
rs = RandStream('mrg32k3a', Seed = opts.seed);
out.exceed_lt = zeros(opts.n_dep, 1); out.exceed_pk = zeros(opts.n_dep, 1); out.in_dB_p50 = zeros(opts.n_dep, 1);
wk = zeros(opts.n_dep, 1); ns = zeros(opts.n_dep, 1);
for idep = 1:opts.n_dep
    X = []; Y = []; H = []; E = []; A = []; B = []; IND = [];
    for k = 1:numel(cls)
        n = poissinv(rand(rs), cls(k).dens * opts.density_scale * (2 * half)^2);
        if n == 0, continue; end
        x = (2 * rand(rs, n, 1) - 1) * half; y = (2 * rand(rs, n, 1) - 1) * half;
        if cls(k).indoor
            hh = h_in(discretize(rand(rs, n, 1), [0 cumsum(p_in)]))';
        else
            hh = cls(k).h(discretize(rand(rs, n, 1), [0 cumsum(cls(k).hp)]))';
        end
        X = [X; x]; Y = [Y; y]; H = [H; hh(:)]; E = [E; cls(k).eirp + zeros(n, 1)]; %#ok<AGROW>
        A = [A; cls(k).af * pk_af + zeros(n, 1)]; B = [B; cls(k).body & (rand(rs, n, 1) < 0.5)]; %#ok<AGROW>
        IND = [IND; cls(k).indoor + false(n, 1)]; %#ok<AGROW>
    end
    if isempty(X)
        out.exceed_lt(idep) = 0; out.exceed_pk(idep) = 0; out.in_dB_p50(idep) = -Inf;
        continue
    end
    d = hypot(X, Y);
    keep = d >= 0.02; X = X(keep); Y = Y(keep); H = H(keep); E = E(keep); A = A(keep); B = B(keep); IND = IND(keep); d = d(keep);
    H(d < 0.2) = min(H(d < 0.2), 10.5);
    % gain toward each device: boresight horizontal along +y, 4/3 Earth drop
    z = H - h_rx - (1000 * d).^2 / (2 * ae_m);
    phi = acosd((1000 * Y) ./ sqrt((1000 * X).^2 + (1000 * Y).^2 + z.^2));
    G = f1245_gain_rev1(phi, diam, f, g_max);
    % fixed per deployment: clutter (below 12 m), building, body
    Lc = zeros(size(d)); lo = H < 12;
    Lc(lo) = p2108_extended_rev1(f / 1000, d(lo), 0.001 + 99.998 * rand(rs, nnz(lo), 1));
    Lb = zeros(size(d)); ii = find(IND);
    thd = min(90, atand(abs(h_rx - H(ii)) ./ (1000 * d(ii))));
    u = 1e-5 + (1 - 2e-5) * rand(rs, numel(ii), 1); te = rand(rs, numel(ii), 1) >= 0.7;
    Lb(ii(~te)) = Tb{1}(u(~te), thd(~te)); Lb(ii(te)) = Tb{2}(u(te), thd(te));
    c0 = E + pk_db - 4 * B - Lb - Lc + G - feeder - opts.pol_dB - n_dBm;   % I/N before base loss
    [~, ih] = ismember(H, hs);
    Lmin = zeros(size(d));
    for q = unique(ih)', s = ih == q; Lmin(s) = F{q}(log10(d(s)), log10(50 + zeros(nnz(s), 1))); end   % free-space floor: ITM = FS here
    for q = unique(ih)', s = ih == q; Lmin(s) = min(Lmin(s), F{q}(log10(d(s)), log10(0.001 + zeros(nnz(s), 1)))); end
    imax = c0 - Lmin;
    st = imax >= opts.weak_dB;
    wk(idep) = sum(A(~st) .* 10.^(imax(~st) / 10));             % weak devices: mean term (upper bound)
    ns(idep) = nnz(st);
    cs = c0(st); as = A(st); ds = d(st); hq = ih(st);
    tot = wk(idep) + zeros(opts.n_time, 1);
    % active (device, instance) pairs, drawn sparsely: each device's number of active instances is
    % Poisson(n_time * AF) (Binomial for n_time >> 1), at random instances; repeats removed.
    % A dense device-by-instance draw is too slow at peak power (thousands of strong devices).
    nk = poissinv(rand(rs, numel(cs), 1), opts.n_time * as);
    kk = repelem((1:numel(cs))', nk);
    jj = randi(rs, opts.n_time, numel(kk), 1);
    kj = unique([kk jj], 'rows'); kk = kj(:, 1); jj = kj(:, 2);
    if ~isempty(kk)
        tp = 0.001 + (50 - 0.001) * rand(rs, numel(kk), 1);     % time percentage per path and instance
        Lk = zeros(numel(kk), 1);
        for q = unique(hq(kk))', s = hq(kk) == q; Lk(s) = F{q}(log10(ds(kk(s))), log10(tp(s))); end
        tot = tot + accumarray(jj, 10.^((cs(kk) - Lk) / 10), [opts.n_time 1]);
    end
    idb = 10 * log10(tot);
    out.exceed_lt(idep) = mean(idb > -20);
    out.exceed_pk(idep) = mean(idb > 5);
    out.in_dB_p50(idep) = median(idb);
end
out.weak_dB_mean = 10 * log10(mean(wk));
out.n_strong_mean = mean(ns);
end
