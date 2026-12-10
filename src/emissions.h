#ifndef EMISSIONS_H
#define EMISSIONS_H

/**
 * ============================================================
 * CALCULATE NO2 MASS EMITTED BY ONE VEHICLE
 *
 * Calculates the mass of NO2 [mg] released by one vehicle during
 * the emission interval dt_emission. The fleet is modeled as a mix
 * of petrol and diesel cars, weighted by DIESEL_SHARE.
 *
 * Method:
 *   1. E_NOX_avg = (1 - DIESEL_SHARE)*E_NOX_PETROL + DIESEL_SHARE*E_NOX_DIESEL
 *   2. F_NO2_avg = (1 - DIESEL_SHARE)*F_NO2_PETROL + DIESEL_SHARE*F_NO2_DIESEL
 *   3. E_NO2_avg = F_NO2_avg * E_NOX_avg
 *   4. Q_rate    = (E_NO2_avg / 1000.0) * V_CAR
 *   5. mass      = Q_rate * dt_emission
 *
 * Sources:
 *   - NAEI (2026), "Primary NO2 Emission Factors for Road Vehicles",
 *     Base 2026 (v1.1, March 2026), UK National Atmospheric Emissions Inventory.
 *     Sheet 'By Euro': Euro 6 petrol F_NO2 = 0.043, Euro 6 diesel F_NO2 = 0.245.
 *
 * Inputs:
 *   dt_emission : Emission interval [s]
 *
 * Output:
 *   mass_NO2    : NO2 mass contained in one puff [mg]
 * ============================================================
 */
double emissions(double dt_emission);

#endif 