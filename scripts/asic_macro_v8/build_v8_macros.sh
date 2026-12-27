#!/bin/bash
set -e
MACROS="fsm_control bmu acs pmu tbd tbu"

for M in $MACROS; do
    echo "========================================"
    echo " Building v8 sequential macro: $M"
    echo "========================================"
    mkdir -p build/asic_macro_v8/macros/$M
    genus -no_gui -execute "set MOD_NAME $M" -files scripts/asic_macro_v8/syn_macro_v8.tcl -log build/asic_macro_v8/macros/$M/genus.log
    innovus -no_gui -execute "set MOD_NAME $M" -files scripts/asic_macro_v8/pnr_macro_v8.tcl -log build/asic_macro_v8/macros/$M/innovus.log
done

echo "=== ALL 6 V8 SEQUENTIAL MACROS BUILT ==="
