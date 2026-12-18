%% ============================================================
%  compare_scenarios.m
%  CMT project - MATLAB post-processing: comparison of all scenarios
%
%  Purpose : compare the NO2 exposure of a cyclist (traffic contribution
%            and inhaled dose) across all simulated scenarios, and show
%            which parameters matter most.
%  Usage   : run the C simulations first (see README), then run this
%            script. Any working directory works (paths are relative to
%            this file).
%  Input   : Results/simulation_output/scenario_XX.csv (time_s, C_background, C_traffic,
%            C_total), parameters.m, calculate_dose.m
%  Output  : Results/comparison_results.csv, figures in docs/figures/ and results/figures/
%  Requires: MATLAB R2017b+ (exportgraphics used if R2020a+, else print)
%  Units   : concentrations [ug/m^3], doses [ug], times [s]
%  Naming  : C = concentration, M = inhaled mass (dose), tr = traffic,
%            bg = background, tot = total, cyc = cyclist, rest = at rest

%  AI use  : rewritten with Claude (Anthropic) from the team's first
%            version; reviewed and corrected by the team. What the AI was used for:
%             i) code readability and structure
%             ii) more automated when add new scenarios (no need to edit the script)
%             iii) design of the figures (in particular : the tornado)
% ============================================================
clear; clc; close all;

%% 0. SETTINGS (edit here)

ref_name     = "scenario_00";   % reference scenario
window_s     = 60;              % moving-average window [s] 1 min, same as plot_results.m
ref_level_ug = 25;              % reference level for the exceedance time [ug/m^3]
                                % (WHO 2021, 24-h guideline value for NO2; it is a
                                %  24-h value, used here only as an indicative level)
ref_floor    = 1e-3;            % [ug/m^3] Relative changes (%) are not computed if the reference
                                % traffic concentration is below this value (a division by a
                                % near-zero number gives meaningless percentages). Arbitrary choice.
ts_scenarios = strings(0,1);    % Select scenarios shown in the time-series figures (Fig 3 to 5).
                                % Empty = the script chooses: the reference, the scenario
                                % with the highest and the one with the lowest mean traffic
                                % concentration (background-only scenarios are ignored).
export_figs  = true;            % save figures to docs/figures/
fig_dpi      = 300;

script_dir   = fileparts(mfilename('fullpath'));
project_root = fileparts(script_dir);
results_dir  = fullfile(script_dir, '..', 'Results', 'simulation_output');
fig_dir      = fullfile(project_root, 'docs', 'figures');
results_fig_dir = fullfile(project_root, 'results', 'figures');

%% 1. FIND THE SIMULATION FILES

% Keep only files named exactly scenario_<number>.csv
% (the wildcard in dir() would also match e.g. scenario_00_old.csv)
files = dir(fullfile(results_dir, 'scenario_*.csv'));
valid = ~cellfun('isempty', regexp({files.name}, '^scenario_\d+\.csv$', 'once'));
files = files(valid);

n = numel(files);
if n == 0
    error('No valid scenario files were found in %s.', results_dir);
end

% Scenario number of each file, extracted from its name (scenario_07.csv -> 7)
ids = zeros(n, 1);
for i = 1:n
    tok = regexp(files(i).name, '^scenario_(\d+)\.csv$', 'tokens', 'once');
    ids(i) = str2double(tok{1});
end
[ids, order] = sort(ids);
files = files(order);

fprintf('Scenarios detected: %d\n', n);

%% 2. LOAD PARAMETERS AND CHARACTERISE EACH SCENARIO

p = parameters();
if n ~= numel(p.scenarios)
    error('The number of CSV files (%d) does not match the number of scenarios in parameters.m (%d).', ...
          n, numel(p.scenarios));
end
% Exclude the last 5 scenarios (convergence tests)
n = n - 5;

fprintf('Scenarios analysed: %d (convergence tests excluded)\n', n);

