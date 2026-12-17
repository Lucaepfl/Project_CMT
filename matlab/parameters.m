function p = parameters()

    % =====================================================================
    % Parameters to run our simulation
    % AI use: documentation and inline source citations assisted by DeepSeek (DeepSeek-AI);
%         English polished with DeepL.
%         All content reviewed and validated by the authors.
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
    % Cyclist speed [m/s] (18 km/h). Zuurbier et al. (2009), Environ. Health 8:48, p. 8: in their study
    % the average speed of cyclists in Dutch cities is estimated at ~15 km/h including stops.
    p.V_CYCLIST = 5.0;
    p.V_CAR = 12.5;                     % Car speed [m/s] (45 km/h)

    % Sign convention: +X = East, +Y = North. The cyclist rides North (+Y) at x = 0.
    % Traffic drives on the right: the lane of the same direction is on the left of the cyclist
    % (west, x < 0) and the oncoming lane is further left.

    % Lateral position of the emission point (tailpipe) of lane 1 relative to the
    % cyclist axis (x = 0) [m]. Assumption (design parameter).
    p.X_CAR_SAME_DIR = -1.0;
    
    % Lane 2 (oncoming): emission point (tailpipe) at 5 m to the left of the cyclist [m]
    p.X_CAR_OPPOSITE = -5.0;

    % Tailpipe emission height above ground [m].
    % Source: Jonasson & Storeheier (2001), Nord 2000, SP Report 2001:10, Sec. 2.1 (p. 11): the exhaust of all
    %   passenger cars (and ~90 % of heavy vehicles) is at the bottom of the vehicle, at the rear for cars,
    %   30 cm or less above the road; Tables 2.2 and 2.4 (pp. 12-13): low sources at 0.01, 0.15 and 0.30 m.
    % We use the upper bound for cars (0.3 m). Caveat: noise report, general vehicle description without a
    %   reference, not a measured pollutant release height.
    p.Z_EXHAUST = 0.3;

    % Daily traffic [veh/day]: model assumption, two-way flow split equally between the two directions.
    % Source: Ville de Lausanne, Service de la mobilite et de l'amenagement des espaces publics (MAP)
    %   (2026), Observatoire de la mobilite lausannoise, Indicateurs de suivi de la mobilite 2025,
    %   11th edition, May 2026, p. 44 (PDF page 46), "Evolution du trafic journalier": average daily
    %   traffic of all motorised individual transport at count points of the city centre (data:
    %   SwissTraffic, May 2025). On the main roads of the centre, the map shows 10'000 to 23'000 veh/day.
    %  15'000 is a mid-range value.
    p.TJM = 15000.0;                    % [veh/day]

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
    p.X_VELO = 0.0;                     % Additional lateral offset of the cyclist [m]; the cyclist is at x = X_CYCLIST_0 + X_VELO = 0

    % Cyclist breathing height above ground [m]. Assumption: head height of an adult on an upright (city) bicycle.
    % Posture reference: Otte & Facius (2017), https://www.scirp.org/journal/paperinformation?paperid=75090
    % (1565 cyclists photographed in 5 European countries; about half of city-bike riders have a torso angle > 67 deg).
    % The paper gives angles, not heights.
    p.Z_CYCLIST = 1.5;   

    % --- Person at rest ---
    % Resting minute ventilation for an adult (sedentary/passive, awake).
    % Source: US EPA, Exposure Factors Handbook (2011), Chapter 6 "Inhalation Rates",
    %   Table 6-2 (Short-Term Exposure Values), "Sedentary/Passive":
    %   21-31 years: 4.2 L/min, 31-41 years: 4.3 L/min, 41-51 years: 4.8 L/min.
    % We use 4.3 L/min (31-41 years) as a representative value for the active adult population.
    p.Q_BREATH_REST = 4.3 / 1000 / 60;   % [m^3/s] (4.3 L/min)
    
    % --- Emissions ---
    % NOx emission limits of Euro 6 cars: 60 mg/km (petrol), 80 mg/km (diesel).
    % Source: SwissCarInfo (2026), "Euro Standards: Emission Guide".
    %   Euro 6d (2021): Diesel NOx = 0.08 g/km = 80 mg/km, Petrol NOx = 0.06 g/km = 60 mg/km.
    %   https://swisscarinfo.ch/en/euro-standards
    p.E_NOX_PETROL = 60.0;      % [mg/(km*veh)]
    p.E_NOX_DIESEL = 80.0;      % [mg/(km*veh)]

    % Fraction of NOx emitted directly as NO2 (dimensionless).
    % Source: NAEI (2026), Primary NO2 Emission Factors for Road Vehicles, Base 2026 (v1.1,
    %   March 2026), UK National Atmospheric Emissions Inventory, sheet 'By Euro':
    %   Euro 6 petrol cars 0.043, Euro 6 diesel cars 0.245.
    p.F_NO2_PETROL = 0.043;     % [-]
    p.F_NO2_DIESEL = 0.245;     % [-]

    % Fraction of diesel cars in the fleet (0 = 100% petrol, 1 = 100% diesel).
    % Source: SwissCarInfo (2026), "Diesel vehicles in Switzerland".
    %   Data as of 01.12.2026: 1'073'774 diesel passenger cars out of 4'839'465 total,
    %   i.e. 22.2% of the Swiss passenger-car fleet.
    %   Note: this share is applied to all cars, assuming the Euro 6 emission factors
    %   are representative of the current fleet.
    p.DIESEL_SHARE = 0.22;      % [-]

    % --- Puff Model ---
    % Minimum separation between a puff and the vehicle that emitted it [m]: closer puffs are in the
    % near wake of the vehicle, where the Gaussian puff model is not valid.
    % Source: Carpentieri, Kumar & Robins (2012), Atmospheric Environment 62, 9-25, Sec. 3.2 (p. 13):
    %   recirculation region about 2h long; h = 1.5 m (1:5 model of 300 mm height, p. 11), i.e. about 3 m.
    %   Appendix A (p. 24): L_R = A*W/(1 + B*W/h) gives about 1.9 m for this car (L = 4.3, W = 1.9, h = 1.5 m).
    % Note: single vehicle (2004 Vauxhall Astra Van, simplified model), results are geometry dependent.
    %   The measured near-wake plume is not Gaussian (Sec. 3.3, p. 13): near-vehicle concentrations are uncertain.
    %   A sensitivity test is provided in scenario 25 (DISTANCE_MIN = 25 m).
    p.DISTANCE_MIN = 3.0;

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
    % Sources:
    %   - Jia et al. (2025), Scientific Reports 15:18710, "Gaussian puff algorithm" (p. 8):
    %     puffs are discarded once an early-stop criterion based on lifetime or distance from
    %     the area of interest is met.
    %   - Ward et al. (2026), R package 'puff' v0.1.1, manual, simulate_sensor_mode (p. 15):
    %     default puff_duration = 1200 s (puffs beyond this age are removed).
    % Our choice: 120 s, because the cyclist moves away from the puff, so older puffs
    % contribute negligibly to the concentration at his position.
    p.AGE_MAX = 120.0;                  % [s]

    % Half-width of the spatial window around the cyclist [m].
    % Vehicles within [y_cyclist - HALF_WINDOW, y_cyclist + HALF_WINDOW]
    % are allowed to emit puffs. Vehicles farther away produce puffs too
    % diluted to contribute significantly.
    %
    % Justification: the window is a trade-off between accuracy and cost.
    %   - A puff emitted by a vehicle at distance D ahead stays in the air (it moves
    %     with the wind only); the cyclist reaches it after t ~ D / (V_CYCLIST - WIND_Y)
    %     = D / 8.1 m/s.
    %   - For D = 250 m, t ~ 31 s. At that age sigma_y ~ a_y * (V_WIND * t)^b_y ~ 8 m,
    %     and its contribution is negligible compared to nearby puffs.   
    %   - Vehicles farther than 250 m are therefore not expected to contribute
    %     significantly to the concentration at the cyclist's position.
    %   - The window is enlarged to 1000 m for the wind-along-road scenarios
    %     (IDs 14 and 21) where the plume stays on the road axis.
    %
    % Sources:
    %   - Jia et al. (2025), Scientific Reports 15:18710, Methods, Eqs. 4-8 (p. 8):
    %     dynamic spatiotemporal thresholding discards puffs outside the domain of
    %     interest or with negligible contribution to reduce computational cost.
    %   - Ward et al. (2026), R package 'puff' v0.1.1, manual, simulate_sensor_mode
    %     (p. 15): puff_duration defines the maximum lifetime after which puffs are
    %     removed.
    p.HALF_WINDOW = 250.0;              % [m]

    % Initial puff size (effective, not the physical tailpipe diameter) [m].
    % Sources:
    %   US EPA, AERMOD User's Guide (2011), Section 2:
    %     sigma_z0 = 1.2 m for light-duty vehicles (1.7 * 1.53 m / 2.15).
    %     The same logic applies to sigma_y0 (initial lateral dispersion).
    %   Yu et al. (2020), Environ. Sci. Technol. 54, 10483-10492:
    %        near-roadway sigma_z,init ranges from 1 to 4 m for light-duty vehicles.
    %   Scire et al. (2000), CALPUFF User's Guide, Section 2.2.3 (p. 2-37):
    %     user-specified initial dispersion coefficients for volume sources.
    p.SIGMA_Y0 = 1.2;                   % [m]
    p.SIGMA_Z0 = 1.2;                   % [m]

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
    % Background concentration [ug/m^3]. Arbitrary value for 2025.
    % Justification: passive NO2 samplers in Lausanne (2025) show values between 18 and 22 ug/m^3
    % in the city centre. We use 20 ug/m^3 as a representative mid-range value.
    % Source: Etat de Vaud, "Donnees et reseau" (NO2 passive samplers, Lausanne, 2025):
    %   Avenue de Beaulieu 20.7, Carrefour Provence 19.7, Rue de la Borde 20.9, Place du Tunnel 22.5.
    p.C_BACKGROUND = 20.0;  

    % =====================================================================
    % SCENARIO DEFINITIONS (for sensitivity analysis)
    % =====================================================================

    % Each scenario overrides the default parameters. 
    % Fields not specified use the default value (defined above).

    % Naming convention:
    %   00 = standard (22% diesel, wind toward SSE = wind from NNW at 3.33 m/s)
    %   01 = strong wind + unstable atmosphere (STAB = B)
    %   02 = strong wind (STAB = D)
    %   03 = weak wind (STAB = E)
    %   04 = diesel-heavy fleet (30% diesel)
    %   05 = evening (C_background = 24)
    %   06 = morning (C_background = 25)
    %   07 = midday (C_background = 14)
    %   08 = close pass 0.5 m (X_CAR_SAME_DIR = -0.5, X_CAR_OPPOSITE = -4.5)
    %   09 = close pass 0.75 m (X_CAR_SAME_DIR = -0.75, X_CAR_OPPOSITE = -4.75)
    %   10 = intermediate pass 1.5 m (X_CAR_SAME_DIR = -1.5, X_CAR_OPPOSITE = -5.5)
    %   11 = intermediate pass 2 m (X_CAR_SAME_DIR = -2.0, X_CAR_OPPOSITE = -6.0)
    %   12 = far pass 3 m (X_CAR_SAME_DIR = -3.0, X_CAR_OPPOSITE = -7.0)
    %   13 = far pass 5 m (X_CAR_SAME_DIR = -5.0, X_CAR_OPPOSITE = -9.0)
    %   14-23 = wind direction at 3.33 m/s (azimuth toward which the wind blows, clockwise from North;
    %           the direction it comes from is this value + 180):
    %           Note: for wind along the road (N or S), HALF_WINDOW = 1000 m and AGE_MAX = 480 s
    %           because the plume stays on the road axis and far-away/old puffs still contribute.
    %           14: toward N (0)       15: toward NNE (22.5)  16: toward NE (45)    17: toward ENE (67.5)
    %           18: toward E (90)      19: toward ESE (112.5) 20: toward SE (135)   21: toward S (180)
    %           22: toward SSW (202.5) 23: toward W (270)
    %   24 = artery, 4 lanes (TJM = 35000)
    %   25 = DISTANCE_MIN = 1 m (sensitivity test: lower than the default 3 m)
    %   26 = DISTANCE_MIN = 25 m (sensitivity test: higher than the default 3 m)
    %   27-31 = convergence (same as 00, 600 s), [TIME_STEP / DT_EMISSION]:
    %           27: 0.4 s / 0.8 s,  28: 0.2 s / 0.4 s,  29: 0.1 s / 0.2 s,
    %           30: 0.05 s / 0.1 s, 31: 0.025 s / 0.05 s

    p.scenarios = {
        struct('name', 'standard',    'WIND_X', 1.27, 'WIND_Y', -3.08, 'C_BACKGROUND', 20);
        struct('name', 'strong_wind_unstable', 'WIND_X', 2.5,  'WIND_Y', -6.0,  'C_BACKGROUND', 20, 'STAB', 'B');
        struct('name', 'strong_wind_neutral', 'WIND_X', 2.5, 'WIND_Y', -6.0, 'C_BACKGROUND', 20, 'STAB', 'D');        
        struct('name', 'weak_wind',   'WIND_X', 0.5,  'WIND_Y', -1.2,  'C_BACKGROUND', 20, 'STAB', 'E');
        struct('name', 'diesel_heavy','WIND_X', 1.27, 'WIND_Y', -3.08, 'C_BACKGROUND', 20, 'DIESEL_SHARE', 0.30);
        struct('name', 'evening',     'WIND_X', 1.27, 'WIND_Y', -3.08, 'C_BACKGROUND', 24);
        struct('name', 'morning',     'WIND_X', 1.27, 'WIND_Y', -3.08, 'C_BACKGROUND', 25);
        struct('name', 'midday',      'WIND_X', 1.27, 'WIND_Y', -3.08, 'C_BACKGROUND', 14);
        struct('name', 'close_pass_0.5',  'WIND_X', 1.27, 'WIND_Y', -3.08, 'C_BACKGROUND', 20, 'X_CAR_SAME_DIR', -0.5, 'X_CAR_OPPOSITE', -4.5);
        struct('name', 'close_pass_0.75', 'WIND_X', 1.27, 'WIND_Y', -3.08, 'C_BACKGROUND', 20, 'X_CAR_SAME_DIR', -0.75, 'X_CAR_OPPOSITE', -4.75);
        struct('name', 'intermediate_pass_1.5', 'WIND_X', 1.27, 'WIND_Y', -3.08, 'C_BACKGROUND', 20, 'X_CAR_SAME_DIR', -1.5, 'X_CAR_OPPOSITE', -5.5);
        struct('name', 'intermediate_pass_2.0', 'WIND_X', 1.27, 'WIND_Y', -3.08, 'C_BACKGROUND', 20, 'X_CAR_SAME_DIR', -2.0, 'X_CAR_OPPOSITE', -6.0);
        struct('name', 'far_pass_3.0', 'WIND_X', 1.27, 'WIND_Y', -3.08, 'C_BACKGROUND', 20, 'X_CAR_SAME_DIR', -3.0, 'X_CAR_OPPOSITE', -7.0);
        struct('name', 'far_pass_5.0', 'WIND_X', 1.27, 'WIND_Y', -3.08, 'C_BACKGROUND', 20, 'X_CAR_SAME_DIR', -5.0, 'X_CAR_OPPOSITE', -9.0);
    };

    % --- Wind direction scenarios (IDs 14-23): same speed as 'standard', other directions ---
    % az = azimuth TOWARD which the wind blows (degrees clockwise from North): WIND_X = V*sin(az), WIND_Y = V*cos(az).
    % The road is along Y (North-South): a wind along Y has no lateral component (WIND_X = 0).
    wind_toward = [0 22.5 45 67.5 90 112.5 135 180 202.5 270];
    wind_names  = {'N', 'NNE', 'NE', 'ENE', 'E', 'ESE', 'SE', 'S', 'SSW', 'W'};
    for i = 1:numel(wind_toward)
        az = wind_toward(i);
        s = struct('name', sprintf('wind_toward_%s', wind_names{i}), ...
                   'WIND_X', p.V_WIND * sind(az), 'WIND_Y', p.V_WIND * cosd(az), 'C_BACKGROUND', 20);
        % Wind along the road (N or S): the plume stays on the road line, so far-away vehicles and old
        % puffs still contribute (convergence test): larger window and puff lifetime.
        if abs(sind(az)) < 1e-9
            s.HALF_WINDOW = 1000;       % [m]
            s.AGE_MAX = 480;            % [s]
        end
        p.scenarios{end+1, 1} = s;
    end

    % --- Artery and DISTANCE_MIN scenarios (IDs 24-26) ---
    p.scenarios{end+1, 1} = struct('name', 'artery_4_lanes', 'WIND_X', 1.27, 'WIND_Y', -3.08, 'C_BACKGROUND', 20, ...
                                   'TJM', 35000, 'LANES_X', [-1, -3.5, -6, -8.5], 'LANES_DIR', [1, 1, -1, -1]);
    p.scenarios{end+1, 1} = struct('name', 'dist_min_1', 'WIND_X', 1.27, 'WIND_Y', -3.08, 'C_BACKGROUND', 20, ...
                                   'DISTANCE_MIN', 1);
    p.scenarios{end+1, 1} = struct('name', 'dist_min_25', 'WIND_X', 1.27, 'WIND_Y', -3.08, 'C_BACKGROUND', 20, ...
                                   'DISTANCE_MIN', 25);

    % --- Convergence scenarios (IDs 27-31): same as 'standard', refined steps ---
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