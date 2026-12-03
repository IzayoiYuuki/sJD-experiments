function setup_sJDpaper()
%SETUP_SJDPAPER Add the paper experiments and the bundled eigensolver toolbox.

project_dir = fileparts(mfilename("fullpath"));
addpath(project_dir);
addpath(fullfile(project_dir, "deps"));
setup_ssget(project_dir);
addpath(fullfile(project_dir, "experiments"));

% Use the bundled implementations ahead of any older solver paths.
toolbox_src = fullfile(project_dir, "lib", "RandomizedEigensolverToolbox", "src");
assert(isfolder(toolbox_src), "The bundled RandomizedEigensolverToolbox is missing.");
addpath(genpath(toolbox_src), "-begin");

end
