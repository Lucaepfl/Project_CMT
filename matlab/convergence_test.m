%% convergence_test.m : sensitivity of the inhaled dose to the time steps (method detailed in RAMASWAMI, 2005, p.210)
clear; clc; close all;
p = parameters();
Q = p.Q_BREATH;

ids = 26:30;                 % coarse -> fine (each step divided by 2)
n = numel(ids);
dt = zeros(n,1); dt_em = zeros(n,1);
M_traf = zeros(n,1); M_tot = zeros(n,1); Cmax = zeros(n,1);

for i = 1:n
    sc = p.scenarios{ids(i) + 1};
    T  = readtable(fullfile('Results', sprintf('scenario_%02d.csv', ids(i))));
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
writetable(R, fullfile('Results', 'convergence_dt.csv'));

figure;
subplot(1,2,1);
semilogx(dt, M_traf, 'o-'); grid on; set(gca, 'XDir', 'reverse');
xlabel('\Delta t_{sim} [s]'); ylabel('M_{traffic} [\mug]');
subplot(1,2,2);
loglog(dt(2:end), chg_M(2:end), 'o-', dt(2:end), chg_C(2:end), 's-'); grid on;
xlabel('\Delta t_{sim} [s]'); ylabel('relative change vs previous step');
legend('M_{traffic}', 'C_{max}');