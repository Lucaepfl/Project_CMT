%% ============================================================
%  convergence_test.m
%  CMT project - MATLAB post-processing: time-step convergence
%
%  Purpose : sensitivity of the inhaled traffic dose and of the peak
%            concentration to the time steps (TIME_STEP, DT_EMISSION),
%            each step being divided by 2 from one scenario to the next
%            (scenarios 27 to 31). Gives the relative change between
%            refinements and the observed order of convergence
%            (method detailed in RAMASWAMI, 2005, p.210).
%  Usage   : run the C simulations of scenarios 27 to 31 first (see README),
%            then run this script. Any working directory works (paths are
%            relative to this file).
%  Input   : Results/simulation_output/scenario_XX.csv (XX = 27..31), parameters.m,
%            calculate_dose.m
%  Output  : Results/convergence_dt.csv, docs/figures/fig_convergence_dt.png
%             and results/figures/fig_convergence_dt.png
%  Requires: MATLAB R2017b+, save_figure.m
%  Units   : concentrations [ug/m^3], doses [ug], times [s]
%  Naming  : M = inhaled mass (dose), C = concentration,
%            traf = traffic, tot = total, dt = simulation time step,
%            dt_em = emission time step, chg = relative change
%  AI use  : written with Claude (Anthropic) on the basis of RAMASWAMI method; reviewed by the team.
% ============================================================
clear; clc; close all;

export_figs = true;             % save figures to docs/figures/
fig_dpi     = 300;
script_dir  = fileparts(mfilename('fullpath'));
fig_dir     = fullfile(fileparts(script_dir), 'docs', 'figures');

p = parameters();
Q = p.Q_BREATH;

ids = 27:31;                 % coarse -> fine (each step divided by 2)
n = numel(ids);
dt = zeros(n,1); dt_em = zeros(n,1);
M_traf = zeros(n,1); M_tot = zeros(n,1); Cmax = zeros(n,1);

for i = 1:n
    sc = p.scenarios{ids(i) + 1};
    T  = readtable(fullfile(script_dir, '..', 'Results', 'simulation_output', sprintf('scenario_%02d.csv', ids(i))));
    dt(i)    = sc.TIME_STEP;
    dt_em(i) = sc.DT_EMISSION;
    M_traf(i) = calculate_dose(T.time_s, T.C_traffic, Q);
    M_tot(i)  = calculate_dose(T.time_s, T.C_total,   Q);
    Cmax(i)   = max(T.C_traffic);
end

% Relative change between consecutive refinements
chg_M = [NaN; abs(diff(M_traf)) ./ M_traf(2:end)];
chg_C = [NaN; abs(diff(Cmax))   ./ Cmax(2:end)];

% Observed order (refinement ratio 2): p = log2(|M_h - M_h/2| / |M_h/2 - M_h/4|)
d = abs(diff(M_traf));
order = [NaN; NaN; log2(d(1:end-1) ./ d(2:end))];

R = table(dt, dt_em, M_traf, M_tot, Cmax, chg_M, chg_C, order);
disp(R);
writetable(R, fullfile(script_dir, '..', 'Results', 'simulation_output', 'convergence_dt.csv'));

f = figure('Name', 'Convergence in time step', 'Color', 'w', ...
           'Position', [100 100 1000 400]);
subplot(1,2,1);
semilogx(dt, M_traf, 'o-'); grid on; set(gca, 'XDir', 'reverse');
xlabel('\Delta t_{sim} [s]'); ylabel('M_{traffic} [\mug]');
subplot(1,2,2);
loglog(dt(2:end), chg_M(2:end), 'o-', dt(2:end), chg_C(2:end), 's-'); grid on;
xlabel('\Delta t_{sim} [s]'); ylabel('relative change vs previous step');
legend('M_{traffic}', 'C_{max}', 'Location', 'best');

if export_figs
    results_fig_dir = fullfile(fileparts(script_dir), 'results', 'figures');
    out_dirs = {fig_dir, results_fig_dir};
    for k = 1:numel(out_dirs)
        if ~isfolder(out_dirs{k}), mkdir(out_dirs{k}); end
        save_figure(f, fullfile(out_dirs{k}, 'fig_convergence_dt'), fig_dpi);
    end
end