function download_lib()
%DOWNLOAD_LIB Download the toolbox from its public GitHub repository.
lib_dir = fileparts(mfilename("fullpath"));
toolbox_dir = fullfile(lib_dir, "RandomizedEigensolverToolbox");
if isfolder(toolbox_dir)
    return;
end

download_dir = tempname(lib_dir);
mkdir(download_dir);
cleanup = onCleanup(@() rmdir(download_dir, 's'));
url = "https://github.com/IzayoiYuuki/RandomizedEigensolverToolbox/archive/HEAD.zip";
archive_path = fullfile(download_dir, "toolbox.zip");
fprintf('Downloading RandomizedEigensolverToolbox from GitHub...\n');
websave(archive_path, url, weboptions('Timeout', 120));
unzip(archive_path, download_dir);

folders = dir(fullfile(download_dir, "RandomizedEigensolverToolbox-*"));
folders = folders([folders.isdir]);
assert(isscalar(folders), 'Unexpected toolbox archive layout.');
staged_toolbox = fullfile(download_dir, "RandomizedEigensolverToolbox");
movefile(fullfile(download_dir, folders.name), staged_toolbox);

% Publish a complete toolbox; another job may have already installed it.
[ok, message] = movefile(staged_toolbox, lib_dir);
if ~ok && ~isfolder(toolbox_dir)
    error('download_lib:InstallFailed', '%s', message);
end
end
