#!/bin/bash
# run_all.sh: regenerate params_scenario_XX.c, compile, run all 32 scenarios,
#             and run the MATLAB post-processing.
#
# Usage: ./run_all.sh
# This script:
#   1. Runs export_to_c.m in MATLAB (generates data/params_scenario_XX.c)
#   2. Runs make run-all (compiles and runs 32 scenarios)
#   3. Runs the MATLAB post-processing (compare_scenarios, convergence_test,
#      main_analysis for scenario 00)
#   4. Checks that the 32 CSV files and the figures were generated
#
# Note: the report (docs/report.pdf) is compiled on Overleaf and copied
#       manually into docs/ (the VDI does not have the 'float' package).

set -e  # stop on error

echo "=========================================="
echo " 1. Running export_to_c.m in MATLAB"
echo "=========================================="
cd matlab
/opt/matlab/R2021b/bin/matlab -batch "export_to_c"
cd ..

echo ""
echo "=========================================="
echo " 2. Running make run-all"
echo "=========================================="
make run-all

echo ""
echo "=========================================="
echo " 3. Running MATLAB post-processing"
echo "=========================================="
cd matlab
/opt/matlab/R2021b/bin/matlab -batch "compare_scenarios"
/opt/matlab/R2021b/bin/matlab -batch "convergence_test"
/opt/matlab/R2021b/bin/matlab -batch "main_analysis"
cd ..

echo ""
echo "=========================================="
echo " 4. Checking outputs"
echo "=========================================="
echo "CSV files in results/simulation_output/:"
ls results/simulation_output/scenario_*.csv | wc -l
echo "Figures in docs/figures/:"
ls docs/figures/*.png 2>/dev/null | wc -l
echo "Figures in results/figures/:"
ls results/figures/*.png 2>/dev/null | wc -l
echo "Report PDF:"
ls -lh docs/report.pdf

echo ""
echo "=========================================="
echo " DONE. All scenarios and figures completed."
echo "=========================================="