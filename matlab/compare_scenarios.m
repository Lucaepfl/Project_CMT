
clear; clc; close all;
%% 1. Importing files

% Results folder
folder = fullfile(fileparts(mfilename('fullpath')), 'Results');

% Import scenario information
info_file = fullfile(folder, 'scenario_info.csv');
scenario_info = readtable(info_file);

% Import simulation files
files = dir(fullfile(folder, 'scenario_*.csv'));

n_scenarios = length(files);

if n_scenarios == 0
    error('No scenario CSV files were found.');
end
n_scenarios = length(files);

if n_scenarios == 0
    error('No CSV files were found in the “results” folder.');
end

%% 2. Physiological parameters

Q_cyclist = 29.1 / 1000 / 60;  % m^3/s
Q_rest = 15 / 1000 / 60;       % m^3/s

%% 3. Initializing the results

scenario_names = strings(n_scenarios, 1);

M_total_cyclist = zeros(n_scenarios, 1);
M_traffic_cyclist = zeros(n_scenarios, 1);
M_total_rest = zeros(n_scenarios, 1);
M_traffic_rest = zeros(n_scenarios, 1);

%% 4. Analysis of each scenario

required_columns = {'time_s', 'C_background', 'C_traffic', 'C_total'};

for i = 1:n_scenarios

    filename = fullfile(folder, files(i).name);

    opts = detectImportOptions(filename);

    % Try to better manage CSV files exported from Excel
    opts = detectImportOptions(filename);

    % ...
    disp(opts.VariableNames)  % verify the names really detected
    % ...

    data = readtable(filename, opts);

    if ~all(ismember(required_columns, data.Properties.VariableNames))
        error('Colonnes manquantes dans %s', files(i).name);
    end

    time = data.time_s;
    C_traffic = data.C_traffic;
    C_total = data.C_total;

    % Type-safes the values in case the import still produced some text
    if iscell(time), time = str2double(string(time)); end
    if iscell(C_traffic), C_traffic = str2double(string(C_traffic)); end
    if iscell(C_total), C_total = str2double(string(C_total)); end

    time = double(time);
    C_traffic = double(C_traffic);
    C_total = double(C_total);

    M_total_cyclist(i) = calculate_dose(time, C_total, Q_cyclist);
    M_traffic_cyclist(i) = calculate_dose(time, C_traffic, Q_cyclist);
    M_total_rest(i) = calculate_dose(time, C_total, Q_rest);
    M_traffic_rest(i) = calculate_dose(time, C_traffic, Q_rest);

    scenario_names(i) = erase(files(i).name, '.csv');
end

%% 5. Computation of the complementary indicators

% Contribution of traffic to the total dose
R_traffic_cyclist = ...
    100 * M_traffic_cyclist ./ M_total_cyclist;

R_traffic_rest = ...
    100 * M_traffic_rest ./ M_total_rest;

% Ratio of additional doses
R_cyclist_rest = ...
    M_traffic_cyclist ./ M_traffic_rest;

%% 6. Creating the comparaison table

results = table( ...
    scenario_names, ...
    M_total_cyclist, ...
    M_traffic_cyclist, ...
    R_traffic_cyclist, ...
    M_total_rest, ...
    M_traffic_rest, ...
    R_traffic_rest, ...
    R_cyclist_rest, ...
    'VariableNames', { ...
    'Scenario', ...
    'Total_Cyclist_ug', ...
    'Traffic_Cyclist_ug', ...
    'Traffic_Cyclist_percent', ...
    'Total_Rest_ug', ...
    'Traffic_Rest_ug', ...
    'Traffic_Rest_percent', ...
    'Cyclist_Rest_Ratio'});

disp(results);

%% 7. Exporting the results

writetable(results, 'comparison_results.csv');

%% 7'. Figures

% Additional dose due to traffic
figure;

bar([M_traffic_cyclist, M_traffic_rest]);

xticks(1:n_scenarios);
xticklabels(scenario_names);
xtickangle(45);

ylabel('Inhaled NO_2 dose (\mu g)');
xlabel('Scenario');

legend('Cyclist', 'At rest', 'Location', 'best');

title('Traffic-attributable inhaled NO_2 dose');
grid on;

% Total dose due to traffic
figure;

bar([R_traffic_cyclist, R_traffic_rest]);

xticks(1:n_scenarios);
xticklabels(scenario_names);
xtickangle(45);

ylabel('Traffic contribution (%)');
xlabel('Scenario');

legend('Cyclist', 'At rest', 'Location', 'best');

title('Relative contribution of traffic to total inhaled dose');
grid on;

%% 8. Importing the scenarios' parameters

scenario_info = readtable('C:\Users\timo\OneDrive\Documents\EPFL\Semestre 3\Computational methods and tools\Project\MATLAB\results\scenario_info.csv.csv')

% Associating the parameters to the results
[found, indices] = ismember( ...
    results.Scenario, string(scenario_info.Scenario));

if ~all(found)
    error('Certains scénarios ne sont pas présents dans scenario_info.csv.');
end

% Add the distance to the results table
results.Distance_m = scenario_info.Distance_laterale_m(indices);

% Dsiplay of the complete table
disp(results);

%% 9. Sensitivity analysis: lateral distance

figure;

plot(results.Distance_m, ...
    results.Traffic_Cyclist_ug, ...
    '-o', 'LineWidth', 1.5, 'MarkerSize', 7);

xlabel('Lateral distance (m)');
ylabel('Traffic-attributable inhaled dose (\mu g)');

title('Influence of lateral distance on NO_2 inhaled dose');

grid on;

%% 10. Relative variation of the dose

[~, idx_min] = min(results.Distance_m);
[~, idx_max] = max(results.Distance_m);

M_min = results.Traffic_Cyclist_ug(idx_min);
M_max = results.Traffic_Cyclist_ug(idx_max);

variation = (M_max - M_min) / M_min * 100;

fprintf('Variation de la dose entre les distances extrêmes : %.2f %%\n', ...
    variation);