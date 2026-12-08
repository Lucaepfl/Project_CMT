#ifndef TRAFFIC_H
#define TRAFFIC_H
 
#include "puff.h"
 
#define MAX_PUFFS 20000       // Maximum number of puffs alive at the same time
 
// Emits one puff for every vehicle of one lane located in the window
// [y_cyclist - HALF_WINDOW, y_cyclist + HALF_WINDOW] around the cyclist.
// Vehicles are on a regular lattice: y_n(t) = n * spacing + phase + direction * V_CAR * t.
// The direction (+1 or -1) is stored in each puff so that puff.c can advect it.
// 'phase' [m] shifts the lattice of this lane along Y (used to stagger the lanes).
void emit_lane(Puff *puffs, int *num_puffs, double t, double y_cyclist,
               double x_lane, int direction, double spacing, double phase);
 
#endif
 