#include "params.h"

const double PI = 3.14159265358979323846;

// --- General ---
const double SIMULATION_DURATION = 3600.0;
const double TIME_STEP = 0.1;

// --- Traffic ---
const double V_CYCLIST = 5.0;
const double V_CAR = 12.5;
const double X_CAR_SAME_DIR = 0.0;
const double X_CAR_OPPOSITE = 5.0;
const double Z_EXHAUST = 0.5;
const double TJM = 15000.0;
const double OVERTAKING_RATE = 5.0;

// --- Wind ---
// Wind decomposition for NNW wind (approx. 337.5).
// Total wind speed ~3.33 m/s (12 km/h).
const double V_WIND = 3.33;
const double WIND_X = 1.27;
const double WIND_Y = -3.08;

// --- Cyclist ---
const double Q_BREATH = 0.0004850000;
const double X_CYCLIST_0 = 0.0;
const double X_VELO = 1.0;
const double Z_CYCLIST = 1.5;

// --- Emissions ---
// NOx emission limit.
// Source : TO CITE.
const double E_NOX = 80.0;
const double F_NO2 = 0.0500;

// --- Puff Model ---
const double DISTANCE_MIN = 50.0;
const double D_MIN = 50.0;
const double D_MAX = 100.0;

// Emission interval (Jia et al., 2025, default puff_dt = 1 s)
const double DT_EMISSION = 0.2;
// Maximum puff lifetime [s] (Jia et al., 2025)
const double AGE_MAX = 120.0;
// Half-width of spatial window around cyclist [m]
const double HALF_WINDOW = 250.0;
const double SIGMA_Y0 = 0.4;
const double SIGMA_Z0 = 0.4;
// Mixing height for the Swiss Plateau (Payerne).
// Source: Collaud Coen et al. (2014), ACP.
const double HM = 1000.0;

// --- Environment ---
const double C_BACKGROUND = 20.0;

