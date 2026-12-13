
function M_inh = calculate_dose(time, concentration, Q)
% CALCULATE_DOSE  Inhaled mass of a pollutant over a trajectory.
%
%   M_inh = CALCULATE_DOSE(time, concentration, Q) computes
%       M_inh = integral of C(t) * Q dt
%   using the trapezoidal rule (piecewise-linear C(t), 2nd-order accurate,
%   valid for non-uniform time steps).
%
%   Inputs:
%     time          [s]      Strictly increasing time vector
%     concentration [ug/m^3] Concentration at the cyclist's position,
%                            sampled at each element of 'time'
%     Q             [m^3/s]  Breathing flow rate: scalar (constant) or
%                            vector the same size as 'time'
%
%   Output:
%     M_inh         [ug]     Total inhaled mass
%
%   Units: [ug/m^3] * [m^3/s] * [s] = [ug]
%
%   Assumptions: Q constant unless a vector is given; 100% of the inhaled
%   pollutant is counted (no deposition/absorption fraction). In our simulation, we consider
%   the cyclist's breathing rate to be constant during an hour, taking a representative value
%   for the cyclist's activity level.

        % Ensure column vectors
        time = time(:);
        concentration = concentration(:);
        
        % Check dimensions
        if length(time) ~= length(concentration)
            error('Time and concentration vectors must have the same length.');
        end
        
        % Calculate inhaled dose using trapezoidal integration
        M_inh = trapz(time, concentration .* Q);
    
    end
