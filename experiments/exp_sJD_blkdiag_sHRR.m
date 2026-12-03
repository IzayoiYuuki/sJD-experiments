exp_JD_settings;

delete(gcp('nocreate'));
parpool('threads', num_workers);
maxNumCompThreads(num_workers);

for s_factor = flip(s_factor_list)
    for nex_max_factor = nex_max_factor_list
        myopts = opts;
        myopts.nex_max_factor = nex_max_factor;
        myopts.s_factor = s_factor;
        myopts.alpha = alpha;
        myopts.rr_method = "sHRR";
        fprintf("nex_max_factor: %d, s_factor: %d, alpha: %.1e\n", ...
            nex_max_factor, s_factor, alpha);

        for fileNo = fileNo_list
            mat_name = MatNames(fileNo);
            fprintf("\nMatrix: %s\n", mat_name);

            [A, ~] = readmatrix(MatrixIds(fileNo));

            N = size(A, 1);
            nev = nev_func(N);
            nex = nex_func(N, nev);
            s = s_factor * (myopts.nex_max_factor * nex + 2);
            fprintf("N: %d, nev: %d, nex: %d, s: %d\n", N, nev, nex, s);

            result = struct();
            result.mat_name = mat_name;
            result.n = N;
            result.nev = nev;
            result.nex = nex;
            result.nex_max_factor = nex_max_factor;
            result.s_factor = s_factor;
            result.alpha = alpha;
            result.s = s;
            result.opts = myopts;
            result.seed = seed_list;
            result.t_list = zeros(1, num_repeat);
            result.X_list = cell(1, num_repeat);
            result.d_list = cell(1, num_repeat);
            for it_repeat = 1 : num_repeat
                % initial guess
                rng(seed_list(it_repeat), 'twister');
                X = randn(N, nex);
                solver_rng = rng;

                % sJD-blkdiag (sHRR)
                rng(solver_rng);
                [X, d, info] = sJD_blkdiag(A, X, nev, myopts);
                result.t_list(it_repeat) = info.t_total;
                result.info(it_repeat) = info;
                result.X_list{it_repeat} = X;
                result.d_list{it_repeat} = d;

                fprintf("sJD-blkdiag (sHRR), run %d/%d\n", it_repeat, num_repeat);
                fprintf("  time: %.1e\n", result.t_list(it_repeat));
                fprintf("  reason: %s\n", info.reason);
                fprintf("  iteration number: %d\n", info.iter);
                fprintf("  restart number: %d\n", info.num_restart);
                fprintf("  relative residual: %.1e\n", info.final_res);
            end
            save(data_path + "sJD_blkdiag_sHRR_results" ...
                + "_" + mat_name ...
                + "_" + string(nex_max_factor) ...
                + "_" + string(s_factor) ...
                + ".mat", "result", '-v7.3');
        end
    end
end
