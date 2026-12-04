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

    // Traffic: TJM is split equally between the two directions.
    // q [veh/s per lane], spacing [m] between two consecutive vehicles of the same lane.
    double q_lane = (TJM / 2.0) / 86400.0;
    double spacing = V_CAR / q_lane;

    // Emit new puffs every second to simulate continuous traffic in both lanes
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

        if (t >= next_emission_time) {
            // Remove old puffs (in place)
            int k = 0;
            for (int i = 0; i < num_puffs; i++) {
                if (t - puffs[i].t_emis <= AGE_MAX) puffs[k++] = puffs[i];
            }
            num_puffs = k;

            // Lane 1: same direction as the cyclist (x = 0, +Y)
            emit_lane(puffs, &num_puffs, t, y_cyclist, X_CAR_SAME_DIR, +1, spacing);
            
            // Lane 2: oncoming traffic (x = 5.0, -Y)
            emit_lane(puffs, &num_puffs, t, y_cyclist, X_CAR_OPPOSITE, -1, spacing);

            next_emission_time += DT_EMISSION;
        }

        // Concentration at the cyclist: sum over all puffs (both lanes)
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