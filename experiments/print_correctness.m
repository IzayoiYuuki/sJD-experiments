exp_JD_settings;
take_mid;
% Read the single-trial files created by take_mid.

corr_mode_list = ["blkdiag"];
rr_method_list = ["sRR", "sHRR"];

caption_name = "Maximum relative eigenvalue errors " ...
    + "\(\mathrm{err}_{\mathrm{nev}}\) of BJD and sBJD." ...
    + " Italic entries indicate that the maximum iteration limit was reached.";
label_name = "JD_vs_MATLABeigs";
num_methods = 1 + numel(corr_mode_list) * numel(rr_method_list);
num_factors = numel(nex_max_factor_list);
num_s_factors = numel(s_factor_list);
method_names = strings(1, num_methods);
method_names(1) = "BJD";
error_list = nan(numel(fileNo_list), num_methods, num_factors, num_s_factors);
maxiter_list = false(size(error_list));

for it_corr = 1 : numel(corr_mode_list)
    for it_rr = 1 : numel(rr_method_list)
        it_method = 1 + (it_corr - 1) * numel(rr_method_list) + it_rr;
        method_names(it_method) = "sBJD-" + corr_mode_list(it_corr) ...
            + " (" + rr_method_list(it_rr) + ")";
    end
end

for it_matrix = 1 : numel(fileNo_list)
    mat_name = MatNames(fileNo_list(it_matrix));
    eigs_path = data_path + "MATLABeigs_results_" + mat_name + ".mat";
    if ~isfile(eigs_path)
        continue;
    end
    saved_eigs = load(eigs_path, "d", "flag");
    d_eigs = saved_eigs.d(:);
    if saved_eigs.flag ~= 0 || any(~isfinite(d_eigs))
        continue;
    end

    for it_nex_max_factor = 1 : num_factors
        nex_max_factor = nex_max_factor_list(it_nex_max_factor);
        result_path = data_path + "JD_results_" + mat_name ...
            + "_" + string(nex_max_factor) + "_mid.mat";
        saved = load(result_path, "result");
        d = saved.result.d;
        error_list(it_matrix, 1, it_nex_max_factor, 1) = ...
            compare_evs(d_eigs, d);
        maxiter_list(it_matrix, 1, it_nex_max_factor, 1) = ...
            saved.result.info.reason == "maximum_iteration";

        for it_corr = 1 : numel(corr_mode_list)
            corr_mode = corr_mode_list(it_corr);
            for it_rr = 1 : numel(rr_method_list)
                rr_method = rr_method_list(it_rr);
                it_method = 1 + (it_corr - 1) * numel(rr_method_list) + it_rr;
                for it_s_factor = 1 : num_s_factors
                    s_factor = s_factor_list(it_s_factor);
                    result_path = data_path ...
                        + "sJD_" + corr_mode + "_" + rr_method ...
                        + "_results_" + mat_name ...
                        + "_" + string(nex_max_factor) ...
                        + "_" + string(s_factor) + "_mid.mat";
                    saved = load(result_path, "result");
                    d = saved.result.d;
                    error_list(it_matrix, it_method, it_nex_max_factor, it_s_factor) = ...
                        compare_evs(d_eigs, d);
                    maxiter_list(it_matrix, it_method, it_nex_max_factor, it_s_factor) = ...
                        saved.result.info.reason == "maximum_iteration";
                end
            end
        end
    end
end

fprintf("\\begin{table}[tbhp]\n");
fprintf("\\centering\n");
fprintf("\\caption{%s}\n", caption_name);
fprintf("\\resizebox{\\textwidth}{!}{%%\n");
fprintf("\\begin{tabular}{ll%s}\n", repmat('r', 1, num_factors * num_s_factors));
fprintf("\\toprule\n");
fprintf("\\multirow{2}{*}{No.} & \\multirow{2}{*}{method}");
for it_nex_max_factor = 1 : num_factors
    fprintf(" & \\multicolumn{%d}{c}{$\\beta = %g$}", ...
        num_s_factors, nex_max_factor_list(it_nex_max_factor));
end
fprintf(" %s\n", "\\");

for it_nex_max_factor = 1 : num_factors
    first_column = 3 + num_s_factors * (it_nex_max_factor - 1);
    fprintf("\\cmidrule(lr){%d-%d}", first_column, first_column + num_s_factors - 1);
end
fprintf("\n & ");
for it_nex_max_factor = 1 : num_factors
    for it_s_factor = 1 : num_s_factors
        fprintf(" & $\\nu = %g$", s_factor_list(it_s_factor));
    end
end
fprintf(" %s\n", "\\");
fprintf("\\midrule\n");

for it_matrix = 1 : numel(fileNo_list)
    for it_method = 1 : num_methods
        if it_method == 1
            fprintf("\\multirow{%d}{*}{%s}", num_methods, string(fileNo_list(it_matrix)));
        end
        fprintf(" & %s", replace(method_names(it_method), "_", "\_"));
        for it_nex_max_factor = 1 : num_factors
            if it_method == 1
                value = error_list(it_matrix, it_method, it_nex_max_factor, 1);
                if isnan(value)
                    fprintf(" & \\multicolumn{%d}{c}{-}", num_s_factors);
                elseif maxiter_list(it_matrix, it_method, it_nex_max_factor, 1)
                    fprintf(" & \\multicolumn{%d}{c}{\\textit{%.1e}}", num_s_factors, value);
                else
                    fprintf(" & \\multicolumn{%d}{c}{%.1e}", num_s_factors, value);
                end
                continue;
            end
            for it_s_factor = 1 : num_s_factors
                value = error_list(it_matrix, it_method, it_nex_max_factor, it_s_factor);
                if isnan(value)
                    fprintf(" & -");
                elseif maxiter_list(it_matrix, it_method, it_nex_max_factor, it_s_factor)
                    fprintf(" & \\textit{%.1e}", value);
                else
                    fprintf(" & %.1e", value);
                end
            end
        end
        fprintf(" %s\n", "\\");
    end
    if it_matrix < numel(fileNo_list)
        fprintf("\\midrule\n");
    end
end

fprintf("\\bottomrule\n");
fprintf("\\end{tabular}\n");
fprintf("}\n");
fprintf("\\label{tab:%s}\n", label_name);
fprintf("\\end{table}\n\n");

function err = compare_evs(d_ref, d)

d_ref = sort(d_ref(:));
d = sort(d(:));

err = max(abs(d - d_ref) ./ max(1, abs(d_ref)));

end
