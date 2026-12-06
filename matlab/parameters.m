function p = parameters()

    % =====================================================================
    % Parameters to run our simulation
    % (Must match params.c values exactly!)
    % =====================================================================

    % --- General ---
    p.SIMULATION_DURATION = 3600;       % Total time [s] (60 minutes for C simulation)
            % The choice of a 1-hour session allows us to compare the cyclist's exposure 
            % to that of a person at rest over a standard commute duration, as specified 
            % in our research question.
    p.TIME_STEP = 0.5;                  % Time step [s] (fine because the bike crosses the puff in ~1-2s)
    p.t = 0:p.TIME_STEP:p.SIMULATION_DURATION; 

    % --- Traffic ---
    p.V_CYCLIST = 5.0;                  % Cyclist speed [m/s] (18 km/h)
    p.V_CAR = 12.5;                     % Car speed [m/s] (45 km/h)
    p.X_CAR_SAME_DIR = 0.0;             % Lateral position of Lane 1 (same direction) [m]
    p.X_CAR_OPPOSITE = 5.0;             % Lateral position of Lane 2 (oncoming traffic) [m]
    p.Z_EXHAUST = 0.5;                  % Tailpipe emission height above ground [m]
    p.TJM = 15000.0;                    % Daily traffic [veh/day]

    % Time between cars [s] (used in discrete overtaking scenarios)
        
    p.OVERTAKING_RATE = 5.0;       
    p.N_CARS = floor(p.SIMULATION_DURATION / p.OVERTAKING_RATE); % Number of cars

    % --- Wind ---
    % Wind decomposition for NNW wind (approx. 337.5°).
    % Total wind speed ~3.33 m/s (12 km/h).
    % WIND_X: blowing from West to East (positive X)
    % WIND_Y: blowing from North to South (negative Y, opposing the car)
    p.V_WIND = 3.33;
    p.WIND_X = 1.27;                    % [m/s] 3.33 * sin(22.5°) -> lateral drift
    p.WIND_Y = -3.08;                   % [m/s] 3.33 * cos(22.5°) -> headwind (slows the puff)

    % --- Cyclist ---
    p.Q_BREATH = 29.1 / 1000 / 60;      % Breathing rate [m^3/s] (29.1 L/min, Zuurbier et al., 2009)
    p.X_CYCLIST_0 = 0.0;                % Starting lateral position [m]
    p.X_VELO = 1.0;                     % Lateral offset of the cyclist from Lane 1 (+X is East) [m]
    p.Z_CYCLIST = 1.5;                  % Cyclist breathing/head height above ground [m]
   
    % --- Person at rest ---
    p.Q_BREATH_REST = 15 / 1000 / 60;   %Standard breathing rate person at rest (SOURCE ?)


    % --- Emissions ---
    % NOx emission limit, in mg/(km * vehicle). 
    % (Euro 6 : 80). Source : Petersen (1975).
    p.E_NOX = 80.0;    
                 
    % Fraction of NOx emitted directly as NO2 (Euro 6) (dimensionless).
    % Source: NAEI (2026).
    p.F_NO2 = 0.05;                 

    % --- Puff Model ---
    % Minimum distance (on the X-Y-horizontal plane) for the puff to be fully formed [m].
    % This threshold ensures the Gaussian model is applied only outside the vehicle wake.
    p.DISTANCE_MIN = 50.0;          
  

    % We emit a puff every 1 second to represent a continuous, dense traffic flow.
    % The R package 'puff' uses a default puff emission interval (puff_dt) of 1 second (Jia et al., 2025),
    % which is also consistent with the temporal resolution needed to capture variations in near-field
    % atmospheric transport (Jia et al., 2026, Scientific Reports).
    p.DT_EMISSION = 1.0;                % Interval between two puffs emitted by one vehicle [s]

    % Maximum puff lifetime [s]. Puffs older than this are removed.
    % Jia et al. (2025) use a default puff_duration of 1200 s; we use 120 s
    % because the cyclist moves away from the puff, so older puffs contribute
    % negligibly to the concentration at his position.
    p.AGE_MAX = 120.0;                  % [s]

    % Half-width of the spatial window around the cyclist [m].
    % Vehicles within [y_cyclist - HALF_WINDOW, y_cyclist + HALF_WINDOW]
    % are allowed to emit puffs. Vehicles farther away produce puffs too
    % diluted to contribute significantly.
    p.HALF_WINDOW = 250.0;              % [m]


    % --- Environment ---
    p.C_BACKGROUND = 20.0;              % Background concentration [µg/m^3] (Vaud'Air network data)
    
    % Mixing height for the Swiss Plateau (Payerne).
    % Source: Collaud Coen et al. (2014), ACP. The planetary boundary layer height 
    % ranges from 500-1200 m in winter to 1000-2000 m in summer. A value of 1000 m 
    % is used here as a representative baseline.
    p.HM = 1000.0;                  

    % =====================================================================
    % SCENARIO DEFINITIONS (for sensitivity analysis)
    % =====================================================================
    
    % --- Wind Scenarios ---
    
    % --- Lateral Distance Scenarios (X_CYCLIST_0) ---
    
    % --- Breathing Rate Scenarios ---
    
    % --- Traffic Scenarios ---

end