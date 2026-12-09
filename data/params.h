#ifndef PARAMS_H
#define PARAMS_H

extern const double PI;
extern const int SCENARIO_ID;


// --- General ---
extern const double SIMULATION_DURATION;
extern const double TIME_STEP;

// --- Traffic ---
extern const double V_CYCLIST;
extern const double V_CAR;
extern const double X_CAR_SAME_DIR;
extern const double X_CAR_OPPOSITE;
extern const double Z_EXHAUST;
extern const double TJM;
extern const double OVERTAKING_RATE;

// --- Wind ---
extern const double V_WIND;
extern const double WIND_X;
extern const double WIND_Y;

// --- Cyclist ---
extern const double Q_BREATH;
extern const double X_CYCLIST_0;
extern const double X_VELO;
extern const double Z_CYCLIST;

// --- Person at rest ---
extern const double Q_BREATH_REST;

// --- Emissions ---
extern const double E_NOX_PETROL;
extern const double E_NOX_DIESEL;
extern const double F_NO2_PETROL;
extern const double F_NO2_DIESEL;
extern const double DIESEL_SHARE;

// --- Puff Model ---
extern const double DISTANCE_MIN;
extern const double DT_EMISSION;
extern const double AGE_MAX;
extern const double HALF_WINDOW;
extern const double SIGMA_Y0;
extern const double SIGMA_Z0;
extern const int STAB;
extern const double HM;

// --- Environment ---
extern const double C_BACKGROUND;

// --- Lanes ---
extern const int N_LANES;
extern const double LANES_X[];
extern const int LANES_DIR[];

#endif
