plot_settings;
take_mid;

% Define methods and timing components.
method_names = ["BJD", "sRR", "sHRR"];
timing_names = ["correction", "orth", "rr", "basis", "residual", "other"];
rr_method_list = method_names(2 : end);
n_matrices = numel(fileNo_list);

for nex_max_factor = nex_max_factor_list
    for s_factor = s_factor_list
        % Preallocate one row per matrix.
        matrix_index = (1 : n_matrices)';
        Matrix = MatNames(fileNo_list);
        Matrix = Matrix(:);
        timings = zeros(n_matrices, numel(method_names) * ...
            numel(timing_names));

        for it_matrix = 1 : n_matrices
            mat_name = MatNames(fileNo_list(it_matrix));

            % Load BJD and both sketched methods.
            saved = load(data_path + "JD_results_" + mat_name ...
                + "_" + string(nex_max_factor) + "_mid.mat", "result");
            results = {saved.result};
            for rr_method = rr_method_list
                saved = load(data_path + "sJD_blkdiag_" + rr_method ...
                    + "_results_" + mat_name + "_" ...
                    + string(nex_max_factor) + "_" ...
                    + string(s_factor) + "_mid.mat", "result");
                results{end + 1} = saved.result;
            end

            baseline = results{1}.info.t_total;
            for it_method = 1 : numel(results)
                info = results{it_method}.info;
                parts = [info.t_correction, info.t_orth, info.t_rr, ...
                    info.t_post_update, info.t_residual];
                parts(end + 1) = info.t_total - sum(parts);
                columns = (it_method - 1) * numel(timing_names) ...
                    + (1 : numel(timing_names));
                timings(it_matrix, columns) = parts / baseline;
            end
        end

        % Build column names and write the CSV file.
        column_names = ["matrix_index", "matrix"];
        for method = method_names
            column_names = [column_names, method + "_" + timing_names];
        end
        timing_cells = arrayfun(@(k) timings(:, k), ...
            1 : size(timings, 2), "UniformOutput", false);
        csv_path = fullfile(data_path, "timings_beta_" ...
            + string(nex_max_factor) + "_nu_" + string(s_factor) + ".csv");
        writetable(table(matrix_index, Matrix, timing_cells{:}, ...
            VariableNames=column_names), csv_path);
    end
end
