plot_settings;
take_mid;

corr_mode_list = ["blkdiag"];
rr_method_list = ["sRR", "sHRR"];

n_matrices = numel(fileNo_list);
n_factors = numel(nex_max_factor_list);
n_s_factors = numel(s_factor_list);
n_rows = n_matrices * (1 + numel(rr_method_list) * n_s_factors);

No = zeros(n_rows, 1);
method = strings(n_rows, 1);
nu = NaN(n_rows, 1);

% Per beta: iterations, runtime, speedup, residual, iteration-limit flag.
data = NaN(n_rows, 5 * n_factors);

row = 0;
for it_matrix = 1 : n_matrices
    fileNo = fileNo_list(it_matrix);
    mat_name = MatNames(fileNo);
    baseline_time = zeros(1, n_factors);

    % Process BJD.
    row = row + 1;
    No(row) = fileNo;
    method(row) = "BJD";

    for it_factor = 1 : n_factors
        factor = nex_max_factor_list(it_factor);
        path = data_path + "JD_results_" + mat_name ...
            + "_" + string(factor) + "_mid.mat";
        saved = load(path, "result");

        baseline_time(it_factor) = saved.result.time;
        columns = (it_factor - 1) * 5 + (1 : 5);

        data(row, columns) = performance_values( ...
            saved.result, baseline_time(it_factor));
    end

    % Process sBJD.
    for rr_method = rr_method_list
        for it_s_factor = 1 : n_s_factors
            s_factor = s_factor_list(it_s_factor);
            row = row + 1;

            No(row) = fileNo;
            method(row) = rr_method;
            nu(row) = s_factor;

            for it_factor = 1 : n_factors
                factor = nex_max_factor_list(it_factor);
                path = data_path + "sJD_" + corr_mode_list(1) ...
                    + "_" + rr_method + "_results_" ...
                    + mat_name + "_" + string(factor) + "_" ...
                    + string(s_factor) + "_mid.mat";
                saved = load(path, "result");

                columns = (it_factor - 1) * 5 + (1 : 5);
                data(row, columns) = performance_values( ...
                    saved.result, baseline_time(it_factor));
            end
        end
    end
end

% Generate column names.
column_names = ["No", "method", "nu"];
for it_factor = 1 : n_factors
    suffix = "_" + string(nex_max_factor_list(it_factor));
    column_names = [column_names, ...
        ["iter", "time", "speedup", "relres", "limit"] + suffix];
end

% Generate .csv file.
csv_path = fullfile(project_dir, "results", "data", ...
    "performance_data.csv");
write_performance_csv(csv_path, column_names, No, method, nu, data);

function values = performance_values(result, baseline_time)
    values = [result.info.iter, result.time, ...
        baseline_time / result.time, ...
        result.info.final_res, ...
        double(result.info.reason == "maximum_iteration")];
end

function write_performance_csv(csv_path, column_names, No, method, nu, data)
    [fid, msg] = fopen(csv_path, "w");
    assert(fid ~= -1, "Cannot open CSV: %s", msg);
    close_file = onCleanup(@() fclose(fid));
    fprintf(fid, "%s\n", strjoin(column_names, ","));

    for k = 1 : numel(No)
        fprintf(fid, "%d,%s,%.17e", No(k), method(k), nu(k));
        fprintf(fid, ",%d,%.17e,%.17e,%.17e,%d", data(k, :));
        fprintf(fid, "\n");
    end

end