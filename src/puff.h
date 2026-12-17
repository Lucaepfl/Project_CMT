#ifndef PUFF_H
#define PUFF_H

/**
 * ============================================================
 * STRUCTURE: Puff
 *
 * Represents a single Gaussian puff emitted by a vehicle.
 * ============================================================
 */

typedef struct {
    double x;        // Lateral position (across the road) [m]
    double y;        // Longitudinal position (along the road) [m]
    double z;        // Height above ground [m]
    double t_emis;   // Emission time [s]
    double Q_emis;   // Mass of NO2 contained in the puff [mg]
    int direction;   // +1 = same direction as cyclist, -1 = oncoming
} Puff;

/**
 * ============================================================
 * CALCULATE PUFF CONCENTRATION
 *
 * Evaluates the NO2 concentration [mg/m^3] at the receptor (cyclist)
 * due to a single Gaussian puff.
 *
 * Method:
 *   1. Kinematics: puff advected by the wind only.
 *   2. Wake filter: reject puffs too close to the vehicle.
 *   3. Dispersion: MESOPUFF II power-law + initial puff size.
 *   4. Formula: Gaussian with ground and mixing-height reflections.
 *
 * Sources:
 *   - Jia et al. (2025), Scientific Reports 15:18710.
 *   - Scire et al. (1984), MESOPUFF II User's Guide.
 *   - Zannetti (1990), Air Pollution Modeling.
 *   - Tølløse & Sørensen (2024), GMD (DERMA model).
 * 
 * AI use: safety check on STAB (1-6) suggested by Claude (Anthropic);
 *      reviewed and validated by the authors.
 *
 * Inputs:
 *   p         : The Puff structure (position, time, mass)
 *   t_now     : Current simulation time [s]
 *   x_recept  : Receptor x-coordinate (cyclist) [m]
 *   y_recept  : Receptor y-coordinate (cyclist) [m]
 *   z_recept  : Receptor z-coordinate (cyclist) [m]
 *
 * Output:
 *   concentration [mg/m^3]
 * ============================================================
 */
double calc_puff_concentration(Puff p, double t_now, double x_recept, double y_recept, double z_recept);

#endif