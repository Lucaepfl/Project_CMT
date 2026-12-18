#include <stdio.h>
#include <math.h>
#include <stdlib.h>

#include "puff.h"
#include "../data/params.h"
#include "emissions.h"
#include "traffic.h"          

/**
 * ============================================================
 * MAIN SIMULATION LOOP
 *
 * Orchestrates the dispersion simulation for a single scenario.
 * 1. Initializes the geometry (lanes, spacing).
 * 2. Loops over time (from 0 to SIMULATION_DURATION).
 * 3. Emits puffs (via traffic.c).
 * 4. Sums the concentration at the cyclist (via puff.c).
 * 5. Writes the results to a CSV file.
 *
 * The scenario parameters (TJM, lanes, stability, etc.) are 
 * loaded from the generated params_scenario_XX.c file.
 * ============================================================
 */
int main() {
    
    // --- 1. Initialization ---
    
    double t = 0.0;
    double y_cyclist = 0.0;
    
    // The cyclist is at a fixed lateral position (x is across the road)
    double x_cyclist = X_CYCLIST_0 + X_VELO;    

    // Pre-allocate the array of puffs (static to avoid stack overflow)
    static Puff puffs[MAX_PUFFS];   // MAX_PUFFS comes from traffic.h
    int num_puffs = 0;

    // Traffic macroscopic properties:
    // TJM is split equally between all lanes. 
    // q_lane is the flow rate per lane [veh/s].
    // spacing is the distance between two consecutive vehicles [m].
    // Safety check: q_lane must be > 0 (suggested by Claude (Anthropic), reviewed by the authors).
    double q_lane = (TJM / N_LANES) / 86400.0;
    if (q_lane <= 0.0) {
        fprintf(stderr, "Error: TJM must be > 0 (q_lane = %g)\n", q_lane);
        return 1;
    }
    double spacing = V_CAR / q_lane;
    
    // Timing variables
    double next_emission_time = 0.0;
    double C_traffic_max = 0.0;

    // Output file setup (one CSV per scenario)
    char filename[256];
    snprintf(filename, sizeof(filename), "results/simulation_output/scenario_%02d.csv", SCENARIO_ID);    
    FILE *f = fopen(filename, "w");
    if (f == NULL) {
        printf("Error opening file %s\n", filename);
        return 1;
    }
    fprintf(f, "time_s,C_background,C_traffic,C_total\n");

    // --- 2. Time-stepping loop ---
    while (t <= SIMULATION_DURATION) {
        
        // Update cyclist position along the road
        y_cyclist = V_CYCLIST * t;

        // Emission phase
        // We emit new puffs every DT_EMISSION seconds
        if (t >= next_emission_time) {
            
            // Remove old puffs (in place) to free memory
            int k = 0;
            for (int i = 0; i < num_puffs; i++) {
                if (t - puffs[i].t_emis <= AGE_MAX) puffs[k++] = puffs[i];
            }
            num_puffs = k;

            // Emit puffs for all lanes
            for (int i = 0; i < N_LANES; i++) {
                // Stagger the lanes along Y so that vehicles of different lanes 
                // are not side by side. Lane i has phase i * spacing / N_LANES.
                // This avoids artificial simultaneous peaks.
                // Note: if N_LANES = 1, phase = 0 (no staggering, single lane).
                double phase = (double) i * spacing / N_LANES;
                emit_lane(puffs, &num_puffs, t, y_cyclist, LANES_X[i], LANES_DIR[i], spacing, phase);
            }

            next_emission_time += DT_EMISSION;
        }

        // Concentration calculation phase
        // Sum the contribution of all active puffs at the cyclist position        
        double C_traffic_total_mg = 0.0;
        for (int i = 0; i < num_puffs; i++) {
            C_traffic_total_mg += calc_puff_concentration(puffs[i], t, x_cyclist, y_cyclist, Z_CYCLIST);        
        }

        // Unit conversion and total concentration 
        // Convert mg/m^3 -> ug/m^3, and add background concentration        
        double C_traffic_ug = C_traffic_total_mg * 1000.0;
        double C_total = C_BACKGROUND + C_traffic_ug;
        if (C_traffic_ug > C_traffic_max) C_traffic_max = C_traffic_ug;

        // Write results to CSV
        // Standard CSV format for easy loading into MATLAB/Python.        
        fprintf(f, "%.4f, %.4f, %.12e, %.12e\n", t, C_BACKGROUND, C_traffic_ug, C_total);
        t += TIME_STEP;
    }
    
    // --- 3. Cleanup and summary ---
    fclose(f);
    printf("Simulation completed. Max C_traffic = %.3e ug/m3\n", C_traffic_max);

    return 0;
    
}

