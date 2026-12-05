project_dir = fileparts(fileparts(mfilename("fullpath")));
addpath(project_dir);
setup_sJDpaper;
addpath(fullfile(project_dir, "experiments"));
exp_JD_settings;

fileNo_list = 1 : length(MatNames);
nex_max_factor_list = [3, 4, 5];
s_factor_list = [4, 8, 16];
