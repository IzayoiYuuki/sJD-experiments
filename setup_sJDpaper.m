function setup_sJDpaper()
%SETUP_SJDPAPER Add the paper experiments and the bundled eigensolver toolbox.

project_dir = fileparts(mfilename("fullpath"));
addpath(project_dir);
addpath(fullfile(project_dir, "deps"));
setup_ssget(project_dir);
addpath(fullfile(project_dir, "experiments"));
setup_randomized_eigensolver_toolbox(project_dir);

end
