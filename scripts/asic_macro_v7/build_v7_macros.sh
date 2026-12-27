#!/bin/bash
set -e
MACROS="fsm_control bmu acs pmu tbd tbu"

for M in $MACROS; do
    echo "========================================"
    echo " Building v7 macro: $M"
    echo "========================================"
    mkdir -p build/asic_macro_v7/macros/$M
    genus -no_gui -execute "set MOD_NAME $M" -files scripts/asic_macro_v7/syn_macro_v7.tcl -log build/asic_macro_v7/macros/$M/genus.log
    innovus -no_gui -execute "set MOD_NAME $M" -files scripts/asic_macro_v7/pnr_macro_v7.tcl -log build/asic_macro_v7/macros/$M/innovus.log
done

echo "=== ALL 6 V7 MACROS BUILT ==="
