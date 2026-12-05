plot_settings;
take_mid;

% Define the table dimensions.
rr_method_list = ["sRR", "sHRR"];
n_matrices = numel(fileNo_list);
n_factors = numel(nex_max_factor_list);
n_s_factors = numel(s_factor_list);
n_rows = n_matrices * n_factors;
n_cols = 1 + numel(rr_method_list) * n_s_factors;

No = strings(n_rows, 1);
beta = zeros(n_rows, 1);
data = strings(n_rows, n_cols);
hit_limit = zeros(n_rows, n_cols);

for it_matrix = 1 : n_matrices
    mat_name = MatNames(fileNo_list(it_matrix));

    % Load reference eigenvalues.
    eigs_path = data_path + "MATLABeigs_results_" + mat_name + ".mat";
    assert(isfile(eigs_path))
    saved_eigs = load(eigs_path, "d", "flag");
    d_eigs = saved_eigs.d(:);
    assert(saved_eigs.flag == 0 && all(isfinite(d_eigs)))

    for it_factor = 1 : n_factors
        % Assign the matrix and beta columns.
        row = (it_matrix - 1) * n_factors + it_factor;
        factor = nex_max_factor_list(it_factor);
        No(row) = string(fileNo_list(it_matrix));
        beta(row) = factor;

        % Process BJD.
        result_path = data_path + "JD_results_" + mat_name ...
            + "_" + string(factor) + "_mid.mat";
        saved = load(result_path, "result");
        [data(row, 1), hit_limit(row, 1)] = ...
            format_result(d_eigs, saved.result);

        % Process sBJD.
        column = 1;
        for rr_method = rr_method_list
            for it_s_factor = 1 : n_s_factors
                s_factor = s_factor_list(it_s_factor);
                result_path = data_path + "sJD_blkdiag_" ...
                    + rr_method + "_results_" ...
                    + mat_name + "_" + string(factor) + "_" ...
                    + string(s_factor) + "_mid.mat";
                saved = load(result_path, "result");
                column = column + 1;
                [data(row, column), hit_limit(row, column)] = ...
                    format_result(d_eigs, saved.result);
            end
        end
    end
end

% Generate headers.
col_names = ["No", "beta", "BJD"];
for rr_method = rr_method_list
    for s_factor = s_factor_list
        col_names(end + 1) = rr_method + "_" + string(s_factor);
    end
end
col_names = [col_names, col_names(3:end) + "_limit"];

% Generate .csv file.
csv_path = fullfile(project_dir, "results", "data", "correctness_data.csv");
data_cells = arrayfun(@(k) data(:, k), 1 : n_cols, ...
    "UniformOutput", false);
limit_cells = num2cell(hit_limit, 1);
writetable(table(No, beta, data_cells{:}, limit_cells{:}, ...
    VariableNames=col_names), csv_path);

function [out_string, hit_limit] = format_result(d_ref, result)
    d_ref = sort(d_ref(:));
    d = sort(result.d(:));
    value = max(abs(d - d_ref) ./ max(1, abs(d_ref)));
    out_string = string(sprintf("%.1e", value));
    hit_limit = result.info.reason == "maximum_iteration";
end