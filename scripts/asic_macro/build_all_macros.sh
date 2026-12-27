#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/../.."

for m in bmu acs pmu tbd tbu fsm_control; do
    echo "=== SYN $m ==="
    genus -batch -execute "set MOD_NAME $m" -files scripts/asic_macro/syn_macro.tcl -log "build/asic_macro/macros/${m}/genus.log" > "build/asic_macro/macros/${m}_syn_stdout.log" 2>&1 || {
        mkdir -p "build/asic_macro/macros/${m}"
        echo "GENUS FAILED for $m"
        exit 1
    }
    echo "=== PNR $m ==="
    innovus -no_gui -execute "set MOD_NAME $m" -files scripts/asic_macro/pnr_macro.tcl -log "build/asic_macro/macros/${m}/innovus.log" > "build/asic_macro/macros/${m}_pnr_stdout.log" 2>&1 || {
        echo "INNOVUS FAILED for $m"
        exit 1
    }
done
ls -lh build/asic_macro/macros/*/*.lef
