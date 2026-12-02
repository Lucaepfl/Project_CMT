
function M_inh = calculate_dose(time, concentration, Q)

    % ============================================================
    % CALCULATE INHALED DOSE
    %
    % Inputs:
    %   time            : Time vector [s]
    %   concentration   : Concentration vector [ug/m3]
    %   Q               : Breathing flow rate [m3/s]
    %
    % Output:
    %   M_inh           : Inhaled mass [ug]
    % ============================================================
    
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
