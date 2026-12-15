#include "params.h"

// Scenario 24: artery_4_lanes

const double PI = 3.14159265358979323846;
const int SCENARIO_ID = 24;

// --- General ---
const double SIMULATION_DURATION = 3600;
const double TIME_STEP = 0.1;

// --- Traffic ---
const double V_CYCLIST = 5;
const double V_CAR = 12.5;
const double X_CAR_SAME_DIR = -1;
const double X_CAR_OPPOSITE = -5;
const double Z_EXHAUST = 0.3;
const double TJM = 35000;
const double OVERTAKING_RATE = 5;

// --- Wind ---
const double V_WIND = 3.331561196;
const double WIND_X = 1.27;
const double WIND_Y = -3.08;

// --- Cyclist ---
const double Q_BREATH = 0.000485;
const double X_CYCLIST_0 = 0;
const double X_VELO = 0;
const double Z_CYCLIST = 1.5;

// --- Person at rest ---
const double Q_BREATH_REST = 7.166666667e-05;

// --- Emissions ---
const double E_NOX_PETROL = 60;
const double E_NOX_DIESEL = 80;
const double F_NO2_PETROL = 0.043;
const double F_NO2_DIESEL = 0.245;
const double DIESEL_SHARE = 0.22;

// --- Puff Model ---
const double DISTANCE_MIN = 3;
const double DT_EMISSION = 0.2;
const double AGE_MAX = 120;
const double HALF_WINDOW = 250;
const double SIGMA_Y0 = 1.2;
const double SIGMA_Z0 = 1.2;
const int STAB = 4;   // D
const double HM = 1000;

// --- Environment ---
const double C_BACKGROUND = 20;

// --- Lanes ---
const int N_LANES = 4;
const double LANES_X[4] = {-1, -3.5, -6, -8.5};
const int LANES_DIR[4] = {1, 1, -1, -1};
