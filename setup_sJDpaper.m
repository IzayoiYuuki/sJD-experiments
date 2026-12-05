function setup_sJDpaper()
%SETUP_SJDPAPER Add the paper experiments and the bundled eigensolver toolbox.

project_dir = fileparts(mfilename("fullpath"));
addpath(project_dir);

% Add experiments to MATLAB path.
addpath(fullfile(project_dir, "experiments"));
addpath(fullfile(project_dir, "postprocessing"));

% Install dependecies, if necessary.
addpath(fullfile(project_dir, "deps"));
setup_ssget(project_dir);
setup_randomized_eigensolver_toolbox(project_dir);

% Create results directory, if necessary.
result_dirs = fullfile(project_dir, "results", ["data", "figures"]);
for result_dir = result_dirs
    if ~isfolder(result_dir)
        mkdir(result_dir);
    end
end

end
