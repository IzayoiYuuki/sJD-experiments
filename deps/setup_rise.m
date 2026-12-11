function setup_rise(project_dir)
%SETUP_RANDOMIZED_EIGENSOLVER_TOOLBOX Install the eigensolver toolbox if needed.

deps_dir = fullfile(project_dir, "deps");
toolbox_dir = fullfile(deps_dir, "rest");

if ~valid_installation(toolbox_dir)

    % Create a temporary installation directory.
    temp_dir = tempname(deps_dir);
    [status, msg] = mkdir(temp_dir);
    assert(status, "%s", msg);

    cleanup = onCleanup(@() remove_temp_dir(temp_dir));

    % Download and extract the toolbox.
    archive = fullfile(temp_dir, "RandomizedEigensolverToolbox.zip");
    websave(archive, ...
        "https://github.com/IzayoiYuuki/RandomizedEigensolverToolbox/archive/HEAD.zip");

    unzip(archive, temp_dir);

    folders = dir(temp_dir);
    folders = folders([folders.isdir] & ...
        ~ismember({folders.name}, [".", ".."]));
    assert(isscalar(folders), ...
        "Unexpected toolbox archive layout.");

    % Valide installation and move to correct location.
    archive_root = fullfile(folders.folder, folders.name);
    assert(valid_installation(archive_root), ...
        "The downloaded toolbox is missing required functions.");
    if isfolder(toolbox_dir)
        [status, msg] = rmdir(toolbox_dir, 's');
        assert(status, "%s", msg);
    end
    [status, msg] = movefile(archive_root, toolbox_dir);
    assert(status, "%s", msg);
end

assert(valid_installation(toolbox_dir), ...
    "The toolbox in deps is missing required functions.");

addpath(genpath(fullfile(toolbox_dir, "src")), "-begin");

end

function valid = valid_installation(toolbox_dir)

required_functions = ["JD", "sJD_blkdiag", "sJD_coupled"];

valid = all(arrayfun(@(name) ...
    isfile(fullfile(toolbox_dir, "src", "JD", name + ".m")), ...
    required_functions));

end

function remove_temp_dir(temp_dir)

if isfolder(temp_dir)
    rmdir(temp_dir, 's');
end

end