name_id   = strings(n, 1);   % "scenario_00"
sc_name   = strings(n, 1);   % "standard"
label     = strings(n, 1);   % "00 standard" (for plots)
family    = strings(n, 1);   % "Wind / stability", ...
descr     = strings(n, 1);   % "WIND_X=2.5, WIND_Y=-6, STAB=B"
eff       = cell(n, 1);      % effective parameters of each scenario
d_same    = nan(n, 1);       % distance cyclist -> nearest same-direction lane [m] (Used for Fig 6)
wind_from = nan(n, 1);       % direction the wind blows FROM [deg, clockwise from north]
only_wind = false(n, 1);     % scenario that changes only WIND_X / WIND_Y (Used for Fig 7)

for i = 1:n         
    sc = p.scenarios{ids(i) + 1};
    [q, changed] = apply_scenario(p, sc);

    eff{i}     = q;
    name_id(i) = sprintf("scenario_%02d", ids(i));
    sc_name(i) = string(sc.name);
    label(i)   = sprintf("%02d %s", ids(i), strrep(sc.name, '_', ' '));
    family(i)  = family_of(changed);
    descr(i)   = describe_changes(sc, changed);

    [lx, ld] = get_lanes(q);
    dd = abs(lx(ld == 1) - (q.X_CYCLIST_0 + q.X_VELO));
    if ~isempty(dd), d_same(i) = min(dd); end

    wind_from(i) = mod(atan2d(-q.WIND_X, -q.WIND_Y), 360);
    core = setdiff(changed, {'AGE_MAX', 'HALF_WINDOW'});   % numerical settings
    only_wind(i) = ~isempty(core) && all(ismember(core, {'WIND_X', 'WIND_Y'}));
end

iref = find(name_id == ref_name, 1);
if isempty(iref)
    error('Reference scenario %s was not found.', ref_name);
end

%% 3. ANALYSIS OF EACH SCENARIO

required_columns = {'time_s', 'C_background', 'C_traffic', 'C_total'};

% Concentration statistics [ug/m^3]
% pct_above_ref : share of time with the TOTAL concentration above ref_level_ug [%]
C_mean = zeros(n, 1);  C_med = zeros(n, 1);  C_p95 = zeros(n, 1);
C_max  = zeros(n, 1);  C_max1 = zeros(n, 1); pct_above_ref = zeros(n, 1);

% Doses [ug] (cyclist and person at rest)
M_tot_cyc = zeros(n, 1);  M_tr_cyc = zeros(n, 1);  M_bg_cyc = zeros(n, 1);
M_tot_rest = zeros(n, 1); M_tr_rest = zeros(n, 1); M_bg_rest = zeros(n, 1);
dist_km = zeros(n, 1);

ts = cell(n, 1);   % time series kept for the figures

for i = 1:n
    q = eff{i};
    data = readtable(fullfile(results_dir, files(i).name));

    if ~all(ismember(required_columns, data.Properties.VariableNames))
        error('Missing columns in %s.', files(i).name);
    end

    time = data.time_s;
    Cb   = data.C_background;
    Ct   = data.C_traffic;
    Ctot = data.C_total;

    if any(~isfinite(time)) || any(~isfinite(Ct)) || any(~isfinite(Ctot)) || any(~isfinite(Cb))
        error('Invalid numerical values in %s.', files(i).name);
    end
    if any(diff(time) <= 0)
        error('Time must be strictly increasing in %s.', files(i).name);
    end

    % for the moving average, see section 1 in plot_results.m
    dt       = median(diff(time));
    duration = time(end) - time(1);
    w        = max(1, round(window_s / dt)); % window length in samples
    Ct_avg   = movmean(Ct, w);

    % Concentration statistics on the traffic contribution
    C_mean(i) = trapz(time, Ct) / duration;      % same integration as in calculate_dose.m
    C_med(i)  = percentile(Ct, 50);
    C_p95(i)  = percentile(Ct, 95);
    C_max(i)  = max(Ct);
    C_max1(i) = max(Ct_avg);
    pct_above_ref(i) = 100 * mean(Ctot > ref_level_ug);

    % Inhaled doses (breathing rates of THIS scenario)
    M_tot_cyc(i)  = calculate_dose(time, Ctot, q.Q_BREATH);
    M_tr_cyc(i)   = calculate_dose(time, Ct,   q.Q_BREATH);
    M_bg_cyc(i)   = calculate_dose(time, Cb,   q.Q_BREATH);
    M_tot_rest(i) = calculate_dose(time, Ctot, q.Q_BREATH_REST);
    M_tr_rest(i)  = calculate_dose(time, Ct,   q.Q_BREATH_REST);
    M_bg_rest(i)  = calculate_dose(time, Cb,   q.Q_BREATH_REST);

    dist_km(i) = q.V_CYCLIST * duration / 1000;   % distance covered by the cyclist [km]

    ts{i} = struct('t', time, 'Ct', Ct, 'Ct_avg', Ct_avg);
