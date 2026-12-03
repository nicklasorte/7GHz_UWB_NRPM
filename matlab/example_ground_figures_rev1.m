%EXAMPLE_GROUND_FIGURES_REV1 Data for the ten step-by-step figures of the terrestrial UWB working paper.
%   Writes docs/dow_results/ground_fig/*.csv for matlab/viz/tg01-tg10
%   (plan_terrestrial_figures_rev0.md):
%     tg_gain.csv         receiver gain toward a 1.5 m device (step 2)
%     tg_loss.csv         ITM over flat terrain against free space (step 3)
%     tg_clutter.csv      P.2108 loss by distance and location % (step 4)
%     tg_bel.csv          P.2109 building entry loss CDFs (step 5)
%     tg_budget.csv       link budget, one device at 1 km on azimuth (step 6)
%     tg_map_fs.csv, tg_map_fss.csv  single-device I/N plan view (step 7)
%     tg_rings.csv        cumulative share of the mean aggregate (step 8)
%     tg_draws.csv        aggregate I/N per location realization (step 9)
%     tg_criteria.csv     criteria used (steps 9-10)
%     tg_sensitivity.csv  one-at-a-time changes to the worst cases (step 10)
%   Run: matlab -batch "run('matlab/example_ground_figures_rev1.m')"  (about 15 minutes)

here = fileparts(mfilename('fullpath'));
addpath(here);
ground_uwb_deps_rev1(string(fileparts(fileparts(here))), true, true, true);   % ITM, P.2108, P.2109 from sibling clones
out = fullfile(here, '..', 'docs', 'dow_results', 'ground_fig');
if ~isfolder(out), mkdir(out); end
log_file = fullfile(out, 'run_log_ground_fig_rev1.txt');
if isfile(log_file), delete(log_file); end
diary(log_file);
p = uwb_fs_fss_params_rev1();
rx = ["fs", "fss"];
f = [p.fs.f_MHz p.fss.f_MHz];
h = [p.fs.h_m p.fss.h_m];
n_dBm = [p.fs.n_dBm_MHz p.fss.n_dBm_MHz];
feed = [p.fs.feeder_dB p.fss.feeder_dB];
inpkt = 7.3;                                                     % dB, 47 CFR 15.521(d), (g)

%% criteria
C = table(["fs"; "fs"; "fs"; "fss"; "fss"; "fss"; "fss"], ...
    ["Long-term, F.758"; "Short-term, ECC 251"; "Short-term, ECC 327"; "Long-term, S.1432"; "Long-term, -10.5 dB"; "Short-term, -6 dB"; "Short-term, ECC 327"], ...
    [p.fs.in_long_dB; p.fs.in_short_dB; p.fs.in_short_dB; p.fss.in_long_dB; p.fss.in_long2_dB; p.fss.in_short2_dB; p.fss.in_short_dB], ...
    [20; 0.00045; 4.5e-5; 20; 20; p.fss.pct_short2; 0.005], ...
    'VariableNames', {'receiver', 'criterion', 'IN_dB', 'time_pct'});
writetable(C, fullfile(out, 'tg_criteria.csv'));

%% step 2: gain toward a ground device
x = logspace(log10(0.03), log10(40), 400)';
G = table(x, 'VariableNames', {'distance_km'});
for q = 1:2
    if rx(q) == "fs", A = {x, 0}; B = {0, x}; else, A = {0, x}; B = {x, 0}; end
    for s = 1:2
        if s == 1, xy = A; tag = "_azimuth"; else, xy = B; tag = "_90deg"; end
        o = ground_victim_interference_rev1(rx(q), xy{1}, xy{2}, model = "fs", clutter = false);
        G.(rx(q) + "_phi" + tag) = o.phi_deg(:);
        G.(rx(q) + "_gain_dBi" + tag) = o.in_dB(:) + n_dBm(q) + o.loss_dB(:) - p.uwb.eirp_dBm_MHz + feed(q);
    end
end
writetable(G, fullfile(out, 'tg_gain.csv'));

%% step 3: ITM against free space
d = logspace(0, log10(60), 120)';
Lt = table(d, 'VariableNames', {'distance_km'});
for q = 1:2
    [Li, inf] = ground_path_loss_rev1(d, f(q), h(q), [50 20 0.005], 50, clutter = false);
    Lt.(rx(q) + "_FS_dB") = inf.free_space_dB;
    Lt.(rx(q) + "_ITM50_dB") = Li(:, 1);
    Lt.(rx(q) + "_ITM20_dB") = Li(:, 2);
    Lt.(rx(q) + "_ITM0p005_dB") = Li(:, 3);
end
writetable(Lt, fullfile(out, 'tg_loss.csv'));

%% step 4: P.2108 clutter
dc = logspace(log10(0.03), log10(40), 300)';
Ct = table(dc, 'VariableNames', {'distance_km'});
for pl = [5 50 95]
    v = zeros(size(dc)); ok = dc >= 0.25;
    v(ok) = p2108_terrestrial_rev1(f(1) / 1000, dc(ok), pl);
    Ct.("loc" + pl + "_none_dB") = v;
    v(~ok) = p2108_terrestrial_rev1(f(1) / 1000, 0.25, pl);
    Ct.("loc" + pl + "_hold_dB") = v;
end
writetable(Ct, fullfile(out, 'tg_clutter.csv'));

%% step 5: P.2109 CDFs
pb = linspace(0.01, 0.99, 99)';
Bt = table(pb, 'VariableNames', {'probability'});
for bt = ["traditional", "thermally_efficient"]
    for th = [0 30]
        Bt.(bt + "_" + th + "deg_dB") = bel_itu_p2109_rev1(f(1), pb, th, bt);
    end
end
writetable(Bt, fullfile(out, 'tg_bel.csv'));

%% step 6: link budget, one device 1 km out on azimuth
rows = {};
for q = 1:2
    if rx(q) == "fs", xy = {1, 0}; else, xy = {0, 1}; end
    for ind = [false true]
        bld = ""; if ind, bld = "traditional"; end
        o = ground_victim_interference_rev1(rx(q), xy{1}, xy{2}, building = bld);
        o0 = ground_victim_interference_rev1(rx(q), xy{1}, xy{2}, model = "fs", clutter = false);
        g = o0.in_dB + n_dBm(q) + o0.loss_dB - p.uwb.eirp_dBm_MHz + feed(q);
        basic = o.loss_dB - o.clutter_dB - o.building_dB;
        i_dBm = p.uwb.eirp_dBm_MHz - feed(q) + g - basic - o.clutter_dB - o.building_dB;
        assert(abs(i_dBm - n_dBm(q) - o.in_dB) < 1e-9, 'tg:budget', 'Budget steps do not sum to the computed I/N.');
        rows{end + 1, 1} = table(rx(q), ind, p.uwb.eirp_dBm_MHz, -feed(q), g, -basic, -o.clutter_dB, -o.building_dB, ...
            i_dBm, n_dBm(q), o.in_dB, 'VariableNames', {'receiver', 'indoor', 'eirp_dBm_MHz', 'feeder_dB', 'gain_dBi', ...
            'basic_loss_dB', 'clutter_dB', 'building_dB', 'I_dBm_MHz', 'N_dBm_MHz', 'IN_dB'}); %#ok<SAGROW>
    end
end
writetable(vertcat(rows{:}), fullfile(out, 'tg_budget.csv'));

%% step 7: plan view, one outdoor device, clutter 50%, no clutter below 0.25 km, ITM 20%
span = [10 2];
for q = 1:2
    g1 = linspace(-span(q), span(q), 160);                        % even count: no point at the receiver itself
    [X, Y] = meshgrid(g1, g1);
    o = ground_victim_interference_rev1(rx(q), X, Y);
    writetable(table(X(:), Y(:), o.in_dB(:), 'VariableNames', {'x_km', 'y_km', 'IN_dB'}), fullfile(out, "tg_map_" + rx(q) + ".csv"));
end

%% populations
pops = struct('key', {"handheld", "indoor_trad", "indoor_mix"}, ...
    'name', {"Handheld outdoors, 7/km^2", "Indoor, 500/km^2, traditional", "Indoor, 500/km^2, 50/50 mix"}, ...
    'density_per_km2', {7, 500, 500}, 'building', {"", "traditional", "mix"});
rules = ["none", "hold"];

%% step 8: where the mean aggregate comes from
r = logspace(log10(0.02), log10(60), 300);
az = (0.25:0.5:359.75)';
rows = {};
for q = 1:2
    dg = logspace(log10(0.02), log10(60), 200)';
    Fb = griddedInterpolant(log10(dg), ground_path_loss_rev1(dg, f(q), h(q), 20, 50, clutter = false), 'linear', 'nearest');
    [RR, AA] = meshgrid(r, az);
    o = ground_victim_interference_rev1(rx(q), RR .* sind(AA), RR .* cosd(AA), model = "fs", clutter = false);
    cellA = (r .* gradient(r)) .* deg2rad(0.5);
    lin = sum(10.^((o.in_dB + o.loss_dB - Fb(log10(RR))) / 10), 1) .* cellA;   % per radius, before clutter and building
    pq = (0.5:1:99.5)';
    thr = atand((h(q) - 1.5) ./ (1000 * r));
    for k = 1:numel(pops)
        for s = 1:2
            dd = r + zeros(size(pq)); pp = pq + zeros(size(r)); Lc = zeros(size(dd));
            ok = dd >= 0.25; if rules(s) == "hold", dd(~ok) = 0.25; ok(:) = true; end
            Lc(ok) = p2108_terrestrial_rev1(f(q) / 1000, dd(ok), pp(ok));
            mc = mean(10.^(-Lc / 10), 1);
            mb = ones(size(r));
            if pops(k).building ~= ""
                pbg = linspace(0.005, 0.995, 199)';
                m1 = mean(10.^(-bel_itu_p2109_rev1(f(q), pbg, thr, "traditional") / 10), 1);
                m2 = mean(10.^(-bel_itu_p2109_rev1(f(q), pbg, thr, "thermally_efficient") / 10), 1);
                if pops(k).building == "traditional", mb = m1; else, mb = 0.5 * (m1 + m2); end
            end
            ring = lin .* mc .* mb * pops(k).density_per_km2;
            rows{end + 1, 1} = table(repmat(rx(q), numel(r), 1), repmat(pops(k).key, numel(r), 1), repmat(rules(s), numel(r), 1), ...
                r(:), cumsum(ring(:)) / sum(ring), repmat(10 * log10(sum(ring)), numel(r), 1), ...
                'VariableNames', {'receiver', 'population', 'short_path_rule', 'radius_km', 'cumulative_share', 'mean_total_IN_dB'}); %#ok<SAGROW>
        end
    end
end
writetable(vertcat(rows{:}), fullfile(out, 'tg_rings.csv'));

%% step 9: aggregate draws per location realization
runs = struct('receiver', {}, 'key', {}, 'time_pct', {}, 'model', {}, 'off', {});
for q = 1:2
    Cq = C(C.receiver == rx(q), :);
    pcts = unique(Cq.time_pct, 'stable')';
    for t = pcts
        if t == 20
            runs(end + 1) = struct('receiver', rx(q), 'key', "ITM, 20% of time", 'time_pct', t, 'model', "itm", 'off', 0); %#ok<SAGROW>
        else
            runs(end + 1) = struct('receiver', rx(q), 'key', "ITM, " + t + "% of time, in-packet", 'time_pct', t, 'model', "itm", 'off', inpkt); %#ok<SAGROW>
        end
    end
    runs(end + 1) = struct('receiver', rx(q), 'key', "Free-space bound, in-packet", 'time_pct', 20, 'model', "fs", 'off', inpkt); %#ok<SAGROW>
end
rows = {};
for u = 1:numel(runs)
    for k = 1:numel(pops)
        for s = 1:2
            o = ground_aggregate_rev1(runs(u).receiver, pops(k), model = runs(u).model, time_pct = runs(u).time_pct, ...
                short_rule = rules(s), eirp_offset_dB = runs(u).off, n_iter = 1000, seed = 1);
            nn = numel(o.in_dB);
            rows{end + 1, 1} = table(repmat(runs(u).receiver, nn, 1), repmat(pops(k).key, nn, 1), repmat(rules(s), nn, 1), ...
                repmat(runs(u).key, nn, 1), repmat(runs(u).time_pct, nn, 1), (1:nn)', o.in_dB, ...
                'VariableNames', {'receiver', 'population', 'short_path_rule', 'propagation', 'time_pct', 'realization', 'IN_dB'}); %#ok<SAGROW>
            fprintf('%s | %s | %s | %s: median %.2f, 97.5th %.2f\n', runs(u).receiver, pops(k).key, rules(s), runs(u).key, ...
                median(o.in_dB), prctile(o.in_dB, 97.5));
        end
    end
end
writetable(vertcat(rows{:}), fullfile(out, 'tg_draws.csv'));

%% step 10: sensitivity of the worst cases (indoor traditional, no clutter below 0.25 km, long-term)
base = pops(2);
chg = struct('lab', {"Base", "0.25 km clutter loss held", "50/50 building mix", "Densities are totals at 5% activity", ...
    "Measured device EIRP (-0.54 dB)", "Monte Carlo boundary at 10 km", "Second random seed"}, ...
    'rule', {"none", "hold", "none", "none", "none", "none", "none"}, 'bld', {"traditional", "traditional", "mix", "traditional", ...
    "traditional", "traditional", "traditional"}, 'dens', {500, 500, 500, 25, 500, 500, 500}, 'off', {0, 0, 0, 0, -0.54, 0, 0}, ...
    'rin', {5, 5, 5, 5, 5, 10, 5}, 'seed', {1, 1, 1, 1, 1, 1, 2});
rows = {};
for q = 1:2
    for v = 1:numel(chg)
        pp = base; pp.building = chg(v).bld; pp.density_per_km2 = chg(v).dens;
        o = ground_aggregate_rev1(rx(q), pp, short_rule = chg(v).rule, eirp_offset_dB = chg(v).off, ...
            r_inner_km = chg(v).rin, n_iter = 1000, seed = chg(v).seed);
        rows{end + 1, 1} = table(rx(q), chg(v).lab, o.median_dB, o.ci95_dB(2), 'VariableNames', ...
            {'receiver', 'change', 'median_IN_dB', 'p97_5_IN_dB'}); %#ok<SAGROW>
    end
end
writetable(vertcat(rows{:}), fullfile(out, 'tg_sensitivity.csv'));
disp(vertcat(rows{:}));
diary off;
