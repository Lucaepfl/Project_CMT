clear;
clc;
close all;

% Load simulation parameters
p = parameters();


%% 2. INITIAL CONDITIONS

% Cyclist position
x_cyclist = p.x_cyclist_0 + p.v_cyclist * p.t;

% Initial positions of the cars
% Each car starts behind the cyclist

car_ID = (1:p.N_cars)';

x_car_0 = -p.v_car * p.headway * car_ID;

% Relative position of every car over time
% Each row represents one car
% Each column represents one time step

x_car = x_car_0 + p.v_car * p.t;

%% 3. CALCULATE DISTANCE BETWEEN CARS AND CYCLIST

% Positive distance = car is ahead of cyclist
% Negative distance = car is behind cyclist

distance = x_car - x_cyclist;

% Identify when each car is between 50 and 100 m ahead

in_zone = (distance >= p.d_min)

%% 4. IDENTIFY THE TIME INTERVALS

% Relative speed between car and cyclist
v_relative = p.v_car - p.v_cyclist;

if v_relative <= 0
    error('Cars must travel faster than the cyclist.');
end

% Analytical entry and exit times for each car
t_enter = (p.d_min - x_car_0) / v_relative;

% Cars that enter the zone during the simulation
valid_cars = (t_enter <= p.T)

fprintf('\n========== SIMULATION RESULTS ==========\n');

fprintf('Number of cars simulated: %d\n', p.N_cars);
fprintf('Cars entering the +50 m zone: %d\n', ...
    sum(valid_cars));

fprintf('\nFirst 8 cars:\n');

for i = 1:min(8,p.N_cars)

    fprintf('Car %d: enters at %.1f s \n',i, t_enter(i));

end

%% 5. GRAPH 1: POSITIONS OF CYCLIST AND CARS

% For readability, display only the first 8 cars
N_display = min(8,p.N_cars);

% Focus on the first 80 seconds
t_plot = p.t <= 80;

figure('Name','Vehicle positions');

plot(p.t(t_plot), x_cyclist(t_plot), ...
    'k', 'LineWidth', 2);

hold on;

for i = 1:N_display

    plot(p.t(t_plot), x_car(i,t_plot), ...
        'LineWidth', 1.2);

end

xlabel('Time [s]');
ylabel('Position along road [m]');

title('Cyclist and car positions over time');

legend_entries = ["Cyclist", "Car " + (1:N_display)];
legend(legend_entries, 'Location', 'northwest');

grid on;
hold off;


%% 6. GRAPH 2: DISTANCE BETWEEN CARS AND CYCLIST

figure('Name','Relative distances');

% Display the 50-100 m zone
yline(p.d_min, '--r', '50 m');

hold on;

for i = 1:N_display

    plot(p.t(t_plot), distance(i,t_plot), ...
        'LineWidth', 1.2);

end

xlabel('Time [s]');
ylabel('Distance from cyclist [m]');

title('Relative distance between cars and cyclist');

grid on;
hold off;


%% 7. GRAPH 3: CARS MORE THAN 50 m AHEAD

figure('Name','Cars in exposure zone');

hold on;

for i = 1:p.N_cars

    if valid_cars(i)

        % Start of the exposure interval
        t_start = max(0,t_enter(i));

        % End of simulation
        t_end = p.T;

        plot([t_start t_end], [i i], ...
            'b', 'LineWidth', 2);

    end

end

xlabel('Time [s]');
ylabel('Car number');

title('Cars located more than 50 m ahead of cyclist');

xlim([0 p.T]);
ylim([0 p.N_cars+1]);

grid on;
hold off;


%% 8. CHECK THE FIRST CAR

figure('Name','First car - distance check');

plot(p.t, distance(1,:), ...
    'k', 'LineWidth', 2);

hold on;

yline(p.d_min, '--r', '50 m');

xline(t_enter(1), '--b', 'Zone entry');

xlabel('Time [s]');
ylabel('Distance [m]');

title('First car: verification of the exposure threshold');

grid on;
hold off;