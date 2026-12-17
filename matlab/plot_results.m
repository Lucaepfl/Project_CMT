function plot_results(time, C_background, C_traffic, C_total, tag)
    % ============================================================
    %  plot_results.m
    %  CMT project - MATLAB post-processing: concentration time series
    %
    %  Purpose : plot the total NO2 concentration and the traffic
    %            contribution seen by the cyclist, with a 1-minute
    %            moving average.
    %  Usage   : plot_results(time, C_background, C_traffic, C_total)
    %            plot_results(time, C_background, C_traffic, C_total, "scenario_03")
    %            Called by main_analysis.m.
    %  Input   : time         : time vector [s]
    %            C_background : background concentration [ug/m^3]
    %            C_traffic    : traffic contribution [ug/m^3]
    %            C_total      : total concentration [ug/m^3]
    %            tag          : (optional) scenario name. If given, the figures
    %                           are saved and closed; otherwise they stay open.
    %  Output  : figures; with tag: docs/figures/<tag>_total_no2.png and
    %            docs/figures/<tag>_traffic_no2.pngn and the same figures in results/figures/
    %  Requires: MATLAB R2017b+ (movmean), save_figure.m
    %  Units   : concentrations [ug/m^3], times [s] (plotted in min)
    %  AI use  : export added with Claude (Anthropic); reviewed by the team.
    % ============================================================

    fig_dpi    = 300;
    script_dir = fileparts(mfilename('fullpath'));
    fig_dir    = fullfile(fileparts(script_dir), 'docs', 'figures');
    results_fig_dir = fullfile(fileparts(script_dir), 'results', 'figures');   % Project_CMT/results
    %% 1. Calculate moving averages

    % One-minute moving average
    dt = median(diff(time));
    window = round(60 / dt);

    C_traffic_avg = movmean(C_traffic, window);
    C_total_avg = movmean(C_total, window);


    %% GRAPH 1: TOTAL NO2 CONCENTRATION

    f1 = figure('Name', 'Total NO2 concentration', ...
           'Color', 'w');

    plot(time/60, C_total, ...
        'Color', [0.75 0.75 0.75], ...
        'LineWidth', 0.5);

    hold on;

    plot(time/60, C_total_avg, ...
        'k', 'LineWidth', 1.8);

    yline(C_background(1), '--r', ...
        'LineWidth', 1.5);

    xlabel('Time [min]');
    ylabel('NO_2 concentration [\mug/m^3]');

    title('Total NO_2 concentration during cycling');

    legend('Instantaneous concentration', ...
           '1-minute moving average', ...
           'Background concentration', ...
           'Location', 'best');

    xlim([time(1), time(end)]/60);

    grid on;
    box on;
    set(gca, 'FontSize', 12);

    hold off;


    %% GRAPH 2: TRAFFIC CONTRIBUTION

    f2 = figure('Name', 'Traffic NO2 contribution', ...
        'Color', 'w');

    plot(time/60, C_traffic, ...
        'Color', [0.65 0.78 0.95], ...
        'LineWidth', 0.5);

    hold on;

    plot(time/60, C_traffic_avg, ...
        'Color', [0.00 0.25 0.65], ...
        'LineWidth', 1.8);

    xlabel('Time [min]');
    ylabel('NO_2 concentration [\mug/m^3]');

    title('Additional NO_2 concentration from traffic');

    legend('Instantaneous concentration', ...
           '1-minute moving average', ...
           'Location', 'best');

    xlim([time(1), time(end)]/60);

    grid on;
    box on;
    set(gca, 'FontSize', 12);

    hold off;
%% EXPORT (only if a tag is given)
    if nargin >= 5 && strlength(string(tag)) > 0
        out_dirs = {fig_dir, results_fig_dir};
        for k = 1:numel(out_dirs)
            if ~isfolder(out_dirs{k}), mkdir(out_dirs{k}); end
            save_figure(f1, fullfile(out_dirs{k}, sprintf('%s_total_no2',   tag)), fig_dpi);
            save_figure(f2, fullfile(out_dirs{k}, sprintf('%s_traffic_no2', tag)), fig_dpi);
        end
        close([f1 f2]);   % close only after saving to both folders
    end
end