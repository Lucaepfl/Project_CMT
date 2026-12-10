#include <math.h>
#include <stdio.h>

#include "emissions.h"
#include "../data/params.h"

double emissions(double dt_emission) {

    // 1. Fleet-average NOx emission limit [mg/(km*veh)]
    // Source: NAEI (2026), Euro 6 limits (60 mg/km petrol, 80 mg/km diesel).
    double E_NOX_avg = (1.0 - DIESEL_SHARE) * E_NOX_PETROL
                     +         DIESEL_SHARE  * E_NOX_DIESEL;

    // 2. Fleet-average NO2/NOx fraction [-]
    // Source: NAEI (2026), Primary NO2 factors (0.043 petrol, 0.245 diesel).
    double F_NO2_avg = (1.0 - DIESEL_SHARE) * F_NO2_PETROL
                     +         DIESEL_SHARE  * F_NO2_DIESEL;

    // 3. NO2 emission per vehicle [mg/(km*veh)]
    double E_NO2_avg = F_NO2_avg * E_NOX_avg;

    // 4. Convert to mg/s.
    // Divide by 1000 to go from /km to /m, then multiply by the vehicle speed V_CAR [m/s].
    double Q_rate = (E_NO2_avg / 1000.0) * V_CAR;   // [mg/s]

    // 5. Mass conservation: rate * time = mass.
    // This mass is stored in the 'Q_emis' field of the Puff structure.
    return Q_rate * dt_emission;
}