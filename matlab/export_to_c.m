function export_to_c()

    % Generates:
    %   data/params.h                 (extern declarations, common to all scenarios)
    %   data/params_scenario_XX.c     (XX = 00 for the 1st scenario, 01 for the 2nd, ...)
    %
    % Each scenario file contains ALL parameters: the defaults of parameters.m,
    % overridden by the fields given in the scenario struct.
    %
    % Lanes: N_LANES, LANES_X[] (lateral position of each lane [m]) and LANES_DIR[]
    % (+1 = same direction as the cyclist, -1 = oncoming). If a scenario does not define
    % LANES_X / LANES_DIR, there are 2 lanes: X_CAR_SAME_DIR (+1) and X_CAR_OPPOSITE (-1).

    % --- Resolve paths relative to this script, not to the current directory ---
    script_dir   = fileparts(mfilename('fullpath'));
    project_root = fileparts(script_dir);
    data_dir     = fullfile(project_root, 'data');
    if ~exist(data_dir, 'dir')
        error('Data directory not found: %s', data_dir);
    end

    p = parameters();

    % List of exported parameters, in order. Entries starting with '%' are section titles.
    % The SAME list is used for params.h and for the .c files, so they can never differ.
    names = {
        '% --- General ---'
        'SIMULATION_DURATION'
        'TIME_STEP'
        '% --- Traffic ---'
        'V_CYCLIST'
        'V_CAR'
        'X_CAR_SAME_DIR'
        'X_CAR_OPPOSITE'
        'Z_EXHAUST'
        'TJM'
        'OVERTAKING_RATE'
        '% --- Wind ---'
        'V_WIND'
        'WIND_X'
        'WIND_Y'
        '% --- Cyclist ---'
        'Q_BREATH'
        'X_CYCLIST_0'
        'X_VELO'
        'Z_CYCLIST'
        '% --- Person at rest ---'
        'Q_BREATH_REST'
        '% --- Emissions ---'
        'E_NOX_PETROL'
        'E_NOX_DIESEL'
        'F_NO2_PETROL'
        'F_NO2_DIESEL'
        'DIESEL_SHARE'        
        '% --- Puff Model ---'
        'DISTANCE_MIN'
        'DT_EMISSION'
        'AGE_MAX'
        'HALF_WINDOW'
        'SIGMA_Y0'
        'SIGMA_Z0'
        'STAB'
        'HM'
        '% --- Environment ---'
        'C_BACKGROUND'
    };

    % --- 1. params.h (common header) ---
    fid = fopen(fullfile(data_dir, 'params.h'), 'w');
    if fid == -1, error('Unable to open params.h for writing.'); end
    fprintf(fid, '#ifndef PARAMS_H\n#define PARAMS_H\n\n');
    fprintf(fid, 'extern const double PI;\n');
    fprintf(fid, 'extern const int SCENARIO_ID;\n\n');   % declare SCENARIO_ID

    for i = 1:numel(names)
        if names{i}(1) == '%'
            fprintf(fid, '\n// %s\n', strtrim(names{i}(2:end)));
        else
            if strcmp(names{i}, 'STAB')
                fprintf(fid, 'extern const int %s;\n', names{i});  
            else
                fprintf(fid, 'extern const double %s;\n', names{i});
            end
        end
    end

    fprintf(fid, '\n// --- Lanes ---\n');
    fprintf(fid, 'extern const int N_LANES;\n');
    fprintf(fid, 'extern const double LANES_X[];\n');
    fprintf(fid, 'extern const int LANES_DIR[];\n');
    fprintf(fid, '\n#endif\n');
    fclose(fid);

    % --- 2. one params_scenario_XX.c per scenario ---
    for s = 1:numel(p.scenarios)
        sc = p.scenarios{s};
        id = s - 1;                       % 00 = first scenario (standard)

        % Defaults (2 lanes), then overrides: every field of the scenario except 'name'
        q = p;
        over = setdiff(fieldnames(sc), {'name'});
        for i = 1:numel(over)
            q.(over{i}) = sc.(over{i});
        end
        
        % Compute LANES_X / LANES_DIR AFTER overrides
        if ~isfield(sc, 'LANES_X')
            q.LANES_X   = [q.X_CAR_SAME_DIR, q.X_CAR_OPPOSITE];
            q.LANES_DIR = [1, -1];
        end
        
        if numel(q.LANES_X) ~= numel(q.LANES_DIR)
            error('Scenario %s: LANES_X and LANES_DIR must have the same length.', sc.name);
        end

        % V_WIND must follow WIND_X / WIND_Y
        q.V_WIND = hypot(q.WIND_X, q.WIND_Y);

        filename = fullfile(data_dir, sprintf('params_scenario_%02d.c', id));
        fid = fopen(filename, 'w');
        if fid == -1, error('Unable to open %s for writing.', filename); end

        fprintf(fid, '#include "params.h"\n\n');
        fprintf(fid, '// Scenario %02d: %s\n\n', id, sc.name);
        fprintf(fid, 'const double PI = 3.14159265358979323846;\n');
        fprintf(fid, 'const int SCENARIO_ID = %d;\n', id);   % define SCENARIO_ID here

        for i = 1:numel(names)
            if names{i}(1) == '%'
                fprintf(fid, '\n// %s\n', strtrim(names{i}(2:end)));
            else
                if ~isfield(q, names{i})
                    error('Parameter %s is missing in parameters.m', names{i});
                end
                val = q.(names{i});
                if ischar(val)
                    % Stability class: convert 'D' to index 4
                    idx = find(q.STAB_CLASSES == val, 1);
                    if isempty(idx)
                        error('Unknown stability class: %s', val);
                    end
                    fprintf(fid, 'const int %s = %d;   // %s\n', names{i}, idx, val);
                else
                    fprintf(fid, 'const double %s = %.10g;\n', names{i}, val);
                end
            end
        end

        % Lanes
        nl   = numel(q.LANES_X);
        xs   = strjoin(arrayfun(@(v) sprintf('%.10g', v), q.LANES_X,   'UniformOutput', false), ', ');
        dirs = strjoin(arrayfun(@(v) sprintf('%d', v),    q.LANES_DIR, 'UniformOutput', false), ', ');
        fprintf(fid, '\n// --- Lanes ---\n');
        fprintf(fid, 'const int N_LANES = %d;\n', nl);
        fprintf(fid, 'const double LANES_X[%d] = {%s};\n', nl, xs);
        fprintf(fid, 'const int LANES_DIR[%d] = {%s};\n', nl, dirs);
        fclose(fid);

        fprintf('  Generated %s (%s, %d lanes, V_WIND = %.2f m/s)\n', ...
                sprintf('params_scenario_%02d.c', id), sc.name, nl, q.V_WIND);
    end

    disp('params.h and all params_scenario_XX.c files successfully generated!');
end