#!/usr/bin/env python3
"""Render actual Cadence IMC code coverage summary for RTL_seq_v12."""
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

OUT = "/home/phong/VLSI/Specification/Figures/sim_v12_coverage.png"

TEXT = """Cadence Xcelium 24.09 + IMC 23.09 — RTL_seq_v12 Code Coverage Summary
Testbench: tb_viterbi_seq_v12 (66,092 transactions: 65,536 exhaustive + directed + 34 async resets)
------------------------------------------------------------------------------------------------
Instance            Block Coverage       FSM Coverage         Toggle Coverage
------------------------------------------------------------------------------------------------
viterbi_top         n/a (structural)     n/a                  100.00% (55/55)
|-- u_fsm_ctrl       95.83% (23/24)*     100.00% (15/15)      100.00% (72/72)
|-- u_bmu            90.91% (10/11)*     n/a                  100.00% (13/13)
|-- u_acs            90.00% (18/20)*     n/a                   97.47% (77/79)
|-- u_tbd           100.00% (9/9)        n/a                   88.89% (16/18)
|-- u_traceback     n/a (structural)     n/a                  100.00% (47/47)
|   |-- u_pmu        90.00% (9/10)*      n/a                  100.00% (38/38)
|   |-- u_tbu       100.00% (7/7)        n/a                  100.00% (48/48)
------------------------------------------------------------------------------------------------
* Unhit blocks: unreachable defensive default/else branches under normal FSM schedule
  (e.g., FSM default state, implicit latch-free else when en=0/commit_pm=1 at sub_state=3)."""

fig, ax = plt.subplots(figsize=(10.5, 4.2), dpi=220)
fig.patch.set_facecolor("#0D1117")
ax.set_facecolor("#0D1117")
ax.axis("off")
ax.text(0.02, 0.94, TEXT, color="#E6EDF3", fontsize=9.2, va="top", family="monospace",
        transform=ax.transAxes)
plt.tight_layout()
plt.savefig(OUT, dpi=220, facecolor=fig.get_facecolor())
plt.close(fig)
print("Saved", OUT)
