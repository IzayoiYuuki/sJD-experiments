function setup_ssget(project_dir)
%SETUP_SSGET Install SSGET in deps and add it to the MATLAB path.

if isempty(which("ssget"))
    ssget_dir = fullfile(project_dir, "deps", "ssget");
    if isfile(fullfile(ssget_dir, "ssget.m"))
        addpath(ssget_dir);
        return;
    end
    deps_dir = fullfile(project_dir, "deps");
    if ~isfolder(deps_dir)
        mkdir(deps_dir);
    end
    archive = fullfile(deps_dir, "ssget.tar.gz");
    temp_dir = tempname(deps_dir);
    mkdir(temp_dir);
    cleanup = onCleanup(@() delete_ssget_files(temp_dir, archive));
    websave(archive, "http://sparse.tamu.edu/files/ssget.tar.gz");
    untar(archive, temp_dir);
    movefile(fullfile(temp_dir, "ssget"), ssget_dir);
    addpath(ssget_dir);
end
end

function delete_ssget_files(temp_dir, archive)
if isfolder(temp_dir)
    rmdir(temp_dir, "s");
end
if isfile(archive)
    delete(archive);
end
end
