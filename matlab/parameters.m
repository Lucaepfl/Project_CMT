function p = parameters()
    %Simulation
    p.T=3600;   %Simulation duration 
    p.dt = 1;   %Time step
    p.t = 0:p.dt:p.T; 

    % Cyclist
    p.v_cyclist = 5;              % Cycling speed [m/s]
    p.Q_breath = 29.1 / 1000 / 60; % Ventilation [m^3/s]
    p.x_cyclist_0 =0;

    % Traffic
    p.v_car = 13.9;   % Car speed [m/s]
    p.dt_car = 5;     % Average time between cars [s]

    % Puff model
    p.d_min = 50;   % Minimum distance ahead [m]
    p.d_max = 100;  % Maximum distance ahead [m]

    % Background concentration
    p.C_background = 20; % Background concentration [ug/m^3]

    % Cars
    p.v_car = 13.9;           % Car speed [m/s] (50 km/h)
    p.headway = 5;            % Time between consecutive cars [s]

    % Distance interval of interest
    p.d_min = 50;             % Minimum distance ahead [m]
    p.d_max = 100;            % Maximum distance ahead [m]

    % Number of cars during the simulation
    p.N_cars = floor(p.T / p.headway);

end

    