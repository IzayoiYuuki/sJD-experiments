exp_JD_settings;
take_mid;
% Read the single-trial files created by take_mid.

corr_mode_list = ["blkdiag", "coupled"];
rr_method_list = ["sRR", "sHRR"];

for s_factor = s_factor_list
    for fileNo = fileNo_list
        mat_name = MatNames(fileNo);

        for nex_max_factor = nex_max_factor_list
            saved = load(data_path + "JD_results_" + mat_name ...
                + "_" + string(nex_max_factor) + "_mid.mat", "result");
            result_list = struct('method_name', "BJD", 'res_name', "res", ...
                'res_hist', saved.result.info.res_hist);

            for it_corr = 1 : numel(corr_mode_list)
                corr_mode = corr_mode_list(it_corr);
                for it_rr = 1 : numel(rr_method_list)
                    rr_method = rr_method_list(it_rr);
                    saved = load(data_path ...
                        + "sJD_" + corr_mode + "_" + rr_method ...
                        + "_results_" + mat_name ...
                        + "_" + string(nex_max_factor) ...
                        + "_" + string(s_factor) ...
                        + "_mid.mat", "result");

                    it_method = 1 + (it_corr - 1) * numel(rr_method_list) + it_rr;
                    result_list(it_method) = struct( ...
                        'method_name', "sBJD-" + corr_mode + " (" + rr_method + ")", ...
                        'res_name', "sres", ...
                        'res_hist', saved.result.info.res_hist);
                end
            end

            my_figure_prefix = figure_prefix ...
                + "_beta" + string(nex_max_factor) ...
                + "_nu" + string(s_factor) ...
                + "_" + mat_name;
            matname = "\texttt{" + mat_name + "} ($\beta = " + string(nex_max_factor) + "$, $\nu = " + string(s_factor) + "$)";
            show_legend = nex_max_factor == 4 && s_factor == 8;

            max_iterations = 150;
            % Use the same canvas and plot box for every matrix, with room for large labels.
            figure_size = [1550, 1280];
            fig = figure("Color", "white", "Units", "pixels", ...
                "Position", [100, 100, figure_size]);
            font_size = 115;
            legend_font_size = 60;
            line_width = 6;
            marker_size = 20;
            ax = axes(fig, "Units", "pixels", "Position", [440, 315, 970, 645]);
            styles = ["-", "--", "-.", ":"];
            markers = ["o", "s", "^", "d", "v", ">", "<", "p"];

            iteration_label = "Iteration";
            for it_method = 1 : numel(result_list)
                result = result_list(it_method);
                if length(result.res_hist) > max_iterations
                    result.res_hist = result.res_hist(1 : max_iterations);
                    iteration_label = "\textit{Iteration}";
                end
                marker_step = max(1, ceil(length(result.res_hist) / 12));
                marker_start = 1 + floor((it_method - 1) * marker_step / numel(result_list));
                semilogy(ax, result.res_hist, ...
                    "LineWidth", line_width, ...
                    "MarkerSize", marker_size, ...
                    "LineStyle", styles(1 + mod(it_method - 1, numel(styles))), ...
                    "Marker", markers(1 + mod(it_method - 1, numel(markers))), ...
                    "MarkerIndices", marker_start : marker_step : length(result.res_hist), ...
                    "DisplayName", replace(result.method_name, "\nu", "$\nu$"));
                hold(ax, "on");
            end

            set(ax, "PositionConstraint", "innerposition", "FontSize", 0.9 * font_size, ...
                "TickLabelInterpreter", "latex", "XTickLabelRotation", 0, ...
                "YTick", 10.^(-10 : 2 : 0), ...
                "YTickLabel", ["$10^{-10}$", "$10^{-8}$", "$10^{-6}$", ...
                    "$10^{-4}$", "$10^{-2}$", "$10^{0}$"]);
            % Include every requested tick without clipping residuals outside this range.
            limits = ylim(ax);
            ylim(ax, [min(limits(1), 1e-10), max(limits(2), 1)]);
            % Keep enlarged iteration labels from running into each other.
            xlimits = xlim(ax);
            xlimits(2) = min(xlimits(2), max_iterations);
            xlim(ax, xlimits);
            tick_scale = 10^floor(log10(diff(xlimits) / 4));
            tick_steps = [1, 2, 2.5, 5, 10] * tick_scale;
            tick_step = tick_steps(find(tick_steps >= diff(xlimits) / 4, 1));
            xticks(ax, ceil(xlimits(1) / tick_step) * tick_step : tick_step : xlimits(2));
            ax.XAxis.Exponent = 0;
            xlabel(ax, iteration_label, "Interpreter", "latex", "FontSize", font_size);
            ylabel(ax, "Relative residual", "Interpreter", "latex", "FontSize", font_size);
            title_text = replace(matname, "} (", "}" + newline + "(");
            title(ax, replace(title_text, "_", "\_"), ...
                "Interpreter", "latex", "FontSize", 105);
            if show_legend
                legend_labels = replace(string({result_list.method_name}), "\nu", "$\nu$");
                legend_labels = erase(legend_labels, "sBJD-");
                legend_location = "southwest";
                if contains(matname, "\texttt{c-65}")
                    legend_location = "northeast";
                end
                legend(ax, legend_labels, "Location", legend_location, "IconColumnWidth", 20, "Interpreter", "latex", ...
                    "FontSize", legend_font_size, "Box", "off", "Color", "none");
            end
            drawnow;

            figure_path = fileparts(my_figure_prefix);
            if ~isfolder(figure_path)
                mkdir(figure_path);
            end
            % Preserve the canvas instead of cropping to each plot's tick-label extents.
            export_size = figure_size / get(groot, "ScreenPixelsPerInch");
            export_options = {"Units", "inches", ...
                "Width", export_size(1), "Height", export_size(2), ...
                "Padding", "figure", "PreserveAspectRatio", "on"};
            exportgraphics(fig, my_figure_prefix + "_res.pdf", "ContentType", "vector", ...
                export_options{:});
            exportgraphics(fig, my_figure_prefix + "_res.png", "Resolution", 300, ...
                export_options{:});
        end
    end
end
