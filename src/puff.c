#include <math.h>
#include <stdio.h>
#include <stdlib.h>

#include "puff.h"
#include "../data/params.h"

double calc_puff_concentration(Puff p, double t_now, double x_recept, double y_recept, double z_recept, int direction) {
    
    // Calculate the age of the puff
    double age = t_now - p.t_emis;
    if (age <= 0.0) return 0.0; // Puff not emitted yet

    // Current position of the puff center
    // Geometry: The road is aligned with the Y-axis (South to North).
    // The vehicle moves along +Y. The wind (NNW) has a headwind component (WIND_Y < 0)
    // and a lateral component (WIND_X > 0).
    // The puff drifts with the wind in both X and Y directions.
    double x_puff = p.x + WIND_X * age;
    double y_puff = p.y + (V_CAR * direction + WIND_Y) * age;
    
    // Threshold rule: only consider the puff if it is fully developed
    double dy = y_puff - y_recept;
    if (dy < DISTANCE_MIN) return 0.0; // Puff is too close to the source

    // Distance travelled by the puff since emission (used for dispersion)
    double distance_travelled = sqrt(pow(V_WIND * age, 2) + pow(V_CAR * age, 2));

    // Puff growth rate coefficients for Stability Class D (Neutral).
    // Source: Scire et al. (1984). User's Guide to the MESOPUFF II Model, Table 6 (p. 28).
    double a_y = 0.13;
    double b_y = 0.9;
    double a_z = 0.57;
    double b_z = 0.58;

    // Dispersion parameters using the power-law formulation: sigma = a * (x)^b
    // Source: Scire et al. (1984), Equations 2-32 and 2-33 (p. 28).
    double sigma_y = a_y * pow(distance_travelled, b_y);
    double sigma_z = a_z * pow(distance_travelled, b_z);
    
    // For a Gaussian puff, horizontal dispersion is assumed isotropic (sigma_x = sigma_y).
    double sigma_x = sigma_y; 

    // Distances from the puff center to the receptor (cyclist)
    double dx = x_puff - x_recept;
    double dz = p.z - z_recept;

    // Gaussian puff concentration formula
    double coeff = p.Q_emis / (pow(2 * PI, 1.5) * sigma_x * sigma_y * sigma_z);

    double exp_x = exp(-0.5 * (dx * dx) / (sigma_x * sigma_x));
    double exp_y = exp(-0.5 * (dy * dy) / (sigma_y * sigma_y));
    double exp_z1 = exp(-0.5 * (dz * dz) / (sigma_z * sigma_z));
    double exp_z2 = exp(-0.5 * (p.z + z_recept) * (p.z + z_recept) / (sigma_z * sigma_z));
    double exp_z3 = exp(-0.5 * pow(2 * HM - p.z - z_recept, 2) / (sigma_z * sigma_z));

    // Sum of direct, ground-reflected, and mixing-height-reflected terms
    return coeff * exp_x * exp_y * (exp_z1 + exp_z2 + exp_z3);
}