end

%% 4. COMPLEMENTARY INDICATORS

tr_share_cyc  = 100 * M_tr_cyc  ./ M_tot_cyc;
tr_share_rest = 100 * M_tr_rest ./ M_tot_rest;
M_tr_cyc_km   = M_tr_cyc ./ dist_km;

% Variations with respect to the reference scenario
Delta_abs = C_mean - C_mean(iref);                 % [ug/m^3]
rel_ok    = C_mean(iref) >= ref_floor;
if rel_ok
    Delta_rel = 100 * Delta_abs / C_mean(iref);    % [%]
else
    Delta_rel = nan(n, 1);
    warning(['Mean traffic concentration of the reference (%.2e ug/m3) is below %.0e ug/m3: ', ...
             'relative variations are meaningless and are not computed.'], ...
             C_mean(iref), ref_floor);
end
%change in the cyclist's TOTAL dose w.r.t. the reference [%]
Delta_tot_dose = 100 * (M_tot_cyc - M_tot_cyc(iref)) / M_tot_cyc(iref); 
%% 5. RESULTS TABLE

results = table(name_id, sc_name, family, descr, ...
    C_mean, C_med, C_p95, C_max, C_max1, Delta_abs, Delta_rel, pct_above_ref, ...
    M_tot_cyc, M_tr_cyc, M_tr_cyc_km, tr_share_cyc, Delta_tot_dose, ...
    M_tot_rest, M_tr_rest, tr_share_rest, ...
    'VariableNames', { ...
    'Scenario', 'Name', 'Family', 'Changed_parameters', ...
    'Traffic_mean_ugm3', 'Traffic_median_ugm3', 'Traffic_P95_ugm3', ...
    'Traffic_max_ugm3', 'Traffic_max_1min_ugm3', ...
    'Delta_traffic_mean_ugm3', 'Delta_traffic_mean_percent', ...
    'Time_total_above_ref_level_percent', ...
    'Dose_total_cyclist_ug', 'Dose_traffic_cyclist_ug', ...
    'Dose_traffic_cyclist_ug_per_km', 'Traffic_share_cyclist_percent', ...
    'Delta_total_dose_cyclist_percent', ...
    'Dose_total_rest_ug', 'Dose_traffic_rest_ug', 'Traffic_share_rest_percent'});

writetable(results, fullfile(results_dir, 'comparison_results.csv'));

fprintf('\n===== SUMMARY (traffic contribution) =====\n');
disp(results(:, {'Scenario', 'Family', 'Traffic_mean_ugm3', 'Traffic_P95_ugm3', ...
                 'Traffic_max_1min_ugm3', 'Dose_traffic_cyclist_ug', ...
                 'Traffic_share_cyclist_percent', 'Delta_traffic_mean_percent'}));

%% 6. FIGURES

