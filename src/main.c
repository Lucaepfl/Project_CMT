#include <stdio.h>
#include <math.h>
#include <stdlib.h>

#include "puff.h"
#include "../data/params.h"
#include "emissions.h"
#include "traffic.h"          

int main() {
    double t = 0.0;
    double y_cyclist = 0.0;
    double x_cyclist = X_CYCLIST_0 + X_VELO;    // constant: x is across the road

    static Puff puffs[MAX_PUFFS];   // MAX_PUFFS comes from traffic.h
    int num_puffs = 0;

    // Traffic: TJM is split equally between all the lanes (N_LANES = 2 in scenarios 00-08,
    // 4 in scenario 09). q [veh/s per lane], spacing [m] between two consecutive vehicles
    // of the same lane.
    double q_lane = (TJM / N_LANES) / 86400.0;
    double spacing = V_CAR / q_lane;

    // Emit new puffs every DT_EMISSION seconds to simulate continuous traffic in all lanes
    double next_emission_time = 0.0;
    double C_traffic_max = 0.0;
    
    char filename[256];
    snprintf(filename, sizeof(filename), "matlab/Results/scenario_%02d.csv", SCENARIO_ID);
    FILE *f = fopen(filename, "w");
    if (f == NULL) {
        printf("Error opening file %s\n", filename);
        return 1;
    }
    fprintf(f, "time_s,C_background,C_traffic,C_total\n");

    while (t <= SIMULATION_DURATION) {
        y_cyclist = V_CYCLIST * t;

        if (t >= next_emission_time) {
            // Remove old puffs (in place)
            int k = 0;
            for (int i = 0; i < num_puffs; i++) {
                if (t - puffs[i].t_emis <= AGE_MAX) puffs[k++] = puffs[i];
            }
            num_puffs = k;

            // All lanes. Lateral position and direction come from params_scenario_XX.c:
            //   scenarios 00-08: lane 0 = same direction (x = 1), lane 1 = oncoming (x = 5)
            //   scenario 09 (artery): 2 lanes same direction + 2 lanes oncoming
            for (int i = 0; i < N_LANES; i++) {
                // Stagger the lanes along Y so that vehicles of different lanes are not side by side.
                // Lane 0 has phase 0; lane i has phase i * spacing / N_LANES, which spreads
                // the lanes evenly along the road and avoids artificial simultaneous peaks.                
                double phase = (double) i * spacing / N_LANES;
                emit_lane(puffs, &num_puffs, t, y_cyclist, LANES_X[i], LANES_DIR[i], spacing, phase);
            }

            next_emission_time += DT_EMISSION;
        }

        // Concentration at the cyclist: sum over all puffs (all lanes)
        double C_traffic_total_mg = 0.0;
        for (int i = 0; i < num_puffs; i++) {
            C_traffic_total_mg += calc_puff_concentration(puffs[i], t, x_cyclist, y_cyclist, Z_CYCLIST);        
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