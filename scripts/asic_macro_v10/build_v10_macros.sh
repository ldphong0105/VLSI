#!/bin/bash
set -e
MACROS="fsm_control bmu acs pmu tbd tbu"

for M in $MACROS; do
    echo "========================================"
    echo " Building v10 optimized macro: $M"
    echo "========================================"
    mkdir -p build/asic_macro_v10/macros/$M
    genus -no_gui -execute "set MOD_NAME $M" -files scripts/asic_macro_v10/syn_macro_v10.tcl -log build/asic_macro_v10/macros/$M/genus.log
    innovus -no_gui -execute "set MOD_NAME $M" -files scripts/asic_macro_v10/pnr_macro_v10.tcl -log build/asic_macro_v10/macros/$M/innovus.log
done

echo "=== ALL 6 V10 OPTIMIZED MACROS BUILT ==="
