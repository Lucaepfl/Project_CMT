function export_to_c()
    
    % Generates data/params.c from parameters.m
    p = parameters();
    
    fileID = fopen('../data/params.c', 'w');
    
    fprintf(fileID, '#include "params.h"\n\n');
    fprintf(fileID, 'const double PI = 3.14159265358979323846;\n\n');
    
    fprintf(fileID, '// --- General ---\n');
    fprintf(fileID, 'const double SIMULATION_DURATION = %.1f;\n', p.SIMULATION_DURATION);
    fprintf(fileID, 'const double TIME_STEP = %.1f;\n\n', p.TIME_STEP);
    
    fprintf(fileID, '// --- Traffic ---\n');
    fprintf(fileID, 'const double V_CYCLIST = %.1f;\n', p.V_CYCLIST);
    fprintf(fileID, 'const double V_CAR = %.1f;\n', p.V_CAR);
    fprintf(fileID, 'const double X_CAR_SAME_DIR = %.1f;\n', p.X_CAR_SAME_DIR);
    fprintf(fileID, 'const double X_CAR_OPPOSITE = %.1f;\n', p.X_CAR_OPPOSITE);
    fprintf(fileID, 'const double Z_EXHAUST = %.1f;\n', p.Z_EXHAUST);
    fprintf(fileID, 'const double TJM = %.1f;\n', p.TJM);
    fprintf(fileID, 'const double OVERTAKING_RATE = %.1f;\n\n', p.OVERTAKING_RATE);
    
    fprintf(fileID, '// --- Wind ---\n');
    fprintf(fileID, '// Wind decomposition for NNW wind (approx. 337.5).\n');
    fprintf(fileID, '// Total wind speed ~3.33 m/s (12 km/h).\n');
    fprintf(fileID, 'const double V_WIND = %.2f;\n', p.V_WIND);
    fprintf(fileID, 'const double WIND_X = %.2f;\n', p.WIND_X);
    fprintf(fileID, 'const double WIND_Y = %.2f;\n\n', p.WIND_Y);
    
    fprintf(fileID, '// --- Cyclist ---\n');
    fprintf(fileID, 'const double Q_BREATH = %.10f;\n', p.Q_BREATH);
    fprintf(fileID, 'const double X_CYCLIST_0 = %.1f;\n', p.X_CYCLIST_0);
    fprintf(fileID, 'const double X_VELO = %.1f;\n', p.X_VELO);
    fprintf(fileID, 'const double Z_CYCLIST = %.1f;\n\n', p.Z_CYCLIST);

    fprintf(fileID, '// --- Emissions ---\n');
    fprintf(fileID, '// NOx emission limit.\n');
    fprintf(fileID, '// Source : TO CITE.\n');
    fprintf(fileID, 'const double E_NOX = %.1f;\n', p.E_NOX);
    fprintf(fileID, 'const double F_NO2 = %.4f;\n\n', p.F_NO2);


    fprintf(fileID, '// --- Puff Model ---\n');
    fprintf(fileID, 'const double DISTANCE_MIN = %.1f;\n', p.DISTANCE_MIN);
    fprintf(fileID, 'const double D_MIN = %.1f;\n', p.D_MIN);
    fprintf(fileID, 'const double D_MAX = %.1f;\n\n', p.D_MAX);
    fprintf(fileID, '// Emission interval (Jia et al., 2025, default puff_dt = 1 s)\n');
    fprintf(fileID, 'const double DT_EMISSION = %.1f;\n', p.DT_EMISSION);
    fprintf(fileID, '// Maximum puff lifetime [s] (Jia et al., 2025)\n');
    fprintf(fileID, 'const double AGE_MAX = %.1f;\n', p.AGE_MAX);
    fprintf(fileID, '// Half-width of spatial window around cyclist [m]\n');
    fprintf(fileID, 'const double HALF_WINDOW = %.1f;\n', p.HALF_WINDOW);
    fprintf(fileID, 'const double SIGMA_Y0 = %.1f;\n', p.SIGMA_Y0);
    fprintf(fileID, 'const double SIGMA_Z0 = %.1f;\n', p.SIGMA_Z0);
    fprintf(fileID, '// Mixing height for the Swiss Plateau (Payerne).\n');
    fprintf(fileID, '// Source: Collaud Coen et al. (2014), ACP.\n');
    fprintf(fileID, 'const double HM = %.1f;\n\n', p.HM);
   
    fprintf(fileID, '// --- Environment ---\n');
    fprintf(fileID, 'const double C_BACKGROUND = %.1f;\n\n', p.C_BACKGROUND);
    
    fclose(fileID);
    disp('params.c successfully generated from parameters.m with comments!');
end
