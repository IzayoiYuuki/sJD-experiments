exp_JD_settings;

files = [dir(fullfile(data_path, "JD_results_*.mat")); ...
    dir(fullfile(data_path, "sJD_*_results_*.mat"))];
files = files(~[files.isdir] & ~endsWith(string({files.name}), "_mid.mat"));

for it_file = 1 : numel(files)
    filename = string(files(it_file).name);
    mid_path = fullfile(data_path, replace(filename, ".mat", "_mid.mat"));
    if isfile(mid_path)
        continue;
    end
    saved = load(fullfile(data_path, filename), "result");
    raw = saved.result;
    it_repeat = find(raw.t_list == median(raw.t_list), 1);

    result = rmfield(raw, {'t_list', 'X_list', 'd_list'});
    result.time = raw.t_list(it_repeat);
    result.info = raw.info(it_repeat);
    result.seed = raw.seed(it_repeat);
    result.X = raw.X_list{it_repeat};
    result.d = raw.d_list{it_repeat};
    result.trial_index = it_repeat;
    result.num_trials = numel(raw.t_list);
    result.source_file = filename;

    save(mid_path, "result", '-v7.3');
end
