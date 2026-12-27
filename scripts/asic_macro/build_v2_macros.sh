#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/../.."
mkdir -p build/asic_macro_v2/macros

for m in bmu pmu tb_unit ctrl_unit acs_unit; do
    echo "=== SYN_V2 $m ==="
    genus -batch -execute "set MOD_NAME $m" -files scripts/asic_macro/syn_macro_v2.tcl -log "build/asic_macro_v2/macros/${m}/genus.log" > "build/asic_macro_v2/macros/${m}_syn_stdout.log" 2>&1
    echo "=== PNR_V2 $m ==="
    innovus -no_gui -execute "set MOD_NAME $m" -files scripts/asic_macro/pnr_macro_v2.tcl -log "build/asic_macro_v2/macros/${m}/innovus.log" > "build/asic_macro_v2/macros/${m}_pnr_stdout.log" 2>&1
done
grep -E 'MACRO |SIZE ' build/asic_macro_v2/macros/*/*.lef
