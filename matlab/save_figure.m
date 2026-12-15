function save_figure(fig, base, dpi)
    % ============================================================
    %  save_figure.m
    %  CMT project - MATLAB post-processing: figure export
    %
    %  Purpose : save a figure as a PNG file with the same settings in all
    %            the scripts (one single place to change the format). The figures 
    %            are saved in the folder specified by the calling script.
    %  Usage   : save_figure(fig, fullfile(fig_dir, 'fig_01_name'), 300)
    %            The folder must already exist (the calling script creates
    %            it with mkdir).
    %  Input   : fig  : figure handle
    %            base : full path of the file, WITHOUT extension
    %            dpi  : resolution [dots per inch]
    %  Output  : <base>.png
    %  Requires: MATLAB R2017b+ (exportgraphics used if R2020a+, else print)
    %  Used by : compare_scenarios.m, convergence_test.m, plot_results.m
    %  AI use  : the try and catch method written with Claude (Anthropic); reviewed by the team.
    % ============================================================
    try
        exportgraphics(fig, [base '.png'], 'Resolution', dpi);
    catch
        print(fig, [base '.png'], '-dpng', sprintf('-r%d', dpi));
    end
end