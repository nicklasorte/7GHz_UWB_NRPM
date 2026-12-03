function [c, p, res, out_dir] = tg_setup_rev1()
%TG_SETUP_REV1 Shared setup for the terrestrial UWB figures tg01-tg10: colors, parameters, folders.
here = fileparts(mfilename('fullpath'));
addpath(fullfile(here, '..'));
c = viz_colors_rev1();
p = uwb_fs_fss_params_rev1();
res = fullfile(here, '..', '..', 'docs', 'dow_results', 'ground_fig');
out_dir = string(fullfile(here, '..', '..', 'docs', 'figures', 'ground'));
if ~isfolder(out_dir), mkdir(out_dir); end
end
