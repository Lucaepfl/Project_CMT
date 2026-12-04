#include <math.h>
#include <stdio.h>

#include "emissions.h"
#include "../data/params.h"

// Returns the NO2 mass [mg] released by ONE vehicle during dt_emission [s].
double emissions(double dt_emission) {

    // E_NO2 is in mg/(km * vehicle).
    // Convert it to mg/m by dividing by 1000, then multiply by the vehicle speed [m/s] 
    // to get the emission rate in mg/s for ONE moving vehicle.
    double E_NO2 = F_NO2 * E_NOX;
    double Q_rate = (E_NO2 / 1000.0) * V_CAR;   // [mg/s]

    // A puff carries a MASS: rate [mg/s] * emission interval [s] = mass [mg]
    return Q_rate * dt_emission;
}