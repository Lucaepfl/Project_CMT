#include <math.h>
#include <stdio.h>
#include <stdlib.h>

#include "puff.h"
#include "../data/params.h"

// Initial puff size (effective, not the physical tailpipe diameter)
// Represents the exhaust plume after vehicle-induced turbulence has widened it.
// Source: Zannetti (1990), Air Pollution Modeling, Section 7.2 (pp. 145-152):
//         the calculation of σy and σz includes an initial dispersion term.
#define SIGMA_Y0 0.5   // [m]
#define SIGMA_Z0 0.5   // [m]

double calc_puff_concentration(Puff p, double t_now, double x_recept, double y_recept, double z_recept) {
    
    // Calculate the age of the puff
    double age = t_now - p.t_emis;
    if (age <= 0.0) return 0.0; // Puff not emitted yet

    // Current position of the puff center
    // Geometry: The road is aligned with the Y-axis (South to North).
    // The vehicle moves along +Y. The wind (NNW) has a headwind component (WIND_Y < 0)
    // and a lateral component (WIND_X > 0).
    // The puff drifts with the wind in both X and Y directions.

    // Puff kinematics:
    // The puff is carried by the wind (WIND_X, WIND_Y) and by the motion
    // of the car that emitted it (V_CAR * p.direction).
    // Source : Jia et al., (2025), p. 16: analytical position update.
    // Note: V_CAR term is not in Jia et al. (2024) — added here for a moving source (vehicle wake).

    // CITER UNE AUTRE SOURCE POUR AJOUTER DE LA CREDIBILITE!!!
    double v_puff_y = V_CAR * p.direction + WIND_Y;   // [m/s]
    double x_puff = p.x + WIND_X * age;
    double y_puff = p.y + v_puff_y * age;

    double dy = y_puff - y_recept; // puis-je la mettre avec les autres écarts dx et dz ?

    // Distance traveled by the puff since emission
    // Source: Jia et al. (2025), gpuff documentation (p. 7).
    double distance_travelled = age * sqrt(WIND_X * WIND_X + v_puff_y * v_puff_y);

    // Filter: Reject puffs that are too close to the source
    if (distance_travelled < DISTANCE_MIN) return 0.0;

    // Puff growth rate coefficients for Stability Class D (Neutral).
    // Source: Scire et al. (1984). User's Guide to the MESOPUFF II Model, Table 6 (p. 28).
    double a_y = 0.13;
    double b_y = 0.9;
    double a_z = 0.57;
    double b_z = 0.58;

    // Dispersion parameters: power-law growth (turbulence) combined in quadrature
    // with an initial effective puff size (source/vehicle wake).
    // Power-law coefficients: Scire et al. (1984), MESOPUFF II, Table 6 (p. 28).
    // Initial size & quadratic combination: Scire et al. (2000), CALPUFF User's Guide,
    // Section 2.2.3 (initial plume size); Zannetti (1990), Section 7.2 (sigma calculation).
    double sigma_y = sqrt(pow(a_y * pow(distance_travelled, b_y), 2) + SIGMA_Y0 * SIGMA_Y0);
    double sigma_z = sqrt(pow(a_z * pow(distance_travelled, b_z), 2) + SIGMA_Z0 * SIGMA_Z0);
    
    // For a Gaussian puff, horizontal dispersion is assumed isotropic (sigma_x = sigma_y).
    // Sources: Zannetti (1990), Chap. 7, Sec. 7.8 (p. 166); Scire et al. (2000), Sec. 2.1.1 (p. 2-4).
    double sigma_x = sigma_y; 

    // Distances from the puff center to the receptor (cyclist)
    double dx = x_puff - x_recept;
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