#include <stdio.h>
#include <math.h>
#include <stdlib.h>

#include "puff.h"
#include "../data/params.h"
#include "emissions.h"

#define MAX_PUFFS 1500 // Maximum number of puffs per lane

int main() {
    double t = 0.0;
    double y_cyclist = 0.0; // Cyclist position along the road (Y-axis)
    
    Puff puffs_same_dir[MAX_PUFFS]; 
    int num_puffs_same_dir = 0;

    Puff puffs_opposite[MAX_PUFFS]; 
    int num_puffs_opposite = 0;

    // Emit new puffs every 0.5 seconds to simulate continuous traffic in both lanes
    double next_emission_time = 0.0;
    double C_traffic_max = 0.0;

    FILE *f = fopen("matlab/Results/output.csv", "w");    
    if (f == NULL) {
        printf("Error opening file output.csv\n");
        return 1;
    }
    fprintf(f, "time_s,C_background_ug_m3,C_traffic_ug_m3,C_total_ug_m3\n");

    while (t <= SIMULATION_DURATION) {
        y_cyclist = V_CYCLIST * t;

        // Emit new puffs for BOTH lanes simultaneously
        if (t >= next_emission_time) {
            
            // Lane 1: Same direction (x = 0)
            if (num_puffs_same_dir < MAX_PUFFS) {
                puffs_same_dir[num_puffs_same_dir].x = X_CAR_SAME_DIR; 
                puffs_same_dir[num_puffs_same_dir].y = y_cyclist;               
                puffs_same_dir[num_puffs_same_dir].z = Z_EXHAUST;                      
                puffs_same_dir[num_puffs_same_dir].t_emis = t;                   
                puffs_same_dir[num_puffs_same_dir].Q_emis = emissions();
                num_puffs_same_dir++;
            }

            // Lane 2: Oncoming traffic (x = 5.0)
            if (num_puffs_opposite < MAX_PUFFS) {
                puffs_opposite[num_puffs_opposite].x = X_CAR_OPPOSITE; 
                puffs_opposite[num_puffs_opposite].y = y_cyclist; // The car is at the same Y, but going the opposite way
                puffs_opposite[num_puffs_opposite].z = Z_EXHAUST;                      
                puffs_opposite[num_puffs_opposite].t_emis = t;                   
                puffs_opposite[num_puffs_opposite].Q_emis = emissions();
                num_puffs_opposite++;
            }

            next_emission_time += 0.5; // 2 vehicles per second per lane
        }

        double C_traffic_total_mg = 0.0;

        // Calculate concentration from Lane 1
        for (int i = 0; i < num_puffs_same_dir; i++) {
            C_traffic_total_mg += calc_puff_concentration(
                puffs_same_dir[i], 
                t, 
                X_VELO, 
                y_cyclist, 
                1.5,
                1
            );
        }

        // Calculate concentration from Lane 2
        for (int i = 0; i < num_puffs_opposite; i++) {
            // Note: For oncoming traffic, the puff moves in -Y direction (V_VOITURE is negative)
            // We need to pass a negative velocity to the function, or handle it inside.
            // For simplicity, we'll let the function handle it, but we need to tell it.
            C_traffic_total_mg += calc_puff_concentration(
                puffs_opposite[i], 
                t, 
                X_VELO, 
                y_cyclist, 
                1.5,
                -1
            );
        }

        // UNIT CONVERSION (mg/m^3 -> µg/m^3)
        double C_traffic_ug = C_traffic_total_mg * 1000.0;
        double C_total = C_BACKGROUND + C_traffic_ug;
        if (C_traffic_ug > C_traffic_max) C_traffic_max = C_traffic_ug;

        // Write results to CSV
        fprintf(f, "%.1f, %.2f, %.12e, %.12e\n", t, C_BACKGROUND, C_traffic_ug, C_total);
        t += TIME_STEP;
    }
    fclose(f);
    printf("Simulation completed. Max C_traffic = %.3e ug/m3\n", C_traffic_max);
    return 0;
}