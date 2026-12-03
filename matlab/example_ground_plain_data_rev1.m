%EXAMPLE_GROUND_PLAIN_DATA_REV1 Extra data for the plain-language figures nv07-nv09 of the terrestrial UWB paper.
%   Writes docs/dow_results/ground_fig/:
%     nv_single.csv   one outdoor and one indoor device against distance on
%                     each receiver's azimuth (long-term, ITM 20%, clutter 50%,
%                     no clutter < 0.25 km), and the number of such devices it
%                     takes to reach the long-term criterion (nv07)
%     nv_drone.csv    one drone (beam centerline and 122 m) and one phone at
%                     the same distances from the fixed link (nv08); drone in
%                     free space (paper 2), phone with ITM + P.2108
%     nv_ladder.csv   upper long-term aggregate as assumptions are relaxed
%                     one after another (cumulative), indoor population (nv09)
%   Run: matlab -batch "run('matlab/example_ground_plain_data_rev1.m')"

here = fileparts(mfilename('fullpath'));
addpath(here);
ground_uwb_deps_rev1(string(fileparts(fileparts(here))), true, true, true);
out = fullfile(here, '..', 'docs', 'dow_results', 'ground_fig');
p = uwb_fs_fss_params_rev1();
crit = [p.fs.in_long_dB p.fss.in_long_dB];

%% nv07: one device against distance and devices needed
d = logspace(log10(0.3), log10(20), 60)';
T = table(d, 'VariableNames', {'distance_km'});
rx = ["fs", "fss"];
for q = 1:2
    if rx(q) == "fs", X = d; Y = 0; else, X = 0; Y = d; end
    o = ground_victim_interference_rev1(rx(q), X, Y);
    oi = ground_victim_interference_rev1(rx(q), X, Y, building = "traditional");
    T.(rx(q) + "_IN_outdoor_dB") = o.in_dB(:);
    T.(rx(q) + "_IN_indoor_dB") = oi.in_dB(:);
    T.(rx(q) + "_devices_to_criterion_outdoor") = 10.^((crit(q) - o.in_dB(:)) / 10);   % equal devices at that distance
    T.(rx(q) + "_devices_to_criterion_indoor") = 10.^((crit(q) - oi.in_dB(:)) / 10);
end
writetable(T, fullfile(out, 'nv_single.csv'));

%% nv08: drone against phone, fixed link
dd = [0.5 1 2 5 10]';
dr = fs_drone_approach_rev1(dd, 0, NaN);
dh = fs_drone_approach_rev1(dd, 0, p.drone.h_max_m);
ph = ground_victim_interference_rev1("fs", dd, 0);
pin = ground_victim_interference_rev1("fs", dd, 0, building = "traditional");
writetable(table(dd, dr.in_dB(:), dh.in_dB(:), ph.in_dB(:), pin.in_dB(:), 'VariableNames', ...
    {'distance_km', 'drone_beam_centerline_dB', 'drone_122m_dB', 'phone_outdoor_dB', 'phone_indoor_dB'}), fullfile(out, 'nv_drone.csv'));

%% nv09: assumption ladder (cumulative), indoor population, long-term
steps = struct('lab', {"Most conservative: no clutter within 250 m, all devices active, traditional buildings, EIRP at the limit", ...
    "Hold the 0.25 km clutter loss", "Add a 50/50 mix of thermally efficient buildings", "Use measured device EIRP (-0.54 dB)", ...
    "Count densities as totals at 5% activity"}, 'rule', {"none", "hold", "hold", "hold", "hold"}, ...
    'bld', {"traditional", "traditional", "mix", "mix", "mix"}, 'off', {0, 0, 0, -0.54, -0.54}, 'dens', {500, 500, 500, 500, 25});
rows = {};
for q = 1:2
    for s = 1:numel(steps)
        pp = struct('name', "indoor", 'density_per_km2', steps(s).dens, 'building', steps(s).bld);
        o = ground_aggregate_rev1(rx(q), pp, short_rule = steps(s).rule, eirp_offset_dB = steps(s).off, n_iter = 1000, seed = 1);
        rows{end + 1, 1} = table(rx(q), s, steps(s).lab, o.median_dB, o.ci95_dB(2), crit(q), ...
            'VariableNames', {'receiver', 'step', 'assumption', 'median_IN_dB', 'p97_5_IN_dB', 'criterion_IN_dB'}); %#ok<SAGROW>
    end
end
L = vertcat(rows{:});
writetable(L, fullfile(out, 'nv_ladder.csv'));
disp(L(:, [1 2 4 5]));
