plot_settings;
take_mid;

corr_mode = "blkdiag";
rr_method_list = ["sRR", "sHRR"];

method_names = "BJD";
for rr_method = rr_method_list
    method_names = [method_names, rr_method + "_" + string(s_factor_list(:).')];
end
n_methods = numel(method_names);
n_rows = numel(fileNo_list) * numel(nex_max_factor_list);

performance = NaN(n_rows, 2 + 4 * n_methods);

row = 0;
for fileNo = fileNo_list(:).'
    mat_name = MatNames(fileNo);

    for factor = nex_max_factor_list(:).'
        suffix = mat_name + "_" + string(factor);
        saved = load(data_path + "JD_results_" + suffix + "_mid.mat", "result");
        baseline_time = saved.result.time;
        values = performance_values(saved.result, baseline_time);

        for rr_method = rr_method_list
            for s_factor = s_factor_list(:).'
                saved = load(data_path + "sJD_" + corr_mode + "_" ...
                    + rr_method + "_results_" + suffix + "_" ...
                    + string(s_factor) + "_mid.mat", "result");
                values = [values, performance_values(saved.result, baseline_time)];
            end
        end

        row = row + 1;
        performance(row, :) = [fileNo, factor, values];
    end
end

performance_fields = ["_iter"; "_time"; "_speedup"; "_limit"];
column_names = ["No", "beta", ...
    reshape(method_names + performance_fields, 1, [])];
csv_path = fullfile(project_dir, "results", "data", "performance_data.csv");
row_format = ['%d,%d', repmat(',%d,%.17e,%.17e,%d', 1, n_methods), '\n'];
write_csv(csv_path, column_names, performance, row_format);

function values = performance_values(result, baseline_time)
    values = [result.info.iter, result.time, baseline_time / result.time, ...
        double(result.info.reason == "maximum_iteration")];
end

function write_csv(csv_path, column_names, data, row_format)
    [fid, msg] = fopen(csv_path, "w");
    assert(fid ~= -1, "Cannot open CSV: %s", msg);
    close_file = onCleanup(@() fclose(fid));
    fprintf(fid, "%s\n", strjoin(column_names, ","));
    fprintf(fid, row_format, data.');
end
