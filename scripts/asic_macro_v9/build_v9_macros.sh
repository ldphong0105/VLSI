#!/bin/bash
set -e
MACROS="fsm_control bmu acs pmu tbd tbu"

for M in $MACROS; do
    echo "========================================"
    echo " Building v9 optimized macro: $M"
    echo "========================================"
    mkdir -p build/asic_macro_v9/macros/$M
    genus -no_gui -execute "set MOD_NAME $M" -files scripts/asic_macro_v9/syn_macro_v9.tcl -log build/asic_macro_v9/macros/$M/genus.log
    innovus -no_gui -execute "set MOD_NAME $M" -files scripts/asic_macro_v9/pnr_macro_v9.tcl -log build/asic_macro_v9/macros/$M/innovus.log
done

echo "=== ALL 6 V9 OPTIMIZED MACROS BUILT ==="
