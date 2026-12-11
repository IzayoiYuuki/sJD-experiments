exp_JD_settings;

delete(gcp('nocreate'));
parpool('threads', num_workers);
maxNumCompThreads(num_workers);

for nex_max_factor = nex_max_factor_list
    myopts = opts;
    myopts.nex_max_factor = nex_max_factor;
    fprintf("nex_max_factor: %d\n", nex_max_factor);

    for fileNo = fileNo_list
        mat_name = MatNames(fileNo);
        fprintf("\nMatrix: %s\n", mat_name);

        [A, ~] = loadmatrix(MatrixIds(fileNo));

        N = size(A, 1);
        nev = nev_func(N);
        nex = nex_func(N, nev);
        fprintf("N: %d, nev: %d, nex: %d\n", N, nev, nex);

        result = struct();
        result.mat_name = mat_name;
        result.n = N;
        result.nev = nev;
        result.nex = nex;
        result.nex_max_factor = nex_max_factor;
        result.opts = myopts;
        result.seed = seed_list;
        result.t_list = zeros(1, num_repeat);
        result.X_list = cell(1, num_repeat);
        result.d_list = cell(1, num_repeat);
        for it_repeat = 1 : num_repeat
            % initial guess
            rng(seed_list(it_repeat), 'twister');
            X = randn(N, nex);

            % standard method
            [X, d, info] = JD(A, X, nev, myopts);
            result.t_list(it_repeat) = info.t_total;
            result.info(it_repeat) = info;
            result.X_list{it_repeat} = X;
            result.d_list{it_repeat} = d;

            fprintf("JD, run %d/%d\n", it_repeat, num_repeat);
            fprintf("  time: %.1e\n", result.t_list(it_repeat));
            fprintf("  reason: %s\n", info.reason);
            fprintf("  iteration number: %d\n", info.iter);
            fprintf("  restart number: %d\n", info.num_restart);
            fprintf("  relative residual: %.1e\n", info.final_res);
        end
        save(data_path + "JD_results" ...
            + "_" + mat_name ...
            + "_" + string(nex_max_factor) ...
            + ".mat", "result", '-v7.3');
    end
end
