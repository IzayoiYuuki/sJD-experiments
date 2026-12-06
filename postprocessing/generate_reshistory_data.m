plot_settings;
take_mid;

% Define methods and output dimensions.
rr_method_list = ["sRR", "sHRR"];
corr_mode_list = ["blkdiag", "coupled"];
column_names = ["iteration", "BJD", ...
    "blkdiag_sRR", "blkdiag_sHRR", ...
    "coupled_sRR", "coupled_sHRR"];
max_iterations = 150;

for fileNo = fileNo_list
    mat_name = MatNames(fileNo);

    for nex_max_factor = nex_max_factor_list
        % Load BJD once for all sketch dimensions.
        saved = load(data_path + "JD_results_" + mat_name ...
            + "_" + string(nex_max_factor) + "_mid.mat", "result");
        bjd_history = saved.result.info.res_hist(:);

        for s_factor = s_factor_list
            histories = {bjd_history};

            % Load all four sketched variants.
            for corr_mode = corr_mode_list
                for rr_method = rr_method_list
                    saved = load(data_path + "sJD_" + corr_mode ...
                        + "_" + rr_method + "_results_" + mat_name ...
                        + "_" + string(nex_max_factor) + "_" ...
                        + string(s_factor) + "_mid.mat", "result");
                    histories{end + 1} = ...
                        saved.result.info.res_hist(:);
                end
            end

            % Pad histories so every CSV column has the same number of rows.
            n_rows = min(max_iterations, ...
                max(cellfun(@numel, histories)));
            iteration = (1 : n_rows)';
            values = nan(n_rows, numel(histories));
            for it_method = 1 : numel(histories)
                history = histories{it_method};
                n_values = min(n_rows, numel(history));
                values(1 : n_values, it_method) = history(1 : n_values);
            end

            table_data = table(iteration, values, ...
                VariableNames=["iteration", "unused"]);
            table_data = splitvars(table_data, "unused", ...
                NewVariableNames=column_names(2 : end));
            csv_path = fullfile(data_path, ...
                mat_name + "_beta_" + string(nex_max_factor) ...
                + "_nu_" + string(s_factor) + ".csv");
            writetable(table_data, csv_path);
        end
    end
end
