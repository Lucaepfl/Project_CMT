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

    % Simulation time step [s].
    % Sources: Jia et al. (2025), Scientific Reports 15:18710, "Investigation of simulation parameters"
    %            (p. 9): the time step must be small enough for a puff to overlap itself between two
    %            evaluations, and higher speeds require a smaller step; the puff creation period must be
    %            an integer multiple of it (pp. 9-10).
    %          Ward et al. (2026), R package 'puff' v0.1.1, manual, simulate_sensor_mode (pp. 15-16):
    %            default sim_dt = 1 s, puff_dt must be an integer multiple of sim_dt.
    % Our choice: 0.1 s, because the cyclist crosses the puffs at ~8 m/s (relative speed), i.e. 0.8 m
    %   per step, which is smaller than the puff width (sigma_y ~ 1-2 m). This is an extension of the
    %   overlap criterion of Jia et al. (2025) (p. 9) to a moving receptor. 
    p.TIME_STEP = 0.1;                  % Time step [s]
    p.t = 0:p.TIME_STEP:p.SIMULATION_DURATION; 

    % --- Traffic ---
    p.V_CYCLIST = 5.0;                  % Cyclist speed [m/s] (18 km/h)
    p.V_CAR = 12.5;                     % Car speed [m/s] (45 km/h)
    p.X_CAR_SAME_DIR = 1.0;             % Lane 1 at x = 1 m (left of cyclist)
    p.X_CAR_OPPOSITE = 5.0;             % Lane 2 at x = 5 m (oncoming)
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
    p.X_VELO = 0.0;                     % Lateral offset of the cyclist from Lane 1 (+X is East) [m]
    p.Z_CYCLIST = 1.5;                  % Cyclist breathing/head height above ground [m]
   
    % --- Person at rest ---
    % --- Person at rest ---
    % Resting minute ventilation for an adult (sedentary/passive, awake).
    % Source: US EPA, Exposure Factors Handbook (2011), Chapter 6 "Inhalation Rates",
    %   Table 6-2 (Short-Term Exposure Values), "Sedentary/Passive":
    %   21-31 years: 4.2 L/min, 31-41 years: 4.3 L/min, 41-51 years: 4.8 L/min.
    % We use 4.3 L/min (31-41 years) as a representative value for the active
    % adult population (most urban cyclists are 20-40 years old).
    p.Q_BREATH_REST = 4.3 / 1000 / 60;   % [m^3/s] (4.3 L/min)
    
    % --- Emissions ---
    % Petrol (Euro 6): E_NOX_petrol = 60 mg/km, F_NO2_petrol = 0.043
    % Diesel (Euro 6): E_NOX_diesel = 80 mg/km, F_NO2_diesel = 0.245
    % Source: NAEI (2026), Primary NO2 Emission Factors for Road Vehicles, Base 2026 (v1.1,
    %   March 2026), UK National Atmospheric Emissions Inventory, sheet 'By Euro':
    %   Euro 6 petrol cars 0.043, Euro 6 diesel cars 0.245.
    p.E_NOX_PETROL = 60.0;      % [mg/(km*veh)]
    p.E_NOX_DIESEL = 80.0;      % [mg/(km*veh)]
    p.F_NO2_PETROL = 0.043;     % [-]
    p.F_NO2_DIESEL = 0.245;     % [-]

    % Fraction of diesel cars in the fleet (0 = 100% petrol, 1 = 100% diesel).
    % Default: 20% diesel (typical Swiss fleet mix, 2026).
    p.DIESEL_SHARE = 0.20;      % [-]

    % --- Puff Model ---
    % Minimum distance (on the X-Y-horizontal plane) for the puff to be fully formed [m].
    % This threshold ensures the Gaussian model is applied only outside the vehicle wake.
    p.DISTANCE_MIN = 50.0;          
  

    % Interval between two puffs emitted by one vehicle [s].
    % Sources: Jia et al. (2025), Scientific Reports 15:18710, "Investigation of simulation parameters"
    %            (p. 9): the puff creation period Delta_p controls how well discrete puffs approximate a
    %            continuous emission (smaller is better but costs more) and must be an integer multiple
    %            of the time step; default 1 s, sufficient for typical emission events (p. 10).
    %          Ward et al. (2026), R package 'puff' v0.1.1, manual, simulate_sensor_mode (p. 15):
    %            default puff_dt = 1 s.
    % Our choice: 0.2 s (= 2 time steps). One vehicle drives V_CAR * 0.2 = 2.5 m between two puffs, which
    %   is of the order of 2 * sigma_y of a young puff, the overlap criterion of Jia et al. (2025) (p. 9)
    %   applied to a moving source. 
    p.DT_EMISSION = 0.2;                % [s]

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

    % Initial puff size (effective, not the physical tailpipe diameter) [m].
    % Values: our own assumption, chosen within the range given by Tolløse & Sørensen (2025), GMD
    %   Discussions (preprint), Eq. 33 (p. 10), adapted from Hanna & Paine (1989):
    %   sigma_y0 = Delta_h / 3.5, sigma_z0 = Delta_h / 2, for Delta_h = 0.5 to 2 m:
    %   sigma_y0 = 0.14-0.57 m, sigma_z0 = 0.25-1.0 m. Delta_h itself is an assumption (in that paper
    %   it is the plume rise of a stack).
    % Analogy: Scire et al. (2000), CALPUFF User's Guide, Section 2.2.3 (p. 2-37): user-specified
    %   initial dispersion coefficients sigma_yo and sigma_zo for volume sources.
    p.SIGMA_Y0 = 0.4;                   % [m]
    p.SIGMA_Z0 = 0.4;                   % [m]

    % Source: Scire et al. (1984), MESOPUFF II, Table 6 (p. 28). Columns: a_y, b_y, a_z, b_z.
    p.STAB = 'D';                       % default class neutral
    p.STAB_CLASSES = 'ABCDEF';
    p.STAB_COEFFS = [   0.36  0.9 0.00023 2.10;    % A
                        0.25  0.9 0.058   1.09;    % B
                        0.19  0.9 0.11    0.91;    % C
                        0.13  0.9 0.57    0.58;    % D
                        0.096 0.9 0.85    0.47;    % E
                        0.063 0.9 0.77    0.42     % F
                    ];   

    % Mixing height for the Swiss Plateau (Payerne).
    % Source: Collaud Coen et al. (2014), ACP. The planetary boundary layer height 
    % ranges from 500-1200 m in winter to 1000-2000 m in summer. A value of 1000 m 
    % is used here as a representative baseline.
    p.HM = 1000.0;                  

    % --- Environment ---
    p.C_BACKGROUND = 20.0;              % Background concentration [µg/m^3] (Vaud'Air network data)
    
    % =====================================================================
    % SCENARIO DEFINITIONS (for sensitivity analysis)
    % =====================================================================

    % Each scenario overrides the default parameters. Fields not specified
    % use the default value (defined above).

    % Naming convention:
    %   00 = standard (20% diesel)
    %   01 = strong wind (20% diesel)
    %   02 = weak wind (20% diesel)
    %   03 = diesel-heavy fleet (30% diesel)
    %   04 = evening (20% diesel, C_background = 24)
    %   05 = morning (20% diesel, C_background = 25)
    %   06 = midday (20% diesel, C_background = 14)
    %   07 = close pass (20% diesel, X_CAR_SAME_DIR = 0.5)
    %   08 = far pass (20% diesel, X_CAR_SAME_DIR = 2.0)
    %   09 = artery, 4 lanes (20% diesel, TJM = 35000)

    p.scenarios = {
        struct('name', 'standard',    'WIND_X', 1.27, 'WIND_Y', -3.08, 'C_BACKGROUND', 20);
        struct('name', 'strong_wind', 'WIND_X', 2.5,  'WIND_Y', -6.0,  'C_BACKGROUND', 20, 'STAB', 'B');
        struct('name', 'weak_wind',   'WIND_X', 0.5,  'WIND_Y', -1.2,  'C_BACKGROUND', 20, 'STAB', 'E');
        struct('name', 'diesel_heavy','WIND_X', 1.27, 'WIND_Y', -3.08, 'C_BACKGROUND', 20, 'DIESEL_SHARE', 0.30);
        struct('name', 'evening',     'WIND_X', 1.27, 'WIND_Y', -3.08, 'C_BACKGROUND', 24);
        struct('name', 'morning',     'WIND_X', 1.27, 'WIND_Y', -3.08, 'C_BACKGROUND', 25);
        struct('name', 'midday',      'WIND_X', 1.27, 'WIND_Y', -3.08, 'C_BACKGROUND', 14);
        struct('name', 'close_pass',  'WIND_X', 1.27, 'WIND_Y', -3.08, 'C_BACKGROUND', 20, 'X_CAR_SAME_DIR', 0.5, 'X_CAR_OPPOSITE', 4.5);
        struct('name', 'far_pass',    'WIND_X', 1.27, 'WIND_Y', -3.08, 'C_BACKGROUND', 20, 'X_CAR_SAME_DIR', 2.0, 'X_CAR_OPPOSITE', 6.0);
        struct('name', 'artery_4_lanes', 'WIND_X', 1.27, 'WIND_Y', -3.08, 'C_BACKGROUND', 20, 'TJM', 35000, 'LANES_X', [1, 3.5, 6, 8.5], 'LANES_DIR', [1, 1, -1, -1]);
    };
% --- Convergence scenarios (IDs 10-14): same as 'standard', refined steps ---
% DT_EMISSION must stay an integer multiple of TIME_STEP.
% Duration reduced to 600 s to keep run times reasonable.
conv_steps = [0.4 0.8; 0.2 0.4; 0.1 0.2; 0.05 0.1; 0.025 0.05];  % [TIME_STEP, DT_EMISSION]
for i = 1:size(conv_steps, 1)
    p.scenarios{end+1, 1} = struct( ...
        'name', sprintf('conv_%d', i), ...
        'WIND_X', 1.27, 'WIND_Y', -3.08, 'C_BACKGROUND', 20, ...
        'SIMULATION_DURATION', 600, ...
        'TIME_STEP', conv_steps(i,1), 'DT_EMISSION', conv_steps(i,2));
end
end