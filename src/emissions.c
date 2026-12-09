#include <math.h>
#include <stdio.h>

#include "emissions.h"
#include "../data/params.h"

// Returns the NO2 mass [mg] released by ONE vehicle during dt_emission [s].
// The fleet is a mix of petrol and diesel cars, with a diesel share DIESEL_SHARE.
double emissions(double dt_emission) {

    // Fleet-average NOx emission [mg/(km*veh)]
    double E_NOX_avg = (1.0 - DIESEL_SHARE) * E_NOX_PETROL
                     +         DIESEL_SHARE  * E_NOX_DIESEL;

    // Fleet-average NO2/NOx fraction [-]
    double F_NO2_avg = (1.0 - DIESEL_SHARE) * F_NO2_PETROL
                     +         DIESEL_SHARE  * F_NO2_DIESEL;

    // NO2 emission per vehicle [mg/(km*veh)]
    double E_NO2_avg = F_NO2_avg * E_NOX_avg;

    // Convert to mg/s (divide by 1000 to go from /km to /m, then multiply by V_CAR)
    double Q_rate = (E_NO2_avg / 1000.0) * V_CAR;   // [mg/s]

    // A puff carries a MASS: rate [mg/s] * emission interval [s] = mass [mg]
    return Q_rate * dt_emission;
}