exp_JD_settings;
take_mid;
% Read the single-trial files created by take_mid.

corr_mode_list = ["blkdiag"];
rr_method_list = ["sRR", "sHRR"];

caption_name = "Runtime (in seconds), iterations and relative residual " ...
    + "of JD and different variants of sJD.";
label_name = "JD";
result_list = struct('method_name', {}, 'iter', {}, 'final_res', {}, ...
    'time', {}, 'reason', {});
result_all = {};

for s_factor = s_factor_list
    it_matrix = 0;
    for fileNo = fileNo_list
        it_matrix = it_matrix + 1;
        mat_name = MatNames(fileNo);

        for it_nex_max_factor = 1 : length(nex_max_factor_list)
            nex_max_factor = nex_max_factor_list(it_nex_max_factor);
            saved = load(data_path + "JD_results_" + mat_name ...
                + "_" + string(nex_max_factor) + "_mid.mat", "result");
            info = saved.result.info;
            result_list(it_matrix, 1, it_nex_max_factor) = struct('method_name', "BJD", ...
                'iter', info.iter, 'final_res', info.final_res, ...
                'time', saved.result.time, 'reason', info.reason);

            for it_corr = 1 : numel(corr_mode_list)
                corr_mode = corr_mode_list(it_corr);
                for it_rr = 1 : numel(rr_method_list)
                    rr_method = rr_method_list(it_rr);
                    saved = load(data_path ...
                        + "sJD" ...
                        + "_" + corr_mode ...
                        + "_" + rr_method ...
                        + "_results" ...
                        + "_" + mat_name ...
                        + "_" + string(nex_max_factor) ...
                        + "_" + string(s_factor) ...
                        + "_mid.mat", "result");
                    info = saved.result.info;

                    it_method = 1 + (it_corr - 1) * numel(rr_method_list) + it_rr;
                    result_list(it_matrix, it_method, it_nex_max_factor) = struct( ...
                        'method_name', "sBJD-" + corr_mode + " (" + rr_method + ")", ...
                        'iter', info.iter, ...
                        'final_res', info.final_res, ...
                        'time', saved.result.time, ...
                        'reason', info.reason);
                end
            end
        end
    end

    result_all{end + 1} = result_list;
end

result_list = cat(4, result_all{:});
row_labels = string(fileNo_list);
headers = ["No.", "method", "time", "iter", "relres", "save"];

% Each sideways page contains up to five matrices under the same table number.

num_methods = size(result_list, 2);
num_factors = numel(nex_max_factor_list);
num_s_factors = numel(s_factor_list);
num_rows = 1 + (num_methods - 1) * num_s_factors;
fprintf("%% Requires \\usepackage{graphicx,caption,booktabs,multirow,lscape}.\n");
fprintf("\\begingroup\n");
fprintf("\\begin{landscape}\n");
fprintf("\\linespread{1}\\selectfont\n");
fprintf("\\renewcommand{\\arraystretch}{1}\n");
fprintf("\\setkeys{Gin}{keepaspectratio}\n");

for first_matrix = 1 : 5 : size(result_list, 1)
    last_matrix = min(first_matrix + 4, size(result_list, 1));
    fprintf("\\begin{table}[p]\n");
    fprintf("\\centering\n");
    if first_matrix > 1
        fprintf("\\ContinuedFloat\n");
    end
    % Measure the caption to fit the table into the remaining page height.
    fprintf("\\setbox0=\\vbox{%%\n");
    if first_matrix == 1
        fprintf("\\caption{%s Italics indicate that the maximum iteration limit was reached.}\\label{tab:%s}\n", ...
            caption_name, label_name);
    else
        fprintf("\\caption[]{(continued) %s Italics indicate that the maximum iteration limit was reached.}\n", ...
            caption_name);
    end
    fprintf("}\n\\copy0\n");
    fprintf("\\resizebox*{\\linewidth}{\\dimexpr\\textheight-\\ht0-\\dp0-2pt\\relax}{%%\n");
    fprintf("\\begin{tabular}{@{}llc%s@{}}\n", repmat('rrrr', 1, num_factors));
    fprintf("\\toprule\n");
    fprintf("\\multirow{2}{*}{%s} & \\multirow{2}{*}{%s} & \\multirow{2}{*}{$\\nu$}", ...
        headers(1), headers(2));
    for it_factor = 1 : num_factors
        fprintf(" & \\multicolumn{4}{c}{$\\beta = %g$}", nex_max_factor_list(it_factor));
    end
    fprintf(" %s\n", "\\");

    for it_factor = 1 : num_factors
        first_column = 4 + 4 * (it_factor - 1);
        fprintf("\\cmidrule(lr){%d-%d}", first_column, first_column + 3);
    end
    fprintf("\n & & ");
    for it_factor = 1 : num_factors
        fprintf(" & %s & %s & %s & %s", headers(3), headers(4), headers(5), headers(6));
    end
    fprintf(" %s\n", "\\");
    fprintf("\\midrule\n");

    for it_matrix = first_matrix : last_matrix
        for it_method = 1 : num_methods
            method_num_s_factors = num_s_factors;
            if it_method == 1
                method_num_s_factors = 1;
            end
            for it_s_factor = 1 : method_num_s_factors
                if it_method == 1
                    fprintf("\\multirow{%d}{*}{%s}", num_rows, ...
                        replace(row_labels(it_matrix), "_", "\_"));
                end
                if it_s_factor == 1
                    method_name = replace( ...
                        result_list(it_matrix, it_method, 1, 1).method_name, "_", "\_");
                    fprintf(" & \\multirow{%d}{*}{%s}", method_num_s_factors, method_name);
                else
                    fprintf(" & ");
                end
                if it_method == 1
                    fprintf(" & --");
                else
                    fprintf(" & \\multicolumn{1}{|c}{%g}", s_factor_list(it_s_factor));
                end
                for it_factor = 1 : num_factors
                    result = result_list(it_matrix, it_method, it_factor, it_s_factor);
                    value_format = " & %.1e & %g & %.1e";
                    save_format = " & %.0f\\%%";
                    if result.reason == "maximum_iteration"
                        value_format = " & \\textit{%.1e} & \\textit{%g} & \\textit{%.1e}";
                        save_format = " & \\textit{%.0f\\%%}";
                    end
                    fprintf(value_format, ...
                        result.time, result.iter, result.final_res);
                    if it_method == 1
                        fprintf(" & --");
                    else
                        baseline = result_list(it_matrix, 1, it_factor, 1);
                        saved_percent = 100 * (1 - result.time / baseline.time);
                        fprintf(save_format, saved_percent);
                    end
                end
                fprintf(" %s\n", "\\");
            end
            if it_method > 1 && it_method < num_methods
                fprintf("\\addlinespace[2pt]\n");
            end
        end
        if it_matrix < last_matrix
            fprintf("\\midrule\n");
        end
    end

    fprintf("\\bottomrule\n");
    fprintf("\\end{tabular}%%\n}\n\\end{table}\n");
    if last_matrix < size(result_list, 1)
        fprintf("\\clearpage\n");
    end
end

fprintf("\\end{landscape}\n");
fprintf("\\endgroup\n\n");
