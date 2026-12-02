#include <stdio.h>
#include <math.h>
#include <stdlib.h>

#include "puff.h"
#include "../data/params.h"
#include "emissions.h"

#define MAX_PUFFS 800 // Maximum number of puffs per lane

int main() {
    double t = 0.0;
    double y_cycliste = 0.0; // Cyclist position along the road (Y-axis)

    // Lateral positions (X-axis is perpendicular to the road, East is +X)
    const double X_VOITURE_MEME_SENS = 0.0;   // Lane 1: cars going in the same direction
    const double X_VELO = 1.0;                // Cyclist is shifted laterally by 1 m from Lane 1

    // Background concentration in µg/m^3 (data from the Vaud'Air network)
    double C_background = 20.0; 
    
    Puff puffs_meme_sens[MAX_PUFFS]; 
    int num_puffs_meme_sens = 0;

    Puff puffs_opposees[MAX_PUFFS]; 
    int num_puffs_opposees = 0;

    // Emit new puffs every 0.5 seconds to simulate continuous traffic in both lanes
    double temps_prochaine_emission = 0.0;
    double C_traffic_max = 0.0;

    FILE *f = fopen("matlab/Results/output.csv", "w");    
    if (f == NULL) {
        printf("Error opening file output.csv\n");
        return 1;
    }
    fprintf(f, "time_s,C_background_ug_m3,C_traffic_ug_m3,C_total_ug_m3\n");

    while (t <= DUREE_SIMULATION) {
        y_cycliste = V_VELO * t;

        // Emit new puffs for BOTH lanes simultaneously
        if (t >= temps_prochaine_emission) {
            
            // Lane 1: Same direction (x = 0)
            if (num_puffs_meme_sens < MAX_PUFFS) {
                puffs_meme_sens[num_puffs_meme_sens].x = X_VOITURE_MEME_SENS; 
                puffs_meme_sens[num_puffs_meme_sens].y = y_cycliste;               
                puffs_meme_sens[num_puffs_meme_sens].z = 0.5;                      
                puffs_meme_sens[num_puffs_meme_sens].t_emis = t;                   
                puffs_meme_sens[num_puffs_meme_sens].Q_emis = emissions();
                num_puffs_meme_sens++;
            }

            // Lane 2: Oncoming traffic (x = 5.0)
            if (num_puffs_opposees < MAX_PUFFS) {
                puffs_opposees[num_puffs_opposees].x = X_VOITURE_OPPOSEE; 
                puffs_opposees[num_puffs_opposees].y = y_cycliste; // The car is at the same Y, but going the opposite way
                puffs_opposees[num_puffs_opposees].z = 0.5;                      
                puffs_opposees[num_puffs_opposees].t_emis = t;                   
                puffs_opposees[num_puffs_opposees].Q_emis = emissions();
                num_puffs_opposees++;
            }

            temps_prochaine_emission += 0.5; // 2 vehicles per second per lane
        }

        double C_traffic_total_mg = 0.0;

        // Calculate concentration from Lane 1
        for (int i = 0; i < num_puffs_meme_sens; i++) {
            C_traffic_total_mg += calc_puff_concentration(
                puffs_meme_sens[i], 
                t, 
                X_VELO, 
                y_cycliste, 
                1.5,
                1
            );
        }

        // Calculate concentration from Lane 2
        for (int i = 0; i < num_puffs_opposees; i++) {
            // Note: For oncoming traffic, the puff moves in -Y direction (V_VOITURE is negative)
            // We need to pass a negative velocity to the function, or handle it inside.
            // For simplicity, we'll let the function handle it, but we need to tell it.
            C_traffic_total_mg += calc_puff_concentration(
                puffs_opposees[i], 
                t, 
                X_VELO, 
                y_cycliste, 
                1.5,
                -1
            );
        }

        // UNIT CONVERSION (mg/m^3 -> µg/m^3)
        double C_traffic_ug = C_traffic_total_mg * 1000.0;
        double C_total = C_background + C_traffic_ug;
        if (C_traffic_ug > C_traffic_max) C_traffic_max = C_traffic_ug;

        // Write results to CSV
        fprintf(f, "%.1f, %.2f, %.12e, %.12e\n", t, C_background, C_traffic_ug, C_total);
        t += DT;
    }
    fclose(f);
    printf("Simulation completed. Max C_traffic = %.3e ug/m3\n", C_traffic_max);
    return 0;
}