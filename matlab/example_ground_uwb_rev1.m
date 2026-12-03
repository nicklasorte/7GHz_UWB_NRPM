%EXAMPLE_GROUND_UWB_REV1 Terrestrial UWB devices into paper 2's fixed link and FSS earth station.
%   Implements plan_terrestrial_uwb_fs_fss_rev1.md, analyses T1, T2, T4, T5:
%   T1  one device: I/N against distance, both receivers, both short-path
%       rules, clutter at 50% and 5% of locations, outdoor and indoor
%       (ground_single.csv, ground_single_distances.csv)
%   T2  aggregate: handheld outdoors 7/km^2, indoor 500/km^2 (traditional
%       and 50/50 mix), long-term (ITM, 20%) and short-term (ITM at the
%       criterion's percentage, and the free-space bound), in-packet +7.3 dB
%       for short-term (ground_aggregate.csv)
%   T4  ITM against free space, no clutter (ground_itm_vs_fs.csv)
%   T5  elevated device (30 m, line of sight, free space, no clutter)
%       (ground_elevated.csv)
%   Densities are coded as active devices (paper 1); [CONFIRM against
%   ECC Report 327, whose Table 1 lists density and activity factor
%   separately]. Run: matlab -batch "run('matlab/example_ground_uwb_rev1.m')"

here = fileparts(mfilename('fullpath'));
addpath(here);
out_dir = fullfile(here, '..', 'docs', 'dow_results', 'ground');
if ~isfolder(out_dir), mkdir(out_dir); end
log_file = fullfile(out_dir, 'run_log_ground_rev1.txt');
if isfile(log_file), delete(log_file); end
diary(log_file);
p = uwb_fs_fss_params_rev1();
rx = ["fs", "fss"];
rx_lab = ["Fixed link", "FSS earth station"];
inpkt = 7.3;                                    % dB, in-packet over 1 ms average (47 CFR 15.521(d), (g); assumptions U5)
crit = struct('rx', {"fs", "fs", "fs", "fss", "fss"}, ...
    'name', {"Long-term", "Short-term (ECC 251)", "Short-term (ECC 327)", "Long-term", "Short-term (ECC 327 Table 38)"}, ...
    'in_dB', {p.fs.in_long_dB, p.fs.in_short_dB, p.fs.in_short_dB, p.fss.in_long_dB, p.fss.in_short_dB}, ...
    'pct', {20, 0.00045, 4.5e-5, 20, 0.005});

%% T1: one device
x = logspace(log10(0.03), log10(35), 300);
cases = struct('lab', {"No clutter", "Clutter 50%, no clutter < 0.25 km", "Clutter 50%, 0.25 km loss held", ...
    "Clutter 5%, no clutter < 0.25 km", "Indoor (P.2109 traditional, median), clutter 50%"}, ...
    'clutter', {false, true, true, true, true}, 'rule', {"none", "none", "hold", "none", "none"}, ...
    'loc', {50, 50, 50, 5, 50}, 'bld', {"", "", "", "", "traditional"});
rows = {}; drow = {};
for q = 1:2
    for k = 1:numel(cases)
        if rx(q) == "fs", X = x; Y = 0; else, X = 0; Y = x; end
        o = ground_victim_interference_rev1(rx(q), X, Y, clutter = cases(k).clutter, short_rule = cases(k).rule, ...
            loc_pct = cases(k).loc, building = cases(k).bld, time_pct = 20);
        o90 = ground_victim_interference_rev1(rx(q), Y, X, clutter = cases(k).clutter, short_rule = cases(k).rule, ...
            loc_pct = cases(k).loc, building = cases(k).bld, time_pct = 20);
        rows{end + 1, 1} = table(repmat(rx_lab(q), numel(x), 1), repmat(cases(k).lab, numel(x), 1), x(:), ...
            o.in_dB(:), o90.in_dB(:), 'VariableNames', {'receiver', 'scenario', 'distance_km', 'IN_on_azimuth_dB', 'IN_90deg_off_dB'}); %#ok<SAGROW>
        cr = crit([crit.rx] == rx(q));
        for c = 1:numel(cr)
            if cr(c).pct == 20
                v = o.in_dB;                                      % long-term: ITM 20%
            else
                v = ground_victim_interference_rev1(rx(q), X, Y, model = "fs", clutter = cases(k).clutter, ...
                    short_rule = cases(k).rule, loc_pct = cases(k).loc, building = cases(k).bld, eirp_offset_dB = inpkt).in_dB;
            end
            j = find(v >= cr(c).in_dB, 1, 'last');                % farthest distance at or above the criterion
            dmax = NaN; if ~isempty(j), dmax = x(j); end
            drow{end + 1, 1} = table(rx_lab(q), cases(k).lab, cr(c).name, cr(c).in_dB, dmax, ...
                'VariableNames', {'receiver', 'scenario', 'criterion', 'criterion_IN_dB', 'farthest_km_at_or_above'}); %#ok<SAGROW>
        end
    end
end
writetable(vertcat(rows{:}), fullfile(out_dir, 'ground_single.csv'));
D1 = vertcat(drow{:});
writetable(D1, fullfile(out_dir, 'ground_single_distances.csv'));
disp(D1);

%% T4: ITM against free space (no clutter)
d4 = logspace(0, log10(60), 60)';
T4 = table(d4, 'VariableNames', {'distance_km'});
for q = 1:2
    if rx(q) == "fs", f = p.fs.f_MHz; h = p.fs.h_m; else, f = p.fss.f_MHz; h = p.fss.h_m; end
    [Li, inf] = ground_path_loss_rev1(d4, f, h, [20 0.005], 50, clutter = false);
    Lf = ground_path_loss_rev1(d4, f, h, 20, 50, model = "fs", clutter = false);
    T4.(rx(q) + "_ITM_minus_FS_20pct_dB") = Li(:, 1) - Lf;
    T4.(rx(q) + "_ITM_minus_FS_0p005pct_dB") = Li(:, 2) - Lf;
    T4.(rx(q) + "_floor_binds_20pct") = inf.floor_binds(:, 1);
    fprintf('%s: ITM tail cautions %d; floor binds at 20%% on %d of %d distances\n', rx(q), inf.tail_cautions, nnz(inf.floor_binds(:, 1)), numel(d4));
end
writetable(T4, fullfile(out_dir, 'ground_itm_vs_fs.csv'));

%% T5: elevated device, line of sight
T5 = table(x(:), 'VariableNames', {'distance_km'});
for q = 1:2
    if rx(q) == "fs", X = x; Y = 0; else, X = 0; Y = x; end
    T5.(rx(q) + "_IN_dB") = ground_victim_interference_rev1(rx(q), X, Y, model = "fs", clutter = false, h_dev_m = 30).in_dB(:);
end
writetable(T5, fullfile(out_dir, 'ground_elevated.csv'));

%% T2: aggregate
pops = struct('name', {"Handheld outdoors, 7/km^2", "Indoor, 500/km^2, traditional", "Indoor, 500/km^2, 50/50 mix"}, ...
    'density_per_km2', {7, 500, 500}, 'building', {"", "traditional", "mix"});
rules = ["none", "hold"];
rows = {};
for q = 1:2
    cr = crit([crit.rx] == rx(q));
    for k = 1:numel(pops)
        for s = 1:2
            for c = 1:numel(cr)
                if cr(c).pct == 20
                    runs = struct('lab', "ITM", 'model', "itm", 'off', 0);
                else
                    runs = struct('lab', {"ITM", "Free-space bound"}, 'model', {"itm", "fs"}, 'off', {inpkt, inpkt});
                end
                for u = 1:numel(runs)
                    o = ground_aggregate_rev1(rx(q), pops(k), model = runs(u).model, time_pct = cr(c).pct, ...
                        short_rule = rules(s), eirp_offset_dB = runs(u).off, n_iter = 1000, seed = 1);
                    m0 = cr(c).in_dB - o.ci95_dB;                % margins to the criterion (positive = below)
                    if o.ci95_dB(2) < cr(c).in_dB, oc = "Pass"; elseif o.ci95_dB(1) > cr(c).in_dB, oc = "Fail"; else, oc = "Inconclusive"; end
                    rows{end + 1, 1} = table(rx_lab(q), pops(k).name, rules(s), cr(c).name, runs(u).lab, cr(c).in_dB, ...
                        o.median_dB, o.ci95_dB(1), o.ci95_dB(2), m0(2), m0(2) - 10, m0(2) - 20, oc, o.outer_tail_share, ...
                        'VariableNames', {'receiver', 'population', 'short_path_rule', 'criterion', 'propagation', ...
                        'criterion_IN_dB', 'median_IN_dB', 'ci_low_dB', 'ci_high_dB', 'margin_0dB_apport', ...
                        'margin_10dB_apport', 'margin_20dB_apport', 'outcome_0dB', 'outer_tail_share'}); %#ok<SAGROW>
                    fprintf('%s | %s | %s | %s | %s: median %.2f [%.2f %.2f] -> %s\n', rx(q), pops(k).name, rules(s), ...
                        cr(c).name, runs(u).lab, o.median_dB, o.ci95_dB, oc);
                end
            end
        end
    end
end
writetable(vertcat(rows{:}), fullfile(out_dir, 'ground_aggregate.csv'));
diary off;
