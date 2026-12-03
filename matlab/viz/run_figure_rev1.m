function run_figure_rev1(file)
%RUN_FIGURE_REV1 Run a figure script in its own workspace, so it can't overwrite the caller's variables.
arguments
    file (1,1) string {mustBeFile}
end
evalc('run(file)');
end
