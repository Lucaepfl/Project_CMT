#include <math.h>
#include <stdio.h>

#include "emissions.h"
#include "../data/params.h"

double emissions(double dt_emission) {

    // 1. NO2 emission of ONE petrol car and of ONE diesel car [mg/(km*veh)]
    // E_NOX_*: Euro 6 NOx emission limits (60 mg/km petrol, 80 mg/km diesel).
    // Source: Regulation (EC) No 715/2007 (TO CHANGE: check the values in the text).
    // F_NO2_*: fraction of NOx emitted directly as NO2.
    // Source: NAEI (2026), Primary NO2 Emission Factors for Road Vehicles, Base 2026 (v1.1,
    //   March 2026), sheet 'By Euro': Euro 6 petrol cars 0.043, Euro 6 diesel cars 0.245.
    double E_NO2_petrol = F_NO2_PETROL * E_NOX_PETROL;
    double E_NO2_diesel = F_NO2_DIESEL * E_NOX_DIESEL;

    // 2. Fleet-average NO2 emission per vehicle [mg/(km*veh)].
    // Weighted mean of the PRODUCTS: a vehicle emits E_NOX * F_NO2 of its own type, not the product
    // of the fleet averages. Concentrations are linear in the emitted mass, so the average emission
    // gives the mean concentration of a fleet with this share of diesel cars.
    double E_NO2_avg = (1.0 - DIESEL_SHARE) * E_NO2_petrol
                     +        DIESEL_SHARE  * E_NO2_diesel;

    // 3. Convert to mg/s.
    // Divide by 1000 to go from /km to /m, then multiply by the vehicle speed V_CAR [m/s].
    double Q_rate = (E_NO2_avg / 1000.0) * V_CAR;   // [mg/s]

    // 4. Mass conservation: rate * time = mass.
    // This mass is stored in the 'Q_emis' field of the Puff structure.
    return Q_rate * dt_emission;
}