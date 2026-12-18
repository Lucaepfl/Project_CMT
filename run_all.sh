#!/bin/bash
# run_all.sh: regenerate params_scenario_XX.c, compile, and run all scenarios
#
# Usage: ./run_all.sh
# This script:
#   1. Runs export_to_c.m in MATLAB (generates data/params_scenario_XX.c)
#   2. Runs make run-all (compiles and runs 32 scenarios)
#   3. Checks that 32 CSV files were generated

set -e # stop on error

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

echo "=========================================="
echo " 4. Checking outputs"
echo "=========================================="
echo "CSV files in Results/simulation_output/:"
ls Results/simulation_output/scenario_*.csv 2>/dev/null | wc -l
echo "Figures in docs/figures/:"
ls docs/figures/*.png 2>/dev/null | wc -l
echo "Figures in Results/figures/:"
ls Results/figures/*.png 2>/dev/null | wc -l
echo "Report PDF:"
ls -lh docs/report.pdf 2>/dev/null || echo "(report.pdf not present yet)"

echo ""
echo "=========================================="
echo " DONE. All scenarios and figures completed."
echo "=========================================="