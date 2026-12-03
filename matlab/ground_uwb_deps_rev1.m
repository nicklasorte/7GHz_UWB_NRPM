function ground_uwb_deps_rev1(root, itm, clutter, building)
%GROUND_UWB_DEPS_REV1 Put the ground-UWB dependencies on the path from sibling clones.
%   GROUND_UWB_DEPS_REV1(root, itm, clutter, building) adds
%   nicklasorte/matlab_itm (ITM), nicklasorte/itu_p2108/src (P.2108), and
%   nicklasorte/BEL_itu_p2109 (P.2109) from folders under root when their
%   functions aren't already on the path, the way aggregate_drone_mc_rev4
%   loads itu_p2108. Errors name the repo to clone if a folder is missing.
arguments
    root (1,1) string
    itm (1,1) logical
    clutter (1,1) logical
    building (1,1) logical
end
need = {};
if itm, need(end + 1, :) = {'itm_p2p_rev1', 'matlab_itm', ''}; end
if clutter, need(end + 1, :) = {'p2108_terrestrial_rev1', 'itu_p2108', 'src'}; end
if building, need(end + 1, :) = {'bel_itu_p2109_rev1', 'BEL_itu_p2109', ''}; end
for k = 1:size(need, 1)
    if isempty(which(need{k, 1}))
        folder = fullfile(root, need{k, 2}, need{k, 3});
        if ~isfolder(folder)
            error('ground_uwb_deps_rev1:missing', '%s not on the path and %s not found. Clone github.com/nicklasorte/%s next to this repo.', ...
                need{k, 1}, folder, need{k, 2});
        end
        addpath(folder);
    end
end
end
