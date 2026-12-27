#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/../.."
mkdir -p build/asic_macro_v3/macros

for m in ctrl_unit dp_unit mem_tb_unit; do
    echo "=== SYN_V3 $m ==="
    genus -batch -execute "set MOD_NAME $m" -files scripts/asic_macro/syn_macro_v3.tcl -log "build/asic_macro_v3/macros/${m}/genus.log" > "build/asic_macro_v3/macros/${m}_syn_stdout.log" 2>&1
    echo "=== PNR_V3 $m ==="
    innovus -no_gui -execute "set MOD_NAME $m" -files scripts/asic_macro/pnr_macro_v3.tcl -log "build/asic_macro_v3/macros/${m}/innovus.log" > "build/asic_macro_v3/macros/${m}_pnr_stdout.log" 2>&1
done
grep -E 'MACRO |SIZE ' build/asic_macro_v3/macros/*/*.lef
