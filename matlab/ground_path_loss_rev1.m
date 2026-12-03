function [L, info] = ground_path_loss_rev1(d_km, f_mhz, h_rx_m, time_pct, loc_pct, opts)
%GROUND_PATH_LOSS_REV1 Basic transmission loss from a ground UWB device: ITM over flat terrain, P.2108 clutter, P.2109 building loss.
%   [L, info] = GROUND_PATH_LOSS_REV1(d_km, f_mhz, h_rx_m, time_pct, loc_pct)
%   returns the loss (dB) from a device at ground distance d_km (column)
%   to a receiver at height h_rx_m, for each time percentage (row). The
%   output is numel(d_km)-by-numel(time_pct).
%
%   Propagation (plan_terrestrial_uwb_fs_fss_rev1.md):
%     model "itm"  NTIA ITM v1.4 point-to-point (nicklasorte/matlab_itm,
%                  itm_p2p_rev1) over a flat profile (all elevations 0 m,
%                  about 100 m spacing), climate 5, N0 301, vertical
%                  polarization, mode 13, confidence 50%. Reliability r is
%                  the loss not exceeded r% of the time. Floor: never below
%                  free space. Below 1 km (ITM's minimum) free space is used.
%     model "fs"   Free space on the 4/3-Earth slant range.
%     clutter      ITU-R P.2108 sec. 3.2 terrestrial model at the device end
%                  (nicklasorte/itu_p2108, p2108_terrestrial_rev1), loc_pct
%                  percent of locations, for d >= 0.25 km. Below 0.25 km:
%                  short_rule "none" adds no clutter, "hold" adds the
%                  0.25 km value.
%     building     "" (outdoor), "traditional", or "thermally_efficient":
%                  ITU-R P.2109 (nicklasorte/BEL_itu_p2109,
%                  bel_itu_p2109_rev1) at probability bel_p and the
%                  device-to-receiver elevation angle.
%   No ITU-R P.452. ITM percentages below about 0.1% are in its far tail;
%   they are computed and counted in info.tail_cautions.
%
%   d_km, loc_pct, and bel_p: scalars or columns of one length (scalars broadcast).
%   info: floor_binds (logical, like L), itm_used (column),
%   tail_cautions (count of ITM evaluations flagged far in the tail),
%   clutter_dB and building_dB (columns).
%   Built-ins: fspl, implicit expansion; dependencies loaded from sibling
%   clones like aggregate_drone_mc_rev4 loads itu_p2108.
arguments
    d_km (:,1) double {mustBePositive}
    f_mhz (1,1) double {mustBePositive}
    h_rx_m (1,1) double {mustBePositive}
    time_pct (1,:) double {mustBeInRange(time_pct, 0, 100, 'exclusive')}
    loc_pct (:,1) double {mustBeInRange(loc_pct, 0, 100, 'exclusive')}
    opts.h_tx_m (1,1) double {mustBePositive} = 1.5
    opts.model (1,1) string {mustBeMember(opts.model, ["itm", "fs"])} = "itm"
    opts.clutter (1,1) logical = true
    opts.short_rule (1,1) string {mustBeMember(opts.short_rule, ["none", "hold"])} = "none"
    opts.building (1,1) string {mustBeMember(opts.building, ["", "traditional", "thermally_efficient"])} = ""
    opts.bel_p (:,1) double {mustBeInRange(opts.bel_p, 0, 1, 'exclusive')} = 0.5
    opts.k_factor (1,1) double = 4/3
    opts.re_km (1,1) double = 6371
    opts.dep_root (1,1) string = string(fileparts(fileparts(fileparts(mfilename('fullpath')))))
end
load_deps(opts.dep_root, opts.model, opts.clutter, opts.building ~= "");
m = max([numel(d_km), numel(loc_pct), numel(opts.bel_p)]);       % scalar inputs broadcast to the longest column
if any([numel(d_km), numel(loc_pct), numel(opts.bel_p)] ~= 1 & [numel(d_km), numel(loc_pct), numel(opts.bel_p)] ~= m)
    error('ground_path_loss_rev1:size', 'd_km, loc_pct, and bel_p must be scalars or columns of one length.');
end
d_km = d_km + zeros(m, 1);
loc_pct = loc_pct + zeros(m, 1);
opts.bel_p = opts.bel_p + zeros(m, 1);
n = m;
ae_m = 1000 * opts.k_factor * opts.re_km;
d_m = 1000 * d_km;
dz = opts.h_tx_m - h_rx_m - d_m.^2 / (2 * ae_m);                 % same geometry as fixed_victim_interference_rev1
slant_m = sqrt(d_m.^2 + dz.^2);
L_fs = reshape(fspl(slant_m(:).', 299.792458 / f_mhz), n, 1);   % fspl takes a vector of ranges
L = repmat(L_fs, 1, numel(time_pct));
floor_binds = false(size(L));
itm_used = false(n, 1);
tail = 0;
if opts.model == "itm"
    w0 = warning('off', 'itm:validity:Caution');                 % counted below instead
    restore = onCleanup(@() warning(w0));
    for k = find(d_km >= 1).'                                    % ITM's stated minimum distance is 1 km
        np = max(10, ceil(d_m(k) / 100));                        % flat profile, about 100 m spacing
        pfl = [np, d_m(k) / np, zeros(1, np + 1)];
        [A, inf] = itm_p2p_rev1(opts.h_tx_m, h_rx_m, pfl, f_mhz, time_pct, validity = "error");
        tail = tail + nnz(bitand(inf.warnings, uint32(8192)));   % 8192: a variability far in its tail
        floor_binds(k, :) = A < L_fs(k);
        L(k, :) = max(A, L_fs(k));                               % free-space floor
        itm_used(k) = true;
    end
end
clut = zeros(n, 1);
if opts.clutter
    d_eff = d_km;
    ok = d_km >= 0.25;
    if opts.short_rule == "hold"
        d_eff(~ok) = 0.25;
        ok(:) = true;
    end
    p_loc = loc_pct + zeros(n, 1);
    clut(ok) = p2108_terrestrial_rev1(f_mhz / 1000, d_eff(ok), p_loc(ok));
end
bel = zeros(n, 1);
if opts.building ~= ""
    theta = atand((h_rx_m - opts.h_tx_m) ./ d_m);                % elevation at the facade toward the receiver
    p_b = opts.bel_p + zeros(n, 1);
    for k = 1:n                                                  % bel_itu_p2109_rev1 takes one p-theta pair per element
        bel(k) = bel_itu_p2109_rev1(f_mhz, p_b(k), theta(k), opts.building);
    end
end
L = L + clut + bel;
info = struct('floor_binds', floor_binds, 'itm_used', itm_used, 'tail_cautions', tail, ...
    'clutter_dB', clut, 'building_dB', bel, 'free_space_dB', L_fs);
end

function load_deps(root, model, clutter, building)
%LOAD_DEPS Put the sibling-clone dependencies on the path; error naming the repo if one is missing.
need = {};
if model == "itm", need(end + 1, :) = {'itm_p2p_rev1', 'matlab_itm', ''}; end
if clutter, need(end + 1, :) = {'p2108_terrestrial_rev1', 'itu_p2108', 'src'}; end
if building, need(end + 1, :) = {'bel_itu_p2109_rev1', 'BEL_itu_p2109', ''}; end
for k = 1:size(need, 1)
    if isempty(which(need{k, 1}))
        folder = fullfile(root, need{k, 2}, need{k, 3});
        if ~isfolder(folder)
            error('ground_path_loss_rev1:dependency', '%s not on the path and %s not found. Clone github.com/nicklasorte/%s next to this repo.', ...
                need{k, 1}, folder, need{k, 2});
        end
        addpath(folder);
    end
end
end
