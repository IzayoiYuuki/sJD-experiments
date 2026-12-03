clear;
close all;

% Resolve paths from this project, independently of the current directory.
project_dir = fileparts(fileparts(mfilename("fullpath")));
addpath(project_dir);
setup_sJDpaper;

data_path = string(fullfile(project_dir, "results", "data")) + filesep;
figure_dir = fullfile(project_dir, "results", "figures");
if ~isfolder(data_path)
    mkdir(data_path);
end
if ~isfolder(figure_dir)
    mkdir(figure_dir);
end
figure_prefix = string(fullfile(figure_dir, "JD"));

MatNames = ["Si5H12";       % 19,896
    "SiO";                 % 33,401
    "mario001";            % 38,434
    "c-65";                % 48,066
    "Andrews";             % 60,000
    "Ga3As3H12";           % 61,349
    "finan512";            % 74,752
    "Si34H36";             % 97,569
    "Ga10As10H30";         % 113,081
    "SiO2"];               % 155,331
FileNames = fullfile(string(project_dir), "matrices", MatNames + ".mat");

if ispc || ismac
    fileNo_list = 1;
elseif isunix
    fileNo_list = 1 : length(MatNames);
end

if ispc || ismac
    nex_max_factor_list = [3];
elseif isunix
    nex_max_factor_list = [3, 4, 5];
end

opts = struct();
opts.tol = 1e-10;
opts.maxiter = 1000;

nev_func = @(n) 100;
nex_func = @(n, nev) min(n, ceil(1.5 * nev));

if ispc || ismac
    s_factor_list = 8;
else
    s_factor_list = [4, 8, 16];
end

alpha = 1.0;

if ispc || ismac
    num_repeat = 1;
elseif isunix
    num_repeat = 3;
end

seed_list = 0 : (num_repeat - 1);

if ispc || ismac
    num_workers = 8;
elseif isunix
    num_workers = 16;
end