% Colours per family
fams     = unique(family, 'stable');
cmap     = lines(numel(fams));
cmap(fams == "Reference", :) = [0.3 0.3 0.3];
[~, fam_idx] = ismember(family, fams);
bar_colors   = cmap(fam_idx, :);

fig_list = {};   % {handle, name} pairs, used for the export

% ---------- Fig 1: mean traffic concentration per scenario ----------
f1 = figure('Name', 'Mean traffic concentration', 'Color', 'w', ...
            'Position', [50 50 1400 700]);
b = bar(1:n, C_mean, 'FaceColor', 'flat');
b.CData = bar_colors;
hold on;
pos = C_mean(C_mean > 0);
% Log scale if the values span more than 2 orders of magnitude (otherwise the small bars are invisible)
if ~isempty(pos) && max(pos) / min(pos) > 100
    set(gca, 'YScale', 'log');
end
for i = 1:n
    if C_mean(i) > 0
        text(i, C_mean(i), sprintf('%.2g', C_mean(i)), ...
            'HorizontalAlignment', 'center', 'VerticalAlignment', 'bottom', ...
            'FontSize', 7);
    end
end
xticks(1:n); xticklabels(label); xtickangle(60);
set(gca, 'FontSize', 7);
ylabel('Mean NO_2 concentration due to traffic [\mug/m^3]');
title('Traffic contribution to the NO_2 concentration at the cyclist', ...
      'FontSize', 11);
family_legend(fams, cmap);
style_axes(gca);
fig_list(end+1, :) = {f1, 'fig_01_mean_traffic_concentration'};

