
%% ============================================================
%  CMT PROJECT
%  Analysis of inhaled NO2 concentrations
% ============================================================
clear;
clc;
close all;

p = parameters();

scenario_id = 0;
scenario = p.scenarios{scenario_id + 1};
%% 1. IMPORT DATA

scenario_id = 0;  % Choose scenario (0 to 9)

filename = fullfile('Results', ...
    sprintf('scenario_%02d.csv', scenario_id));


% Import data
data = readtable(filename);
% Extract variables
time = data.time_s;
C_background = data.C_background;
C_traffic = data.C_traffic;
C_total = data.C_total;

% Display basic information
fprintf('========== SIMULATION DATA ==========\n');

fprintf('Simulation duration: %.0f seconds\n', time(end));
fprintf('Number of measurements: %d\n', length(time));

%% 2. BREATHING PARAMETERS

% Breathing flow rate
Q_cyclist = p.Q_BREATH;     % [m3/s]

Q_rest = p.Q_BREATH_REST;   % [m^3/s]

%% 3. CALCULATE INHALED DOSES

% Calculate doses for cyclist
M_total_cyclist = calculate_dose(time, C_total, Q_cyclist);

M_background_cyclist = calculate_dose( ...
    time, C_background, Q_cyclist);

M_traffic_cyclist = calculate_dose( ...
    time, C_traffic, Q_cyclist);

% Calculate doses for a person at rest
M_total_rest = calculate_dose(time, C_total, Q_rest);

M_background_rest = calculate_dose( ...
    time, C_background, Q_rest);

M_traffic_rest = calculate_dose( ...
    time, C_traffic, Q_rest);

%% 4. DISPLAY RESULTS

fprintf('\n========== INHALED DOSES ==========\n');
fprintf('Scenario: %s\n', scenario.name);
fprintf('\nCyclist:\n');
fprintf('Total dose: %.4f ug\n', M_total_cyclist);
fprintf('Background dose: %.4f ug\n', M_background_cyclist);
fprintf('Additional traffic dose: %.4f ug\n', M_traffic_cyclist);

fprintf('\nPerson at rest:\n');
fprintf('Total dose: %.4f ug\n', M_total_rest);
fprintf('Background dose: %.4f ug\n', M_background_rest);
fprintf('Additional traffic dose: %.4f ug\n', M_traffic_rest);


%% 5. PLOT RESULTS

plot_results(time, C_background, C_traffic, C_total);

fprintf('\nAnalysis completed successfully.\n');
