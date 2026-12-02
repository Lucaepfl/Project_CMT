
function plot_results(time, C_background, C_traffic, C_total)

<<<<<<< HEAD
    % ============================================================
    % PLOT CONCENTRATION RESULTS
    %
    % Inputs:
    %   time            : Time vector [s]
    %   C_background    : Background concentration [ug/m3]
    %   C_traffic       : Traffic contribution [ug/m3]
    %   C_total         : Total concentration [ug/m3]
    % ============================================================
    
        %% GRAPH 1: TOTAL AND BACKGROUND CONCENTRATION
        
        figure(Name='Total NO2 concentration');
        
        plot(time/60, C_total, 'k', 'LineWidth', 1.2);
        
        hold on;
        
        plot(time/60, C_background, '--r', 'LineWidth', 1.2);
        
        xlabel('Time [min]');
        ylabel('NO2 concentration [ug/m3]');
        
        title('Total NO2 concentration during cycling');
        
        legend('Total concentration', ...
            'Background concentration', ...
            'Location','best');
        
        grid on;
        hold off;
        
        
        %% GRAPH 2: TRAFFIC CONTRIBUTION
        
        figure(Name="Traffic NO2 contribution");
        
        plot(time/60, C_traffic, 'b', 'LineWidth', 1.2);
        
        xlabel('Time [min]');
        ylabel('NO2 concentration [ug/m3]');
        
        title('Additional NO2 concentration from traffic');
        
        grid on;
        
    end
    
=======
% ============================================================
% PLOT CONCENTRATION RESULTS
%
% Inputs:
%   time            : Time vector [s]
%   C_background    : Background concentration [ug/m3]
%   C_traffic       : Traffic contribution [ug/m3]
%   C_total         : Total concentration [ug/m3]
% ============================================================

    %% GRAPH 1: TOTAL AND BACKGROUND CONCENTRATION
    
    figure(Name='Total NO2 concentration');
    
    plot(time/60, C_total, 'k', 'LineWidth', 1.2);
    
    hold on;
    
    plot(time/60, C_background, '--r', 'LineWidth', 1.2);
    
    xlabel('Time [min]');
    ylabel('NO2 concentration [ug/m3]');
    
    title('Total NO2 concentration during cycling');
    
    legend('Total concentration', ...
        'Background concentration', ...
        'Location','best');
    
    grid on;
    hold off;
    
    
    %% GRAPH 2: TRAFFIC CONTRIBUTION
    
    figure(Name="Traffic NO2 contribution");
    
    plot(time/60, C_traffic, 'b', 'LineWidth', 1.2);
    
    xlabel('Time [min]');
    ylabel('NO2 concentration [ug/m3]');
    
    title('Additional NO2 concentration from traffic');
    
    grid on;
    
end
>>>>>>> 50ec843f93deedd472f088093d9764a6fdde2d7d
