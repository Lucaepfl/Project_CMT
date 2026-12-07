function plot_results(time, C_background, C_traffic, C_total)

    % ============================================================
    % PLOT CONCENTRATION RESULTS
    %
    % Inputs:
    %   time            : Time vector [s]
    %   C_background    : Background concentration [ug/m3]
    %   C_traffic       : Traffic contribution [ug/m3]
    %   C_total         : Total concentration [ug/m3]
    % ============================================================

    %% 1. Calculate moving averages

    % One-minute moving average
    dt = median(diff(time));
    window = round(60 / dt);

    C_traffic_avg = movmean(C_traffic, window);
    C_total_avg = movmean(C_total, window);


    %% GRAPH 1: TOTAL NO2 CONCENTRATION

    figure('Name', 'Total NO2 concentration', ...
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

    figure('Name', 'Traffic NO2 contribution', ...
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

end