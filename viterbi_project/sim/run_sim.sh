#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p build
mapfile -t sources < RTL/files.f
for top in tb_viterbi_units tb_viterbi_top; do
    iverilog -g2005 -Wall -I Testbench -s "$top" -o "build/$top.vvp" "${sources[@]}" "Testbench/$top.v" 2>&1 | tee "build/$top.compile.log"
    args=()
    if [[ "$top" == tb_viterbi_top ]]; then args=("$@"); fi
    vvp "build/$top.vvp" "${args[@]}" 2>&1 | tee "build/$top.sim.log"
    if grep -q 'FAIL:' "build/$top.sim.log" || ! grep -q "PASS: $top" "build/$top.sim.log"; then exit 1; fi
done
