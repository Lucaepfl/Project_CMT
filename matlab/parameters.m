function p = parameters()
<<<<<<< HEAD

    % =====================================================================
    % Parameters to run our simulation
    % (Must match params.c values exactly!)
    % =====================================================================

    % --- General ---
    p.SIMULATION_DURATION = 600;    % Total time [s] (10 minutes for C simulation)
    p.TIME_STEP = 0.1;              % Time step [s] (fine because the bike crosses the puff in ~1-2s)
    p.t = 0:p.TIME_STEP:p.SIMULATION_DURATION; 

    % --- Traffic ---
    p.V_CYCLIST = 5.0;              % Cyclist speed [m/s] (18 km/h)
    p.V_CAR = 12.5;                 % Car speed [m/s] (45 km/h)
    p.X_CAR_OPPOSITE = 5.0;         % Lateral distance to the oncoming traffic lane [m]
    
    % Time between cars [s]. 
    % Originally 15s. Reduced to 5s to simulate a more continuous traffic flow 
    % (or 0.5s in the C code to simulate a dense urban flow).
    p.TAUX_DEPASSEMENT = 5.0;       
    
    p.N_CARS = floor(p.SIMULATION_DURATION / p.TAUX_DEPASSEMENT); % Number of cars

    % --- Wind ---
    % Wind decomposition for NNW wind (approx. 337.5°).
    % Total wind speed ~3.33 m/s (12 km/h).
    % WIND_X: blowing from West to East (positive X)
    % WIND_Y: blowing from North to South (negative Y, opposing the car)
    p.WIND_X = 1.27;                % [m/s] 3.33 * sin(22.5°) -> lateral drift
    p.WIND_Y = -3.08;               % [m/s] 3.33 * cos(22.5°) -> headwind (slows the puff)

    % --- Cyclist ---
    p.Q_BREATH = 29.1 / 1000 / 60;  % Breathing rate [m^3/s] (29.1 L/min, Zuurbier et al., 2009)
    p.X_CYCLIST_0 = 0.0;            % Starting lateral position [m]

    % --- Puff Model ---
    % Minimum distance (on the Y-axis) for the puff to be fully formed [m].
    % This threshold ensures the Gaussian model is applied only outside the vehicle wake.
    p.DISTANCE_MIN = 50.0;          
    p.D_MIN = 50.0;                 % Minimum distance ahead [m]
    p.D_MAX = 100.0;                % Maximum distance ahead [m]

    % --- Environment ---
    p.C_BACKGROUND = 20.0;          % Background concentration [µg/m^3] (Vaud'Air network data)
    
    % Mixing height for the Swiss Plateau (Payerne).
    % Source: Collaud Coen et al. (2014), ACP. The planetary boundary layer height 
    % ranges from 500-1200 m in winter to 1000-2000 m in summer. A value of 1000 m 
    % is used here as a representative baseline.
    p.HM = 1000.0;                  
    
    p.TJM = 15000.0;                % Daily traffic [veh/day]
    
    % NOx emission limit, in mg/(km * vehicle). 
    % (Euro 6 diesel: 80, petrol: 60). TO CITE.
    p.E_NOX = 80.0;                 
    
    % Fraction of NOx emitted directly as NO2 (Euro 6) (dimensionless).
    % Source: NAEI (2026).
    p.F_NO2 = 0.05;                 


    % =====================================================================
    % SCENARIO DEFINITIONS (for sensitivity analysis)
    % To run a scenario, copy the desired value into the base parameter above.
    % =====================================================================
    
    % --- Wind Scenarios ---
    
    % --- Lateral Distance Scenarios (X_CYCLIST_0) ---
    
    % --- Breathing Rate Scenarios ---
    
    % --- Traffic Scenarios ---
    p.scenario.TAUX_DEPASSEMENT_LOW = 15.0;  % Low traffic [s]
    p.scenario.TAUX_DEPASSEMENT_HIGH = 3.0;  % High traffic [s]

end
=======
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

    
>>>>>>> 50ec843f93deedd472f088093d9764a6fdde2d7d
