#!/bin/bash
set -e
MACROS="fsm_control bmu acs tbd traceback"

for M in $MACROS; do
    echo "========================================"
    echo " Building v12 macro: $M"
    echo "========================================"
    mkdir -p build/asic_macro_v12/macros/$M
    genus -no_gui -execute "set MOD_NAME $M" -files scripts/asic_macro_v12/syn_macro_v12.tcl -log build/asic_macro_v12/macros/$M/genus.log
    innovus -no_gui -execute "set MOD_NAME $M" -files scripts/asic_macro_v12/pnr_macro_v12.tcl -log build/asic_macro_v12/macros/$M/innovus.log
done

echo "=== ALL 5 V12 MACROS BUILT ==="
grep -H 'SIZE ' build/asic_macro_v12/macros/*/*.lef
