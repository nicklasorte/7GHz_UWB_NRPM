%EXAMPLE_ECC_RECREATE_REV1 Recreate ECC Report 251 and ECC Report 327 FS/FSS results and write the comparison.
%   Run from any folder. Needs github.com/nicklasorte/matlab_itu_p452
%   (P.452-18, with matlab_itm for terrain helpers) and itu_p2108 next to
%   this repository, or on the path. Set MATLAB_P452_DIR and
%   MATLAB_P452_ITM_DIR to point elsewhere.
%   Writes docs/ecc_recreate/*.csv and docs/ecc_recreate/run_log_ecc_recreate_rev1.txt.

here = fileparts(mfilename('fullpath'));
root = fullfile(here, '..', '..');
addpath(here, fullfile(here, '..'));
p452_dir = getenv('MATLAB_P452_DIR');
if isempty(p452_dir), p452_dir = fullfile(root, '..', 'matlab_itu_p452'); end
if isempty(which('p452_p2p_rev1'))
    if ~isfolder(p452_dir)
        error('example_ecc_recreate_rev1:noP452', 'matlab_itu_p452 not found at %s; set MATLAB_P452_DIR.', p452_dir);
    end
    addpath(p452_dir); p452_addpath_rev1;
end
if isempty(which('p2108_terrestrial_rev1'))
    p2108_src = fullfile(root, '..', 'itu_p2108', 'src');
    if ~isfolder(p2108_src)
        error('example_ecc_recreate_rev1:noP2108', 'itu_p2108 not found at %s.', p2108_src);
    end
    addpath(p2108_src);
end
out_dir = fullfile(root, 'docs', 'ecc_recreate');
if ~isfolder(out_dir), mkdir(out_dir); end
log_file = fullfile(out_dir, 'run_log_ecc_recreate_rev1.txt');
if isfile(log_file), delete(log_file); end
diary(log_file);
fprintf('ECC recreation run %s\n\n', string(datetime('now', 'TimeZone', 'UTC'), 'yyyy-MM-dd HH:mm:ss ''UTC'''));

%% ECC Report 251, section 2.1.5
r251 = ecc251_fs_distance_rev1(pa_dBm_MHz = -48.3);
t251 = table(["stationary (long term)"; "in motion (short term)"], ...
    [r251.d_stationary_km; r251.d_in_motion_km], [r251.published_stationary_km; r251.published_in_motion_km], ...
    'VariableNames', {'case', 'recreated_km', 'published_km'});
t251.difference_pct = 100 * (t251.recreated_km - t251.published_km) ./ t251.published_km;
fprintf('ECC Report 251, FS protection distance (Table 2 inputs, PA = -48.3 dBm/MHz):\n'); disp(t251);
writetable(t251, fullfile(out_dir, 'ecc251_fs_distance.csv'));

%% ECC Report 327, Table 14 and Figures 42-43
r327 = ecc327_recreate_rev1();
fprintf('ECC Report 327, Table 14 (UWB outdoor into FS, 6 GHz):\n'); disp(r327.fs);
writetable(r327.fs, fullfile(out_dir, 'ecc327_fs_table14.csv'));
fprintf('ECC Report 327, Figures 42-43 (UWB outdoor into FSS, 7.575 GHz), receiver excess noise k T0 (F-1) B:\n'); disp(r327.fss);
writetable(r327.fss, fullfile(out_dir, 'ecc327_fss_fig42_43_kTe.csv'));
r327b = ecc327_recreate_rev1(fss_noise = "kT0F");
fprintf('Same, with N = k T0 F B:\n'); disp(r327b.fss);
writetable(r327b.fss, fullfile(out_dir, 'ecc327_fss_fig42_43_kT0F.csv'));
fprintf('%s\n', r327.notes);
diary off
