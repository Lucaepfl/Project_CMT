#include "emissions.h"
#include "../data/params.h"

double emissions(void) {

    // E_NO2 is in mg/(km * vehicle).
    // Convert it to mg/m by dividing by 1000, then multiply by the vehicle speed (m/s) 
    // to get the emission rate in mg/s for ONE moving vehicle.
    
    double E_NO2 = f_NO2 * E_NOX;
    double Q = (E_NO2 / 1000.0) * V_VOITURE;
    
    return Q;
}