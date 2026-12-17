#ifndef TRAFFIC_H
#define TRAFFIC_H

#include "puff.h"

#define MAX_PUFFS 100000      // Max puffs alive; 50'000 is not enough for wind-along-road
                              // scenarios (HALF_WINDOW = 1000 m, AGE_MAX = 480 s)

/**
 * ============================================================
 * EMIT PUFFS FOR ONE LANE
 *
 * Emits one puff for every vehicle of a single lane that is
 * currently inside the spatial window around the cyclist.
 *
 * Method:
 *   Vehicles are placed on a regular lattice (constant spacing).
 *   The spacing is pre-computed in main.c from the daily traffic (TJM [veh/day]):
 *   spacing = V_CAR / (TJM / N_LANES / 86400). 
 *   This constant-flow assumption is standard in macroscopic traffic models 
 *   (see e.g. the COPERT methodology referenced in HBEFA 5.1, p. 11). 
 *
 * Sources:
 *   - HBEFA 5.1 (2025), "Handbook of emission factors for road transport":
 *     validates the macroscopic traffic flow approach (average speed, fleet composition)
 *     and references the COPERT methodology (p. 11), which uses average daily traffic
 *     (TJM) to compute emissions.
 *   - Lu & Meng (2013), "Analysis of Traffic Speed-Density Regression Models",
 *     Proceedings of the EASTS, Vol. 9, Section 2, Eq. 1 (p. 2):
 *     fundamental traffic flow equation (Flow = Speed × Density),
 *     which gives Spacing = Speed / Flow rate.
 *   - Jia et al. (2025), Scientific Reports 15:18710 (puff emission
 *     interval and tracking methods).
 * 
 * AI use: safety check on MAX_PUFFS (memory overflow) suggested by Claude
 *      (Anthropic); reviewed and validated by the authors.
 *
 * Inputs:
 *   puffs       : Array of Puff structures to fill
 *   num_puffs   : Pointer to the current number of puffs in the array
 *   t           : Current simulation time [s]
 *   y_cyclist   : Current y-position of the cyclist [m]
 *   x_lane      : Lateral position of this lane [m]
 *   direction   : +1 (same direction) or -1 (oncoming)
 *   spacing     : Distance between two consecutive vehicles [m]
 *   phase       : Offset applied to the lattice [m]
 *
 * Output:
 *   Updates the 'puffs' array and increments 'num_puffs'.
 * ============================================================
 */
void emit_lane(Puff *puffs, int *num_puffs, double t, double y_cyclist,
               double x_lane, int direction, double spacing, double phase);

#endif 