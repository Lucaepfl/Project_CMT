
clear; clc; close all;

%% 1. Importing files

% Define the Results folder relative to this script
folder = fullfile(fileparts(mfilename('fullpath')), 'Results');

% Import scenario information
info_file = fullfile(folder, 'scenario_info.csv');

if ~isfile(info_file)
    error('scenario_info.csv was not found.');
end

scenario_info = readtable(info_file);

% Find simulation files only (scenario_00.csv, scenario_01.csv, ...)
files = dir(fullfile(folder, 'scenario_*.csv'));

% Exclude files that do not follow the exact naming convention
valid_files = ~cellfun('isempty', ...
    regexp({files.name}, '^scenario_\d+\.csv$', 'once'));

files = files(valid_files);

% Check that at least one simulation exists
n_scenarios = length(files);

if n_scenarios == 0
    error('No valid scenario files were found.');
end

% Sort scenarios numerically
scenario_numbers = zeros(n_scenarios, 1);

for i = 1:n_scenarios
    tokens = regexp(files(i).name, ...
        '^scenario_(\d+)\.csv$', 'tokens');

    scenario_numbers(i) = str2double(tokens{1}{1});
end

[~, order] = sort(scenario_numbers);
files = files(order);

disp('Scenarios detected:');
disp({files.name}');
%% 2. Physiological parameters

% Load model parameters (to make the rest more readable)
run(fullfile(fileparts(mfilename('fullpath')), 'parameters.m'));

% Ventilation rates [m^3/s]
Q_cyclist = p.Q_BREATH;
Q_rest = p.Q_BREATH_REST;

%% 3. Initializing the results

% Scenario identification
scenario_names = strings(n_scenarios, 1);

% Inhaled doses [ug]
M_total_cyclist = zeros(n_scenarios, 1);
M_traffic_cyclist = zeros(n_scenarios, 1);

M_total_rest = zeros(n_scenarios, 1);
M_traffic_rest = zeros(n_scenarios, 1);

%% 4. Analysis of each scenario

% Expected columns in the simulation CSV files
required_columns = {'time_s', 'C_background', ...
                    'C_traffic', 'C_total'};

for i = 1:n_scenarios

    % Import scenario data
    filename = fullfile(folder, files(i).name);
    data = readtable(filename);

    % Check that all required columns are present
    if ~all(ismember(required_columns, ...
            data.Properties.VariableNames))
        error('Missing columns in %s.', files(i).name);
    end

    % Extract simulation data
    time = data.time_s;
    C_traffic = data.C_traffic;
    C_total = data.C_total;

    % Check data consistency
    if any(~isfinite(time)) || ...
       any(~isfinite(C_traffic)) || ...
       any(~isfinite(C_total))
        error('Invalid numerical values in %s.', files(i).name);
    end

    if any(diff(time) <= 0)
        error('Time must be strictly increasing in %s.', ...
            files(i).name);
    end

    % Calculate inhaled doses [ug]
    M_total_cyclist(i) = ...
        calculate_dose(time, C_total, Q_cyclist);

    M_traffic_cyclist(i) = ...
        calculate_dose(time, C_traffic, Q_cyclist);

    M_total_rest(i) = ...
        calculate_dose(time, C_total, Q_rest);

    M_traffic_rest(i) = ...
        calculate_dose(time, C_traffic, Q_rest);

    % Store scenario name
    scenario_names(i) = erase(files(i).name, '.csv');

end
%% 5. Computation of the complementary indicators

% Contribution of traffic to the total dose
R_traffic_cyclist = ...
    100 * M_traffic_cyclist ./ M_total_cyclist;

R_traffic_rest = ...
    100 * M_traffic_rest ./ M_total_rest;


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