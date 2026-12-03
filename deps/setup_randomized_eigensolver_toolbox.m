function setup_randomized_eigensolver_toolbox(project_dir)
%SETUP_RANDOMIZED_EIGENSOLVER_TOOLBOX Install the eigensolver toolbox if needed.

toolbox_dir = fullfile(project_dir, "deps", "rest");
if ~isfolder(toolbox_dir)
    archive = fullfile(project_dir, "deps", "RandomizedEigensolverToolbox.zip");
    cleanup_archive = onCleanup(@() delete_toolbox_archive(archive));
    if ~isfile(archive)
        websave(archive, ...
            "https://github.com/IzayoiYuuki/RandomizedEigensolverToolbox/archive/HEAD.zip");
    end
    mkdir(toolbox_dir);
    unzip(archive, toolbox_dir);
    folders = dir(toolbox_dir);
    folders = folders([folders.isdir] & ~ismember({folders.name}, [".", ".."]));
    assert(isscalar(folders), "Unexpected toolbox archive layout.");
    archive_root = fullfile(folders.folder, folders.name);
    entries = dir(archive_root);
    entries = entries(~ismember({entries.name}, [".", ".."]));
    for entry = entries'
        movefile(fullfile(entry.folder, entry.name), toolbox_dir);
    end
    rmdir(archive_root);
end

addpath(genpath(fullfile(toolbox_dir, "src")), "-begin");
required_functions = ["JD", "sJD_blkdiag", "sJD_coupled"];
assert(all(arrayfun(@(name) isfile(fullfile(toolbox_dir, "src", "JD", name + ".m")), ...
    required_functions)), ...
    "The toolbox in deps is missing required functions.");
end

function delete_toolbox_archive(archive)
if isfile(archive)
    delete(archive);
end
end
