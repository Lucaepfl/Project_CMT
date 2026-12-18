
%% ============================================================
%  main_analysis.m
%  CMT project - MATLAB post-processing: analysis of one scenario
%
%  Purpose : compute and display the NO2 doses inhaled by the cyclist and
%            by a person at rest for ONE scenario, and plot the
%            concentration time series.
%  Usage   : set scenario_id in section 0, then run this script. Run the
%            C simulation first (see README). Any working directory works
%            (paths are relative to this file).
%  Input   : Results/simulation_output/scenario_XX.csv (time_s, C_background, C_traffic,
%            C_total), parameters.m, calculate_dose.m
%  Output  : doses printed in the command window, figures (saved in
%            docs/figures/ if export_figs = true, and also save in results/figures))
%  Requires: MATLAB R2017b+, plot_results.m, save_figure.m
%  Units   : concentrations [ug/m^3], doses [ug], times [s]
%  Naming  : C = concentration, M = inhaled mass (dose), Q = breathing rate
%  AI use  : export of the figures added with Claude (Anthropic);
%            reviewed by the team.
% ============================================================
clear; clc; close all;

%% 0. SETTINGS (edit here)

scenario_id = 0;         % scenario to analyse (0 to number of scenarios - 1)
export_figs = true;      % save figures to docs/figures/ and Results/figures (via plot_results.m)

script_dir  = fileparts(mfilename('fullpath'));
results_dir = fullfile(script_dir, '..', 'Results', 'simulation_output');

p        = parameters();
scenario = p.scenarios{scenario_id + 1};

%% 1. IMPORT DATA

filename = fullfile(results_dir, sprintf('scenario_%02d.csv', scenario_id));

data = readtable(filename);

time         = data.time_s;
C_background = data.C_background;
C_traffic    = data.C_traffic;
C_total      = data.C_total;

% Display basic information
fprintf('========== SIMULATION DATA ==========\n');
fprintf('Simulation duration: %.0f seconds\n', time(end));
fprintf('Number of measurements: %d\n', length(time));

%% 2. BREATHING PARAMETERS

Q_cyclist = p.Q_BREATH;        % [m^3/s]
Q_rest    = p.Q_BREATH_REST;   % [m^3/s]

%% 3. CALCULATE INHALED DOSES

% Cyclist
M_total_cyclist      = calculate_dose(time, C_total,      Q_cyclist);
M_background_cyclist = calculate_dose(time, C_background, Q_cyclist);
M_traffic_cyclist    = calculate_dose(time, C_traffic,    Q_cyclist);

% Person at rest
M_total_rest      = calculate_dose(time, C_total,      Q_rest);
M_background_rest = calculate_dose(time, C_background, Q_rest);
M_traffic_rest    = calculate_dose(time, C_traffic,    Q_rest);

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

% The tag names the PNG files; without tag, plot_results does not export.
if export_figs
    tag = sprintf('scenario_%02d', scenario_id);
    plot_results(time, C_background, C_traffic, C_total, tag);
else
    plot_results(time, C_background, C_traffic, C_total);
end

fprintf('\nAnalysis completed successfully.\n');

%% 6. BAR PLOT: CYCLIST VS PERSON AT REST

doses = [M_total_cyclist, M_total_rest];    % [ug]

f_dose = figure('Color', 'w');
bar(doses);
set(gca, 'XTickLabel', {'Cyclist', 'Person at rest'});
ylabel('Inhaled NO_2 dose [\mug]');
title(sprintf('NO_2 inhaled over %.0f min', time(end)/60));
grid on;

if export_figs
    root_dir = fileparts(script_dir);                     % Project_CMT
    out_dirs = {fullfile(root_dir, 'docs', 'figures'), ...
                fullfile(root_dir, 'results', 'figures')};   % Project_CMT/results/figures
    for k = 1:numel(out_dirs)
        if ~isfolder(out_dirs{k}), mkdir(out_dirs{k}); end
        save_figure(f_dose, fullfile(out_dirs{k}, ...
            sprintf('dose_comparison_%02d', scenario_id)), 300);
    end
end