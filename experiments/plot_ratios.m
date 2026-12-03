exp_JD_settings;
take_mid;
% Read the single-trial files created by take_mid.

corr_mode_list = ["blkdiag"];
rr_method_list = ["sRR", "sHRR"];

fileNo_list = [1, 3, 5, 7, 9];
font_size = 50; % Keep text readable when the figure is scaled for the paper.

time_fields = ["t_correction", "t_orth", "t_rr", ...
    "t_post_update", "t_residual"];
time_names = ["Correction", "Orth / Whitening", "RR / sRR / sHRR", ...
    "Basis update", "Residual"];
time_colors = [
    0.387 0.720 0.477 % Correction
    0.355 0.670 0.850 % Orth / Whitening
    0.880 0.448 0.403 % RR / sRR / sHRR
    0.950 0.689 0.347 % Post update
    0.456 0.582 0.780 % Residual
];

for nex_max_factor = nex_max_factor_list
    for s_factor = s_factor_list
        result_list = struct('method_name', {}, 'info', {});

        for it_matrix = 1 : numel(fileNo_list)
            mat_name = MatNames(fileNo_list(it_matrix));
            saved = load(data_path + "JD_results_" + mat_name ...
                + "_" + string(nex_max_factor) + "_mid.mat", "result");
            result_list(1, it_matrix) = struct('method_name', "BJD", ...
                'info', saved.result.info);

            for it_corr = 1 : numel(corr_mode_list)
                corr_mode = corr_mode_list(it_corr);
                for it_rr = 1 : numel(rr_method_list)
                    rr_method = rr_method_list(it_rr);
                    saved = load(data_path ...
                        + "sJD_" + corr_mode + "_" + rr_method ...
                        + "_results_" + mat_name ...
                        + "_" + string(nex_max_factor) ...
                        + "_" + string(s_factor) + "_mid.mat", "result");
                    it_method = 1 + (it_corr - 1) * numel(rr_method_list) + it_rr;
                    result_list(it_method, it_matrix) = struct( ...
                        'method_name', "sBJD-" + corr_mode + " (" + rr_method + ")", ...
                        'info', saved.result.info);
                end
            end
        end

        my_figure_prefix = figure_prefix ...
            + "_beta" + string(nex_max_factor) ...
            + "_nu" + string(s_factor);
        mat_names = MatNames(fileNo_list);
        % Normalize each matrix group by its BJD total time.
        label_flag = false;

        n_cases = numel(mat_names);
        n_methods = size(result_list, 1);
        n_parts = numel(time_fields) + 1;
        ratios = zeros(n_cases * n_methods, n_parts);
        part_times = zeros(size(ratios));
        x = zeros(n_cases * n_methods, 1);
        group_labels = "\texttt{" + replace(mat_names, "_", "\_") + "}";
        group_x = zeros(1, n_cases);
        bar_step = 0.30;
        cluster_gap = 0.70;

        for i = 1 : n_cases
            rows = (i - 1) * n_methods + (1 : n_methods);
            x(rows) = (i - 1) * ((n_methods - 1) * bar_step + cluster_gap) ...
                + (0 : n_methods - 1) * bar_step;
            group_x(i) = mean(x(rows));

            for j = 1 : n_methods
                info = result_list(j, i).info;
                for k = 1 : numel(time_fields)
                    part_times(rows(j), k) = info.(time_fields(k));
                end
                part_times(rows(j), end) = info.t_total ...
                    - sum(part_times(rows(j), 1 : end - 1));
            end
            baseline_time = result_list(1, i).info.t_total;
            ratios(rows, :) = part_times(rows, :) / baseline_time;
        end

        method_labels = [result_list(:, 1).method_name];

        fig = figure("Color", "white", "Position", ...
            [100, 100, max(1500, 300 * n_cases + 700), max(580, 19 * font_size)]);
        ax = axes(fig);
        bars = bar(ax, x, ratios(:, end : -1 : 1), 1, "stacked");
        colors = [time_colors; 0.680, 0.520, 0.720];
        for k = 1 : n_parts
            bars(k).FaceColor = colors(n_parts - k + 1, :);
            bars(k).EdgeColor = "black";
            bars(k).LineWidth = 0.25;
        end

        if label_flag
            for k = 1 : n_parts
                for row = 1 : numel(x)
                    share = ratios(row, k);
                    if share <= 0.05
                        continue;
                    end
                    y = sum(ratios(row, k + 1 : end)) + share / 2;
                    text(ax, x(row), y, sprintf("%.1f s\n(%.1f%%)", ...
                        part_times(row, k), 100 * share), ...
                        "HorizontalAlignment", "center", "VerticalAlignment", "middle", ...
                        "Color", "black", "FontSize", font_size, "Interpreter", "none", ...
                        "HandleVisibility", "off");
                end
            end
        end

        ax.XTick = group_x;
        ax.XTickLabel = group_labels;
        ax.TickLabelInterpreter = "latex";
        ax.FontSize = font_size;
        ax.YGrid = "on";
        ax.XGrid = "off";
        ax.GridLineStyle = "--";
        ax.Box = "off";
        xtickangle(ax, 20);
        xlim(ax, [min(x) - 0.25, max(x) + 0.25]);
        ylim(ax, [0, 1.05 * max([1; sum(ratios, 2)])]);
        y_ticks = 0 : 0.2 : ax.YLim(2);
        yticks(ax, y_ticks);
        yticklabels(ax, string(round(100 * y_ticks)) + "\%");
        xlabel(ax, "Matrix", "Interpreter", "latex", "FontSize", font_size);
        ylabel(ax, "Run time relative to " + method_labels(1), "Interpreter", "latex", ...
            "FontSize", font_size);
        parameter_title = "$\beta = " + string(nex_max_factor) + "$";
        parameter_title = parameter_title + ", $\nu = " + string(s_factor) + "$";
        title(ax, ["Each group, left to right (" + parameter_title + "):"; ...
            strjoin(method_labels, ", ")], ...
            "Interpreter", "latex", "FontSize", font_size);
        % Include a font-relative right margin in the LaTeX legend layout.
        legend(ax, bars(end : -1 : 1), [time_names, "Other"] + "\hspace{0.8em}", ...
            "Location", "eastoutside", "Interpreter", "latex", "FontSize", font_size);

        out_name = my_figure_prefix + "_time_ratio_clustered";
        exportgraphics(fig, out_name + ".pdf", "ContentType", "vector");
        exportgraphics(fig, out_name + ".png", "Resolution", 300);
        fprintf("Saved %s.pdf and %s.png\n", out_name, out_name);
    end
end
