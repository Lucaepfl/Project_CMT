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
 *   1. E_NO2_petrol = F_NO2_PETROL * E_NOX_PETROL ;  E_NO2_diesel = F_NO2_DIESEL * E_NOX_DIESEL
 *   2. E_NO2_avg    = (1 - DIESEL_SHARE) * E_NO2_petrol + DIESEL_SHARE * E_NO2_diesel
 *   3. Q_rate       = (E_NO2_avg / 1000.0) * V_CAR
 *   4. mass         = Q_rate * dt_emission
 *
 * Sources:
 *   - E_NOX_PETROL / E_NOX_DIESEL: SwissCarInfo (2026), "Euro Standards: Emission Guide"
 *     (Euro 6d: 60 mg/km petrol, 80 mg/km diesel).
 *   - NAEI (2026), "Primary NO2 Emission Factors for Road Vehicles",
 *     Base 2026 (v1.1, March 2026), UK National Atmospheric Emissions Inventory.
 *     Sheet 'By Euro': Euro 6 petrol F_NO2 = 0.043, Euro 6 diesel F_NO2 = 0.245.
 * 
 * AI use: docstring and inline source citations assisted by DeepSeek (DeepSeek-AI);
 *      reviewed and validated by the authors.
 *
 * Inputs:
 *   dt_emission : Emission interval [s]
 *
 * Output:
 *   mass_NO2    : NO2 mass contained in a single puff [mg]
 * ============================================================
 */
double emissions(double dt_emission);

#endif 