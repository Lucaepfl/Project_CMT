#include <math.h>
#include <stdio.h>
#include <stdlib.h>

#include "puff.h"
#include "../data/params.h"

double calc_puff_concentration(Puff p, double t_now, double x_recept, double y_recept, double z_recept) {
    
    // --- 0. Age of the puff ---
    double age = t_now - p.t_emis;
    if (age <= 0.0) return 0.0; // Puff not emitted yet

    // --- 1. Puff kinematics ---
    // The puff is carried by the wind only (WIND_X, WIND_Y). Once emitted, it is part of the air mass:
    // the vehicle drives away from it, it does not carry it. The motion of the vehicle (position and
    // direction) is taken into account at emission time (see traffic.c).
    // Sources: Jia et al. (2025), Scientific Reports 15:18710, Methods, step 2a (p. 8);
    //          Ward et al. (2026), R package 'puff' v0.1.1, manual (p. 16);
    //          Zannetti (1990), Chap. 7, Sec. 7.8 (p. 166).
    double x_puff = p.x + WIND_X * age;
    double y_puff = p.y + WIND_Y * age;

    // Distance travelled by the puff in the air since emission (used for dispersion)
    // Sources: Ward et al. (2026), R package 'puff' manual (p. 7);
    //          Scire et al. (1984), MESOPUFF II, Eq. 2-31 (p. 26).
    double distance_in_air = V_WIND * age;

    // --- 2. Wake filter (vehicle proximity) ---
    // Reject puffs that are too close to the source (within the vehicle wake,
    // where the Gaussian model is not valid).
    // The separation is computed between the puff (moved by the wind only) and the vehicle
    // that emitted it (still moving at V_CAR * direction).
    // Sources:
    //      Tølløse & Sørensen (2024), GMD. The DERMA model (Danish Emergency Response Model 
    //      of the Atmosphere) uses a hybrid approach: near the release, the Gaussian assumption 
    //      fails and a particle approach is needed. The transition is based on the source.
    //      Jia et al. (2025), Scientific Reports 15:18710, Discussion (p. 7) and Appendix A (p. 10).
    // Note: DISTANCE_MIN = 50 m is arbitrary (no published value for a vehicle wake); 
    // the definition (distance to the emitting vehicle) follows the source-linked criterion of DERMA.
    double sep_x = WIND_X * age;
    double sep_y = (WIND_Y - V_CAR * p.direction) * age;
    if (sqrt(sep_x * sep_x + sep_y * sep_y) < DISTANCE_MIN) return 0.0;

    // --- 3. Dispersion parameters (MESOPUFF II) ---
    // Stability class coefficients (Scire et al., 1984, MESOPUFF II, Table 6, p. 28)
    // STAB is an index: 1=A, 2=B, 3=C, 4=D, 5=E, 6=F
    static const double STAB_COEFFS[6][4] = {
        {0.36,  0.9, 0.00023, 2.10},  // A
        {0.25,  0.9, 0.058,   1.09},  // B
        {0.19,  0.9, 0.11,    0.91},  // C
        {0.13,  0.9, 0.57,    0.58},  // D
        {0.096, 0.9, 0.85,    0.47},  // E
        {0.063, 0.9, 0.77,    0.42}   // F
    };

    // Safety check: STAB must be in [1, 6]
    if (STAB < 1 || STAB > 6) {
        fprintf(stderr, "Error: STAB = %d is invalid (must be 1-6)\n", STAB);
        return 0.0;
    }
    
    double a_y = STAB_COEFFS[STAB-1][0];
    double b_y = STAB_COEFFS[STAB-1][1];
    double a_z = STAB_COEFFS[STAB-1][2];
    double b_z = STAB_COEFFS[STAB-1][3];

    // Power-law growth combined in quadrature with initial puff size.
    // Sources:
    //      Scire et al. (1984), MESOPUFF II, Eq. 2-31 (p. 26); Eqs. 2-32 and 2-33 (p. 27).
    //      Scire et al. (2000), CALPUFF User's Guide, Eqs. 2-37 and 2-38 (p. 2-23) 
    //      for the quadratic combination (constant source variance + turbulence).
    double sigma_y = sqrt(pow(a_y * pow(distance_in_air, b_y), 2) + SIGMA_Y0 * SIGMA_Y0);
    double sigma_z = sqrt(pow(a_z * pow(distance_in_air, b_z), 2) + SIGMA_Z0 * SIGMA_Z0);
    
    // Horizontal dispersion assumed isotropic (sigma_x = sigma_y).
    // Sources: Zannetti (1990), Chap. 7, Sec. 7.8 (p. 166);
    //          Scire et al. (2000), CALPUFF, Sec. 2.1.1 (p. 2-4).
    double sigma_x = sigma_y; 

    // --- 4. Gaussian formula with reflections ---
    // Distances from the puff center to the receptor (cyclist)
    double dx = x_puff - x_recept;
    double dy = y_puff - y_recept;
    double dz = p.z - z_recept;

    // Gaussian puff concentration formula with ground and mixing-height (HM) reflections
    // Sources: 
    //      Zannetti (1990), Chap. 7, Sec. 7.3 (pp. 152-155) & Sec. 7.8 (pp. 166-168).
    //      Scire et al. (2000), CALPUFF User's Guide, Sec. 2.1.1, Eqs. 2-1 & 2-2 (p. 2-4).    
    double coeff = p.Q_emis / (pow(2 * PI, 1.5) * sigma_x * sigma_y * sigma_z);
    double exp_x = exp(-0.5 * (dx * dx) / (sigma_x * sigma_x));
    double exp_y = exp(-0.5 * (dy * dy) / (sigma_y * sigma_y));
    double exp_z1 = exp(-0.5 * (dz * dz) / (sigma_z * sigma_z));
    double exp_z2 = exp(-0.5 * (p.z + z_recept) * (p.z + z_recept) / (sigma_z * sigma_z));
    double exp_z3 = exp(-0.5 * pow(2 * HM - p.z - z_recept, 2) / (sigma_z * sigma_z));

    // Sum of direct, ground-reflected, and mixing-height-reflected terms
    return coeff * exp_x * exp_y * (exp_z1 + exp_z2 + exp_z3);
    
}