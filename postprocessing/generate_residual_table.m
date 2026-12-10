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

residuals = NaN(n_rows, 2 + 2 * n_methods);

row = 0;
for fileNo = fileNo_list(:).'
    mat_name = MatNames(fileNo);

    for factor = nex_max_factor_list(:).'
        suffix = mat_name + "_" + string(factor);
        saved = load(data_path + "JD_results_" + suffix + "_mid.mat", "result");
        residual_values = [saved.result.info.final_res, ...
            double(saved.result.info.reason == "maximum_iteration")];

        for rr_method = rr_method_list
            for s_factor = s_factor_list(:).'
                saved = load(data_path + "sJD_" + corr_mode + "_" ...
                    + rr_method + "_results_" + suffix + "_" ...
                    + string(s_factor) + "_mid.mat", "result");
                residual_values = [residual_values, ...
                    saved.result.info.final_res, ...
                    double(saved.result.info.reason == "maximum_iteration")];
            end
        end

        row = row + 1;
        residuals(row, :) = [fileNo, factor, residual_values(1:2:end), ...
            residual_values(2:2:end)];
    end
end

column_names = ["No", "beta", method_names, method_names + "_limit"];
csv_path = fullfile(project_dir, "results", "data", "residual_data.csv");
row_format = ['%d,%d', repmat(',%.17e', 1, n_methods), ...
    repmat(',%d', 1, n_methods), '\n'];
write_csv(csv_path, column_names, residuals, row_format);

function write_csv(csv_path, column_names, data, row_format)
    [fid, msg] = fopen(csv_path, "w");
    assert(fid ~= -1, "Cannot open CSV: %s", msg);
    close_file = onCleanup(@() fclose(fid));
    fprintf(fid, "%s\n", strjoin(column_names, ","));
    fprintf(fid, row_format, data.');
end
