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
    fprintf(fileID, 'const double TAUX_DEPASSEMENT = %.1f;\n', p.TAUX_DEPASSEMENT);
    fprintf(fileID, 'const double X_CAR_OPPOSITE = %.1f;\n\n', p.X_CAR_OPPOSITE);
    
    fprintf(fileID, '// --- Wind ---\n');
    fprintf(fileID, '// Wind decomposition for NNW wind (approx. 337.5).\n');
    fprintf(fileID, '// Total wind speed ~3.33 m/s (12 km/h).\n');
    fprintf(fileID, 'const double WIND_X = %.2f;\n', p.WIND_X);
    fprintf(fileID, 'const double WIND_Y = %.2f;\n\n', p.WIND_Y);
    
    fprintf(fileID, '// --- Cyclist ---\n');
    fprintf(fileID, 'const double Q_BREATH = %.10f;\n', p.Q_BREATH);
    fprintf(fileID, 'const double X_CYCLIST_0 = %.1f;\n\n', p.X_CYCLIST_0);
    
    fprintf(fileID, '// --- Puff Model ---\n');
    fprintf(fileID, 'const double DISTANCE_MIN = %.1f;\n', p.DISTANCE_MIN);
    fprintf(fileID, 'const double D_MIN = %.1f;\n', p.D_MIN);
    fprintf(fileID, 'const double D_MAX = %.1f;\n\n', p.D_MAX);
    
    fprintf(fileID, '// --- Environment ---\n');
    fprintf(fileID, 'const double C_BACKGROUND = %.1f;\n', p.C_BACKGROUND);
    fprintf(fileID, '// Mixing height for the Swiss Plateau (Payerne).\n');
    fprintf(fileID, '// Source: Collaud Coen et al. (2014), ACP.\n');
    fprintf(fileID, 'const double HM = %.1f;\n', p.HM);
    fprintf(fileID, 'const double TJM = %.1f;\n', p.TJM);
    fprintf(fileID, 'const double E_NOX = %.1f;\n', p.E_NOX);
    fprintf(fileID, 'const double F_NO2 = %.4f;\n', p.F_NO2);
    
    fclose(fileID);
    disp('params.c successfully generated from parameters.m with comments!');
end