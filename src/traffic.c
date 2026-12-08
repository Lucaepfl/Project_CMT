#include <math.h>
#include <stdio.h>

#include "traffic.h"
#include "../data/params.h"
#include "emissions.h"

void emit_lane(Puff *puffs, int *num_puffs, double t, double y_cyclist,
               double x_lane, int direction, double spacing, double phase) {

    double shift = direction * V_CAR * t;

    // 'phase' shifts the whole line of vehicles of this lane along Y.
    // Without it, all lanes would carry vehicles at the SAME y (cars side by side in every lane),
    // which creates artificial simultaneous peaks. Each lane gets a different phase (see main.c).
    long n_min = (long) ceil((y_cyclist - HALF_WINDOW - shift - phase) / spacing);
    long n_max = (long) floor((y_cyclist + HALF_WINDOW - shift - phase) / spacing);

    for (long n = n_min; n <= n_max; n++) {
        if (*num_puffs >= MAX_PUFFS) {
            fprintf(stderr, "Warning: MAX_PUFFS reached (%d)\n", MAX_PUFFS);
            return;
        }
        puffs[*num_puffs].x         = x_lane;
        puffs[*num_puffs].y         = n * spacing + phase + shift;
        puffs[*num_puffs].z         = Z_EXHAUST;
        puffs[*num_puffs].t_emis    = t;
        puffs[*num_puffs].Q_emis    = emissions(DT_EMISSION);
        puffs[*num_puffs].direction = direction;
        (*num_puffs)++;
    }
}