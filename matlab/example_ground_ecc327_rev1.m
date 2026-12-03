%EXAMPLE_GROUND_ECC327_REV1 Terrestrial aggregate rerun on ECC Report 327's active-device densities.
%   ECC Report 327 (1 October 2021), Table 18 and Table 41 (urban): devices/km^2,
%   activity factor, and simultaneously active devices/km^2. Tables 19, 22, 42, 43
%   divide by five 500 MHz channels:
%     Indoor, existing regulation: 2500/km^2 x 1% = 25 active -> 5 active/km^2 per channel.
%     Indoor, high power (-31.3 dBm/MHz): another 5 per channel; not legal under 47 CFR 15.517, omitted.
%     Outdoor, existing regulation (portable, 1.5 m): 400/km^2 x 1% = 4 -> 0.8 active/km^2 per channel.
%     Total outdoor, all classes (parking, logistics, PACS, vehicular): 7 active/km^2 per channel.
%   Paper 1 and the terrestrial paper coded 7 (handheld) and 500 (indoor) as active.
%   ECC Report 327 Table 25 note: a second simulation set doubles the devices for
%   uneven use of the five channels; basis "ECC 327 x2" does the same.
%   Writes docs/dow_results/ground_ecc327/ecc_draws.csv and ecc_verdict.csv.
here = fileparts(mfilename('fullpath'));
addpath(here);
out = fullfile(here, '..', 'docs', 'dow_results', 'ground_ecc327');
if ~isfolder(out), mkdir(out); end
C = readtable(fullfile(here, '..', 'docs', 'dow_results', 'ground_fig', 'tg_criteria.csv'), 'TextType', 'string');
inpkt = 7.3;                                                     % dB, 47 CFR 15.521(d), (g)
rx = ["fs", "fss"]; rules = ["none", "hold"];

%% check: the outer-annulus mean scales with density
% hand-worked: 500 -> 5 active/km^2 is 10*log10(100) = 20.00 dB lower
pa = struct('name', "chk", 'density_per_km2', 500, 'building', "traditional");
pb = pa; pb.density_per_km2 = 5;
oa = ground_aggregate_rev1("fs", pa, n_iter = 50, seed = 1);
ob = ground_aggregate_rev1("fs", pb, n_iter = 50, seed = 1);
dchk = oa.outer_dB - ob.outer_dB;
assert(abs(dchk - 20) < 0.01, 'uwb:ecc327:scale', 'outer mean moved %.3f dB, expected 20.00 dB', dchk);
fprintf('check: outer mean drop %.3f dB (expected 20.00)\n', dchk);

%% bases and populations
bases = struct('name', {"ECC 327, U.S. rules", "ECC 327 x2, uneven channels"}, 'k', {1, 2});
pop0 = struct('key', {"handheld", "indoor_trad", "indoor_mix"}, 'density_per_km2', {0.8, 5, 5}, 'building', {"", "traditional", "mix"});

%% draws
rows = {};
for b = 1:numel(bases)
    for q = 1:2
        Cq = C(C.receiver == rx(q), :);
        for t = unique(Cq.time_pct, 'stable')'
            if t == 20, key = "ITM, 20% of time"; off = 0; else, key = "ITM, " + t + "% of time, in-packet"; off = inpkt; end
            for k = 1:numel(pop0)
                pk = pop0(k); pk.name = pk.key; pk.density_per_km2 = pk.density_per_km2 * bases(b).k;
                pk = rmfield(pk, 'key');
                for s = 1:2
                    o = ground_aggregate_rev1(rx(q), pk, time_pct = t, short_rule = rules(s), eirp_offset_dB = off, n_iter = 1000, seed = 1);
                    nn = numel(o.in_dB);
                    rows{end + 1, 1} = table(repmat(bases(b).name, nn, 1), repmat(rx(q), nn, 1), repmat(pop0(k).key, nn, 1), ...
                        repmat(pk.density_per_km2, nn, 1), repmat(rules(s), nn, 1), repmat(key, nn, 1), repmat(t, nn, 1), (1:nn)', o.in_dB, ...
                        'VariableNames', {'basis', 'receiver', 'population', 'active_per_km2', 'short_path_rule', 'propagation', 'time_pct', 'realization', 'IN_dB'}); %#ok<SAGROW>
                    fprintf('%s | %s | %s | %s | %s: median %.2f, 97.5th %.2f\n', bases(b).name, rx(q), pop0(k).key, rules(s), key, ...
                        median(o.in_dB), prctile(o.in_dB, 97.5));
                end
            end
        end
    end
end
D = vertcat(rows{:});
writetable(D, fullfile(out, 'ecc_draws.csv'));

%% verdict: worst population at the 97.5th percentile against each criterion
G = groupsummary(D, {'basis', 'receiver', 'population', 'short_path_rule', 'time_pct'}, @(x) prctile(x, 97.5), 'IN_dB');
G.Properties.VariableNames{end} = 'p97_5_IN_dB';
vr = {};
for b = 1:numel(bases)
    for c = 1:height(C)
        for s = 1:2
            g = G(G.basis == bases(b).name & G.receiver == C.receiver(c) & G.short_path_rule == rules(s) & G.time_pct == C.time_pct(c), :);
            [w, iw] = max(g.p97_5_IN_dB);
            vr{end + 1, 1} = table(bases(b).name, C.receiver(c), C.criterion(c), C.IN_dB(c), C.time_pct(c), rules(s), g.population(iw), w, C.IN_dB(c) - w, ...
                'VariableNames', {'basis', 'receiver', 'criterion', 'criterion_IN_dB', 'time_pct', 'short_path_rule', 'worst_population', 'worst_p97_5_IN_dB', 'margin_dB'}); %#ok<SAGROW>
        end
    end
end
V = vertcat(vr{:});
writetable(V, fullfile(out, 'ecc_verdict.csv'));
disp(V);
disp('DONE');
