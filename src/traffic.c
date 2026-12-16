#include <math.h>
#include <stdio.h>

#include "traffic.h"
#include "../data/params.h"
#include "emissions.h"

void emit_lane(Puff *puffs, int *num_puffs, double t, double y_cyclist,
               double x_lane, int direction, double spacing, double phase) {

    // --- 1. Lattice shift ---
    // Vehicles advance along Y at the car speed V_CAR.
    // The whole lattice is shifted by V_CAR * t in the direction of traffic.
    double shift = direction * V_CAR * t;

    // --- 2. Find vehicles in the window ---
    // The 'spacing' argument [m] was pre-computed in main.c from the daily 
    // traffic (TJM [veh/day]) to represent the average distance between two vehicles.
    // Source: This "constant spacing" approach (fundamental traffic flow equation
    // Flow = Speed x Density; Lu & Meng 2013, Sec. 2, Eq. 1, p. 2) is standard in
    // traffic emission models like COPERT (cited in HBEFA 5.1, p. 11).
    //
    // The 'phase' shifts the whole line of vehicles of this lane along Y.
    // Without it, all lanes would carry vehicles at the SAME y (cars side by side 
    // in every lane), which creates artificial simultaneous peaks. 
    // Each lane gets a different phase (computed in main.c).
    //
    // We compute the indices n_min and n_max of the first and last vehicles
    // that fall inside [y_cyclist - HALF_WINDOW, y_cyclist + HALF_WINDOW].
    long n_min = (long) ceil((y_cyclist - HALF_WINDOW - shift - phase) / spacing);
    long n_max = (long) floor((y_cyclist + HALF_WINDOW - shift - phase) / spacing);

    // --- 3. Emit puffs ---
    for (long n = n_min; n <= n_max; n++) {
        
        // Safety check: prevent memory overflow
        if (*num_puffs >= MAX_PUFFS) {
            fprintf(stderr, "Warning: MAX_PUFFS reached (%d)\n", MAX_PUFFS);
            return;
        }

        // Fill the Puff structure at the current index
        puffs[*num_puffs].x         = x_lane;
        puffs[*num_puffs].y         = n * spacing + phase + shift;
        puffs[*num_puffs].z         = Z_EXHAUST;
        puffs[*num_puffs].t_emis    = t;
        puffs[*num_puffs].Q_emis    = emissions(DT_EMISSION);
        puffs[*num_puffs].direction = direction;
        
        // Move to the next available slot in the array
        (*num_puffs)++;

    }
    
}