% ---------- Fig 2: tornado ----------
% Background-only scenarios are excluded: they do not change the traffic contribution
idx = find((1:n)' ~= iref & family ~= "Background");
if ~isempty(idx)
    % Relative change if the reference is large enough (ref_floor), absolute otherwise
    if rel_ok
        val = Delta_rel;
        xlab = 'Change in mean traffic concentration vs reference [%]';
    else
        val = Delta_abs;
        xlab = 'Change in mean traffic concentration vs reference [\mug/m^3]';
    end
    [~, o] = sort(abs(val(idx)), 'ascend');   % largest effect on top
    idx = idx(o);

    f2 = figure('Name', 'Tornado', 'Color', 'w', ...
                'Position', [50 50 1200 800]);
    bh = barh(1:numel(idx), val(idx), 'FaceColor', 'flat');
    bh.CData = bar_colors(idx, :);
    hold on;
    plot([0 0], [0.5 numel(idx) + 0.5], 'k-', 'LineWidth', 1);
    yticks(1:numel(idx)); yticklabels(label(idx));
    set(gca, 'FontSize', 9);
    xlabel(xlab);
    shown = ismember(fams, family(idx));   % only families that have a bar
    family_legend(fams(shown), cmap(shown, :));
    style_axes(gca);
    fig_list(end+1, :) = {f2, 'fig_02_tornado'};
end

% ---------- Selected scenarios for the time-series figures ----------
% Background-only scenarios are excluded: they do not change the traffic contribution
if isempty(ts_scenarios)
    cand = find(family ~= "Background");
    [~, imx] = max(C_mean(cand));
    [~, imn] = min(C_mean(cand));
    sel = unique([iref; cand(imx); cand(imn)], 'stable');
else
    [tf, sel] = ismember(string(ts_scenarios(:)), name_id);
    if ~all(tf), error('Unknown scenario in ts_scenarios.'); end
end

% ---------- Fig 3: time series ----------
f3 = figure('Name', 'Time series', 'Color', 'w', ...
            'Position', [50 50 1100 600]);
hold on;
for k = sel.'
    plot(ts{k}.t / 60, ts{k}.Ct_avg, 'LineWidth', 1.5, 'DisplayName', char(label(k)));
end
xlabel('Time [min]');
ylabel('NO_2 from traffic [\mug/m^3]');
title(sprintf('Traffic contribution (%d-s moving average)', window_s));
legend('Location', 'best', 'Interpreter', 'none');
xlim([0, max(ts{iref}.t) / 60]);
style_axes(gca);
fig_list(end+1, :) = {f3, 'fig_03_time_series'};

% ---------- Fig 4: distribution of the moving means ----------
f4 = figure('Name', 'Distribution', 'Color', 'w', ...
            'Position', [50 50 1100 600]);
hold on;
for k = sel.'
    x = sort(ts{k}.Ct_avg);
    plot(x, 100 * (1:numel(x)).' / numel(x), 'LineWidth', 1.5, 'DisplayName', char(label(k)));
end
xlabel(sprintf('NO_2 from traffic, %d-s moving average [\\mug/m^3]', window_s));
ylabel('Cumulative share of time [%]');
title('Distribution of the traffic contribution');
legend('Location', 'southeast', 'Interpreter', 'none');
style_axes(gca);
fig_list(end+1, :) = {f4, 'fig_04_distribution'};

% ---------- Fig 5: cumulative traffic dose ----------
% Dashed: reference scenario for a person at rest (same concentration, lower breathing rate)
f5 = figure('Name', 'Cumulative dose', 'Color', 'w', ...
            'Position', [50 50 1100 600]);
hold on;
for k = sel.'
    Qk = eff{k}.Q_BREATH;
    plot(ts{k}.t / 60, cumtrapz(ts{k}.t, ts{k}.Ct * Qk), 'LineWidth', 1.5, ...
         'DisplayName', ['Cyclist - ' char(label(k))]);
end
Qr = eff{iref}.Q_BREATH_REST;
plot(ts{iref}.t / 60, cumtrapz(ts{iref}.t, ts{iref}.Ct * Qr), 'k--', 'LineWidth', 1.5, ...
     'DisplayName', ['At rest - ' char(label(iref))]);
xlabel('Time [min]');
ylabel('Cumulative inhaled NO_2 dose from traffic [\mug]');
title('Build-up of the traffic-attributable dose');
legend('Location', 'northwest', 'Interpreter', 'none');
style_axes(gca);
fig_list(end+1, :) = {f5, 'fig_05_cumulative_dose'};

% ---------- Fig 6: concentration vs lateral distance ----------
% Needs at least 3 points to draw a curve; the console message below gives the overall variation
m_lat = ((family == "Lateral distance") | ((1:n)' == iref)) & ~isnan(d_same);
if sum(m_lat) >= 3
    [dsort, o] = sort(d_same(m_lat));
    Cl = C_mean(m_lat);  Cl = Cl(o);
    f6 = figure('Name', 'Lateral distance', 'Color', 'w', ...
                'Position', [50 50 900 600]);
    plot(dsort, Cl, '-o', 'LineWidth', 1.8, 'MarkerFaceColor', 'auto');
    xlabel('Distance cyclist - nearest same-direction lane [m]');
    ylabel('Mean NO_2 concentration due to traffic [\mug/m^3]');
    title('Influence of the lateral distance to traffic');
    style_axes(gca);
    fig_list(end+1, :) = {f6, 'fig_06_lateral_distance'};
    if Cl(end) > 0 && Cl(1) > ref_floor
        fprintf('\nTraffic concentration between %.1f m and %.1f m: %+.1f %%\n', ...
                dsort(1), dsort(end), 100 * (Cl(end) - Cl(1)) / Cl(1));
    end
else
    fprintf('\n(Fig 06 skipped: fewer than 3 lateral-distance scenarios.)\n');
end

% ---------- Fig 7: concentration vs wind direction ----------
% Fig 7 needs scenarios that differ from the reference ONLY by the wind direction.
% The wind speed sweep also changes only WIND_X/WIND_Y (same angle, other speed),
% so it is excluded by requiring the reference wind speed (1 % tolerance).
V = cellfun(@(q) q.V_WIND, eff);
m_wd = (only_wind & abs(V - V(iref)) <= 0.01 * V(iref)) | ((1:n)' == iref);
if sum(m_wd) >= 4
    [th, o] = sort(wind_from(m_wd));
    Cw = C_mean(m_wd);  Cw = Cw(o);
    f7 = figure('Name', 'Wind direction', 'Color', 'w', ...
                'Position', [50 50 800 800]);
    polarplot(deg2rad([th; th(1)]), [Cw; Cw(1)], '-o', 'LineWidth', 1.8);
    pax = gca;
    pax.ThetaZeroLocation = 'top';
    pax.ThetaDir = 'clockwise';
    pax.FontSize = 12;
    
    fig_list(end+1, :) = {f7, 'fig_07_wind_direction'};
else
    fprintf('(Fig 07 skipped: fewer than 4 scenarios that change only the wind direction.)\n');
end

% ---------- Fig 8: total dose per km, background vs traffic ----------
% Stacked: background + traffic. The traffic part may be invisible if it is negligible.
f8 = figure('Name', 'Dose per km', 'Color', 'w', ...
            'Position', [50 50 1400 700]);
bar(1:n, [M_bg_cyc ./ dist_km, M_tr_cyc_km], 'stacked');
xticks(1:n); xticklabels(label); xtickangle(60);
set(gca, 'FontSize', 7);
ylabel('Inhaled NO_2 dose per km cycled [\mug/km]');
title('Cyclist: inhaled dose per km, background vs traffic');
legend('Background', 'Traffic', 'Location', 'best');
style_axes(gca);
fig_list(end+1, :) = {f8, 'fig_08_dose_per_km'};

%% 7. EXPORT THE FIGURES

if export_figs
    out_dirs = {fig_dir, results_fig_dir};
    for d = 1:numel(out_dirs)
        if ~isfolder(out_dirs{d}), mkdir(out_dirs{d}); end
        for k = 1:size(fig_list, 1)
            save_figure(fig_list{k, 1}, fullfile(out_dirs{d}, fig_list{k, 2}), fig_dpi);
        end
        fprintf('\n%d figures saved in %s\n', size(fig_list, 1), out_dirs{d});
    end
end
%% ============================================================
%  LOCAL FUNCTIONS
% ============================================================

function [q, changed] = apply_scenario(p, sc)
    % APPLY_SCENARIO  Effective parameters of one scenario.
    %   Defaults (p) overridden by the fields of the scenario (sc), with the same
    %   logic as export_to_c.m so that MATLAB and the C code use the same values.
    %
    %   Inputs
    %     p       : struct of default parameters (output of parameters())
    %     sc      : scenario struct ('name' + the parameters it replaces) 
    %   Returns
    %     q       : struct of effective parameters (V_WIND recomputed)
    %     changed : cell array of the field names whose value really differs from p
    q = p;
    fields = setdiff(fieldnames(sc), {'name'});
    changed = {};
    for k = 1:numel(fields)
        f = fields{k};
        if ~isfield(p, f) || ~isequal(p.(f), sc.(f))
            changed{end+1} = f; %#ok<AGROW>
        end
        q.(f) = sc.(f);
    end
    % V_WIND must follow WIND_X / WIND_Y (as in export_to_c.m)
    q.V_WIND = hypot(q.WIND_X, q.WIND_Y);
end

function [lx, ld] = get_lanes(q)
    % GET_LANES  Lane positions and directions of a scenario.
    %   Uses q.LANES_X / q.LANES_DIR if the scenario defines them, else 2 lanes:
    %   X_CAR_SAME_DIR (+1) and X_CAR_OPPOSITE (-1). Same logic as export_to_c.m.
    %   Input  q  : effective parameters (apply_scenario)
    %   Returns lx : lane positions across the road [m] (row vector)
    %           ld : directions, +1 same as the cyclist, -1 oncoming (row vector)
    if isfield(q, 'LANES_X')
        lx = q.LANES_X(:).';
        ld = q.LANES_DIR(:).';
    else
        lx = [q.X_CAR_SAME_DIR, q.X_CAR_OPPOSITE];
        ld = [1, -1];
    end
end

function fam = family_of(changed)
    % FAMILY_OF  Family of a scenario, deduced from the parameters it changes.
    %   No change -> "Reference"; one family -> that family; several -> "Combined";
    %   parameter missing from the table below -> "Other".
    %   To add a parameter or a family, edit the table only.
    %   Input  changed : cell array of field names (apply_scenario)
    %   Return fam     : string
    if isempty(changed)
        fam = "Reference";
        return;
    end
    map = {
        'WIND_X',         'Wind / stability'
        'WIND_Y',         'Wind / stability'
        'V_WIND',         'Wind / stability'
        'STAB',           'Wind / stability'
        'HM',             'Mixing height'
        'DIESEL_SHARE',   'Fleet'
        'E_NOX_PETROL',   'Fleet'
        'E_NOX_DIESEL',   'Fleet'
        'F_NO2_PETROL',   'Fleet'
        'F_NO2_DIESEL',   'Fleet'
        'C_BACKGROUND',   'Background'
        'X_CAR_SAME_DIR', 'Lateral distance'
        'X_CAR_OPPOSITE', 'Lateral distance'
        'X_CYCLIST_0',    'Lateral distance'
        'X_VELO',         'Lateral distance'
        'TJM',            'Traffic / road'
        'LANES_X',        'Traffic / road'
        'LANES_DIR',      'Traffic / road'
        'V_CAR',          'Speeds'
        'V_CYCLIST',      'Speeds'
        'DISTANCE_MIN',   'Minimum distance (wake cut-off)'
        'Q_BREATH',       'Breathing'
        'Q_BREATH_REST',  'Breathing'
    };
    fams = strings(0, 1);
    for k = 1:numel(changed)
        [tf, loc] = ismember(changed{k}, map(:, 1));
        if tf
            fams(end+1, 1) = string(map{loc, 2}); %#ok<AGROW>
        else
            fams(end+1, 1) = "Other"; %#ok<AGROW>
        end
    end
    fams = unique(fams);
    if numel(fams) == 1
        fam = fams;
    else
        fam = "Combined";
    end
end

function s = describe_changes(sc, changed)
    % Text such as "WIND_X=2.5, WIND_Y=-6, STAB=B"
    if isempty(changed)
        s = "defaults";
        return;
    end
    parts = strings(1, numel(changed));
    for k = 1:numel(changed)
        v = sc.(changed{k});
        if ischar(v)
            vs = v;
        else
            vs = mat2str(v, 4);
        end
        parts(k) = sprintf('%s=%s', changed{k}, vs);
    end
    s = strjoin(parts, ', ');
end

function v = percentile(x, pct)
    % PERCENTILE  Percentile with linear interpolation between sorted values.
    %   Same definition as numpy.percentile (default)
    %   Inputs  x : data vector;  pct : percentile in [0, 100]
    %   Return  v : value, in the unit of x
    x = sort(x(:));
    pos = 1 + (numel(x) - 1) * pct / 100;
    lo = floor(pos);
    hi = ceil(pos);
    v = x(lo) + (pos - lo) * (x(hi) - x(lo));
end

function family_legend(fams, cmap)
    % Legend with one entry per family (bars have a single colour array)
    h = gobjects(numel(fams), 1);
    for k = 1:numel(fams)
        h(k) = patch('XData', NaN, 'YData', NaN, 'FaceColor', cmap(k, :), ...
                     'DisplayName', char(fams(k)));
    end
    legend(h, 'Location', 'northeastoutside');
end

function style_axes(ax)
    % Common look for all figures
    grid(ax, 'on');
    box(ax, 'on');
    set(ax, 'FontSize', 12, 'TickLabelInterpreter', 'none');
end