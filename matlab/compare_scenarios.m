
clear; clc; close all;

%% 1. Importing files

% Define the Results folder relative to this script
folder = fullfile(fileparts(mfilename('fullpath')), 'Results');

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

if ~isequal(scenario_numbers, (0:n_scenarios-1)')
    error('Scenario numbering must be consecutive, starting at 00.');
end
%% 2. Loading parameters and scenarios

p = parameters();

scenarios = p.scenarios;

if n_scenarios ~= numel(scenarios)
    error('The number of CSV files does not match the number of defined scenarios.');
end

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
scenario_descriptions = strings(n_scenarios, 1);
for i = 1:n_scenarios
    % Extract scenario number from filename
    tokens = regexp(files(i).name, '^scenario_(\d+)\.csv$', ...
                    'tokens', 'once');

    if isempty(tokens)
        error('Unexpected filename: %s', files(i).name);
    end

    scenario_id = str2double(tokens{1});

    % Match scenario_00 to p.scenarios{1}, scenario_01 to p.scenarios{2}, etc.
    if scenario_id + 1 > numel(scenarios)
        error('No definition found for %s', files(i).name);
    end

    scenario = scenarios{scenario_id + 1};

    
    scenario_descriptions(i) = string(scenario.name);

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
        calculate_dose(time, C_total,p.Q_BREATH);

    M_traffic_cyclist(i) = ...
        calculate_dose(time, C_traffic, p.Q_BREATH);

    M_total_rest(i) = ...
        calculate_dose(time, C_total, p.Q_BREATH_REST);

    M_traffic_rest(i) = ...
        calculate_dose(time, C_traffic, p.Q_BREATH_REST);

    % Store scenario name
    scenario_names(i) = erase(files(i).name, '.csv');

end
%% 5. Computation of complementary indicators

% Contribution of traffic to the total dose
R_traffic_cyclist = ...
    100 * M_traffic_cyclist ./ M_total_cyclist;

R_traffic_rest = ...
    100 * M_traffic_rest ./ M_total_rest;

% Identify the reference scenario
idx_reference = find(scenario_names == "scenario_00", 1);

if isempty(idx_reference)
    error('Reference scenario scenario_00 was not found.');
end

% Relative variations compared to the standard scenario
Delta_traffic_cyclist = ...
    100 * (M_traffic_cyclist - M_traffic_cyclist(idx_reference)) ...
    / M_traffic_cyclist(idx_reference);

Delta_total_cyclist = ...
    100 * (M_total_cyclist - M_total_cyclist(idx_reference)) ...
    / M_total_cyclist(idx_reference);
%% 6. Creating the comparison table

results = table( ...
    scenario_names, ...
    scenario_descriptions, ...
    M_total_cyclist, ...
    M_traffic_cyclist, ...
    R_traffic_cyclist, ...
    Delta_total_cyclist, ...
    Delta_traffic_cyclist, ...
    M_total_rest, ...
    M_traffic_rest, ...
    R_traffic_rest, ...
    'VariableNames', { ...
    'Scenario', ...
    'Description', ...
    'Total_Cyclist_ug', ...
    'Traffic_Cyclist_ug', ...
    'Traffic_Cyclist_percent', ...
    'Delta_Total_Cyclist_percent', ...
    'Delta_Traffic_Cyclist_percent', ...
    'Total_Rest_ug', ...
    'Traffic_Rest_ug', ...
    'Traffic_Rest_percent'});

disp(results);

%% 7. Exporting the results and Figures

writetable(results, fullfile(folder, 'comparison_results.csv'));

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

%% 8. Extracting lateral distances from scenario definitions

% Select the three scenarios related to lateral distance
distance_scenario_names = ["scenario_00"; "scenario_07"; "scenario_08"];

% Find their positions in the results table
[found, indices] = ismember(distance_scenario_names, results.Scenario);

if ~all(found)
    error('One or more lateral-distance scenarios are missing.');
end

% Initialize distance vectors
distance_same_dir = zeros(3,1);
distance_opposite = zeros(3,1);

% Extract the distances from p.scenarios
for i = 1:3

    scenario_id = str2double( ...
        extractAfter(distance_scenario_names(i), "scenario_"));

    scenario = scenarios{scenario_id + 1};

    % Same-direction lane
    if isfield(scenario, 'X_CAR_SAME_DIR')
        distance_same_dir(i) = scenario.X_CAR_SAME_DIR;
    else
        distance_same_dir(i) = p.X_CAR_SAME_DIR;
    end

    % Opposite-direction lane
    if isfield(scenario, 'X_CAR_OPPOSITE')
        distance_opposite(i) = scenario.X_CAR_OPPOSITE;
    else
        distance_opposite(i) = p.X_CAR_OPPOSITE;
    end

end

% Extract corresponding inhaled doses
dose_distance = results.Traffic_Cyclist_ug(indices);

% Display distance comparison
distance_results = table( ...
    distance_scenario_names, ...
    distance_same_dir, ...
    distance_opposite, ...
    dose_distance, ...
    'VariableNames', { ...
    'Scenario', ...
    'Same_Direction_Distance_m', ...
    'Opposite_Direction_Distance_m', ...
    'Traffic_Dose_Cyclist_ug'});

disp(distance_results);


%% 9. Sensitivity analysis: lateral traffic configuration

% Define the order of the three configurations
plot_scenarios = ["scenario_07"; "scenario_00"; "scenario_08"];

plot_labels = ["Close pass"; "Standard"; "Far pass"];

% Find the corresponding dose values
[found, plot_indices] = ismember(plot_scenarios, ...
                                distance_scenario_names);

if ~all(found)
    error('One or more scenarios are missing from the distance analysis.');
end

dose_plot = dose_distance(plot_indices);

% Create bar chart
figure;

bar(dose_plot);

% Configure x-axis
xticks(1:3);
xticklabels(plot_labels);

% Labels and title
xlabel('Lateral traffic configuration');
ylabel('Traffic-attributable inhaled dose (\mu g)');

title('Influence of lateral traffic configuration on NO_2 dose');

% Display numerical values above bars
for i = 1:3
    text(i, dose_plot(i), sprintf('%.2e', dose_plot(i)), ...
        'HorizontalAlignment', 'center', ...
        'VerticalAlignment', 'bottom', ...
        'FontSize', 10);
end

grid on;

%% 10. Relative variation between close and far configurations

idx_close = find(distance_scenario_names == "scenario_07");
idx_far = find(distance_scenario_names == "scenario_08");

M_close = dose_distance(idx_close);
M_far = dose_distance(idx_far);

variation = (M_far - M_close) / M_close * 100;

fprintf(['Variation in cyclist traffic-attributable dose ' ...
         'between close and far configurations: %.2f %%\n'], ...
         variation);