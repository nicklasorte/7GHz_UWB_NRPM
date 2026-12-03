%EXAMPLE_ECC327_STUDYB_REV1 Recreate ECC Report 327 section 5.2.3 (Study B) and compare with the published medians.
%   Published (sec. 5.2.3.7): median share of time above I/N = -20 dB:
%   0.93% (1a), 1.8% (1b), 0.06% (2a), 0.12% (2b); above +5 dB: 0.0026% (2a),
%   0.0051% (2b), not exceeded in 1a and 1b. Pass condition, set before the
%   run: each recreated median within a factor of 2 of the published value
%   (ITM replaces P.452-16, and P.2108-1 replaces P.2108-0).
%   Writes docs/ecc_recreate/ecc327_studyb.csv.
here = fileparts(mfilename('fullpath'));
addpath(here, fileparts(here));
out_dir = fullfile(here, '..', '..', 'docs', 'ecc_recreate');
if ~isfolder(out_dir), mkdir(out_dir); end
runs = struct('name', {"1a", "1b", "2a", "2b", "1a, 3 dB polarization"}, 'scenario', {"mean", "mean", "peak", "peak", "mean"}, ...
    'scale', {1, 2, 1, 2, 1}, 'n_time', {20000, 20000, 200000, 200000, 20000}, 'pol', {0, 0, 0, 0, 3}, ...
    'pub_lt', {0.93, 1.8, 0.06, 0.12, 0.93}, 'pub_pk', {0, 0, 0.0026, 0.0051, 0});
rows = cell(numel(runs), 1);
for k = 1:numel(runs)
    tic;
    o = ecc327_studyb_rev1(scenario = runs(k).scenario, density_scale = runs(k).scale, n_dep = 100, n_time = runs(k).n_time, ...
        pol_dB = runs(k).pol, seed = k);
    lt = 100 * median(o.exceed_lt); pk = 100 * median(o.exceed_pk);
    ratio = lt / runs(k).pub_lt;
    rows{k} = table(runs(k).name, runs(k).scenario, runs(k).scale, runs(k).pol, lt, 100 * prctile(o.exceed_lt, 25), 100 * prctile(o.exceed_lt, 75), ...
        runs(k).pub_lt, ratio, pk, runs(k).pub_pk, median(o.in_dB_p50), o.weak_dB_mean, o.n_strong_mean, abs(log2(ratio)) <= 1, ...
        'VariableNames', {'scenario', 'power', 'devices_share_of_fifth', 'pol_dB', 'median_pct_above_m20', 'p25_pct', 'p75_pct', ...
        'published_pct_above_m20', 'ratio_to_published', 'median_pct_above_p5', 'published_pct_above_p5', 'median_IN_dB', ...
        'weak_term_dB', 'strong_devices_mean', 'within_factor_2'});
    fprintf('%s: median %.3f%% above -20 dB (published %.3f%%), %.4f%% above +5 dB (published %.4f%%), %.0f s\n', ...
        runs(k).name, lt, runs(k).pub_lt, pk, runs(k).pub_pk, toc);
end
T = vertcat(rows{:}); disp(T);
writetable(T, fullfile(out_dir, 'ecc327_studyb.csv'));
disp('DONE');
