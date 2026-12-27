#!/usr/bin/env python3
"""
Parse build/viterbi_top.vcd (from xsim RTL_seq_v12) and build/sim_v12/xsim_v12.log
to generate crisp waveform and transcript figures in Specification/Figures/.
"""
import re
import os
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import matplotlib.patches as patches

VCD_PATH = "/home/phong/VLSI/build/viterbi_top.vcd"
LOG_PATH = "/home/phong/VLSI/build/sim_v12/xsim_v12.log"
OUT_DIR  = "/home/phong/VLSI/Specification/Figures"

TARGET_SIGNALS = {
    "clk": ("tb_viterbi_top.clk", 1),
    "rstn": ("tb_viterbi_top.rstn", 1),
    "viterbi_enable": ("tb_viterbi_top.viterbi_enable", 1),
    "input_data": ("tb_viterbi_top.input_data", 16),
    "state": ("tb_viterbi_top.dut.u_fsm_ctrl.state", 3),
    "sub_state": ("tb_viterbi_top.dut.u_fsm_ctrl.sub_state", 2),
    "trace_ptr": ("tb_viterbi_top.dut.u_fsm_ctrl.trace_ptr", 3),
    "output_data": ("tb_viterbi_top.output_data", 8),
    "output_done": ("tb_viterbi_top.output_done", 1),
}

FSM_NAMES = {
    0: "IDLE", 1: "LOAD", 2: "WRITE", 3: "F_BEST",
    4: "B_STATE", 5: "TB", 6: "OUT"
}


def parse_vcd(path, wanted):
    scope = []
    id_to_name = {}
    name_to_id = {}
    wanted_full = {v[0]: k for k, v in wanted.items()}
    events = {k: [] for k in wanted}
    cur_t = 0
    in_defs = True
    with open(path, "r") as f:
        for line in f:
            line = line.strip()
            if not line:
                continue
            if in_defs:
                if line.startswith("$scope"):
                    parts = line.split()
                    if len(parts) >= 3:
                        scope.append(parts[2])
                elif line.startswith("$upscope"):
                    if scope:
                        scope.pop()
                elif line.startswith("$var"):
                    parts = line.split()
                    # $var wire 1 ! clk $end
                    if len(parts) >= 5:
                        sym_id = parts[3]
                        sig_name = parts[4].split("[")[0]
                        full = ".".join(scope + [sig_name])
                        if full in wanted_full:
                            k = wanted_full[full]
                            name_to_id[k] = sym_id
                            id_to_name.setdefault(sym_id, []).append(k)
                elif line.startswith("$enddefinitions"):
                    in_defs = False
            else:
                if line.startswith("#"):
                    cur_t = int(line[1:])
                elif line[0] in "01xXzZ":
                    val = line[0]
                    sym_id = line[1:]
                    if sym_id in id_to_name:
                        v_int = 1 if val == "1" else 0
                        for k in id_to_name[sym_id]:
                            events[k].append((cur_t, v_int))
                elif line[0] in "bB":
                    parts = line[1:].split()
                    if len(parts) == 2:
                        bstr, sym_id = parts
                        if sym_id in id_to_name:
                            try:
                                v_int = int(bstr, 2)
                            except ValueError:
                                v_int = -1
                            for k in id_to_name[sym_id]:
                                events[k].append((cur_t, v_int))
    return events


def sample_at_window(events, t0, t1):
    res = {}
    for k, evs in events.items():
        val = 0
        out = []
        for t, v in evs:
            if t <= t0:
                val = v
            elif t <= t1:
                if not out:
                    out.append((t0, val))
                out.append((t, v))
                val = v
            else:
                break
        if not out:
            out.append((t0, val))
        out.append((t1, val))
        res[k] = out
    return res


def draw_waveform(events, t0, t1, title, filename, markers=None, show_sub=True):
    # Timescale in VCD is 1ps; 1 clock period = 5000 ps = 5 ns
    win = sample_at_window(events, t0, t1)
    rows = [
        ("clk", "bit", None),
        ("rstn", "bit", None),
        ("viterbi_enable", "bit", None),
        ("input_data", "hex4", None),
        ("state", "fsm", None),
    ]
    if show_sub:
        rows.append(("sub_state", "dec", None))
    rows.extend([
        ("trace_ptr", "dec", None),
        ("output_data", "hex2", None),
        ("output_done", "bit", None),
    ])

    fig, ax = plt.subplots(figsize=(12, 4.8), dpi=220)
    fig.patch.set_facecolor("#11161D")
    ax.set_facecolor("#11161D")

    n = len(rows)
    for idx, (sig, kind, _) in enumerate(rows):
        y_base = (n - 1 - idx) * 1.2
        evs = win[sig]
        ax.text(t0 - (t1 - t0) * 0.015, y_base + 0.4, sig,
                color="#D0D7DE", fontsize=9, fontweight="bold",
                ha="right", va="center", family="monospace")
        if kind == "bit":
            xs, ys = [], []
            for j in range(len(evs) - 1):
                t_a, v_a = evs[j]
                t_b, _ = evs[j + 1]
                xs.extend([t_a, t_b])
                ys.extend([y_base + v_a * 0.75, y_base + v_a * 0.75])
            color = "#3FB950" if sig in ("output_done", "rstn") else ("#58A6FF" if sig != "clk" else "#79C0FF")
            ax.plot(xs, ys, color=color, linewidth=1.1)
        else:
            for j in range(len(evs) - 1):
                t_a, v_a = evs[j]
                t_b, _ = evs[j + 1]
                if t_b <= t_a:
                    continue
                rect_col = "#1F6FEB" if sig == "state" else "#2EA043" if sig == "output_data" else "#30363D"
                edge_col = "#58A6FF" if sig == "state" else "#3FB950" if sig == "output_data" else "#8B949E"
                ax.add_patch(patches.Rectangle((t_a, y_base + 0.08), t_b - t_a, 0.68,
                                               facecolor=rect_col, edgecolor=edge_col, linewidth=0.8, alpha=0.45))
                if (t_b - t_a) > (t1 - t0) * 0.028:
                    if kind == "hex4":
                        txt = f"0x{v_a:04X}"
                    elif kind == "hex2":
                        txt = f"0x{v_a:02X}"
                    elif kind == "fsm":
                        txt = FSM_NAMES.get(v_a, str(v_a))
                    else:
                        txt = str(v_a)
                    ax.text((t_a + t_b) / 2, y_base + 0.42, txt, color="#F0F6FC",
                            fontsize=7.5, ha="center", va="center", family="monospace")

    if markers:
        for mt, mlbl, mcol in markers:
            ax.axvline(mt, color=mcol, linestyle="--", linewidth=1.1, alpha=0.9)
            ax.text(mt, n * 1.2 + 0.05, mlbl, color=mcol, fontsize=8, fontweight="bold",
                    ha="center", va="bottom", family="monospace")

    ax.set_xlim(t0, t1)
    ax.set_ylim(-0.3, n * 1.2 + 0.45)
    xticks = [t0 + k * (t1 - t0) / 8 for k in range(9)]
    ax.set_xticks(xticks)
    ax.set_xticklabels([f"{t/1000:.0f} ns" for t in xticks], color="#8B949E", fontsize=8)
    ax.set_yticks([])
    for spine in ("top", "right", "left"):
        ax.spines[spine].set_visible(False)
    ax.spines["bottom"].set_color("#30363D")
    ax.set_title(title, color="#F0F6FC", fontsize=11, fontweight="bold", pad=16)
    plt.tight_layout()
    plt.savefig(os.path.join(OUT_DIR, filename), dpi=220, facecolor=fig.get_facecolor())
    plt.close(fig)


def render_transcript():
    with open(LOG_PATH, "r") as f:
        lines = [ln.rstrip("\n") for ln in f]
    # Keep summary lines around run -all
    sel = [ln for ln in lines if any(k in ln for k in (
        "xsim {", "Time resolution", "run -all", "Exhaustive progress", "PASS:", "$finish", "run: Time"
    ))]
    text = "\n".join(sel[:22])
    fig, ax = plt.subplots(figsize=(10.5, 4.0), dpi=220)
    fig.patch.set_facecolor("#0D1117")
    ax.set_facecolor("#0D1117")
    ax.axis("off")
    ax.text(0.02, 0.94, "Vivado Simulator (xsim v2023.2) — RTL_seq_v12 Regression Transcript",
            color="#58A6FF", fontsize=11, fontweight="bold", va="top", family="monospace",
            transform=ax.transAxes)
    ax.text(0.02, 0.82, text, color="#3FB950", fontsize=9.2, va="top", family="monospace",
            transform=ax.transAxes)
    plt.tight_layout()
    plt.savefig(os.path.join(OUT_DIR, "sim_v12_transcript.png"), dpi=220, facecolor=fig.get_facecolor())
    plt.close(fig)


if __name__ == "__main__":
    evs = parse_vcd(VCD_PATH, TARGET_SIGNALS)
    # Find first enable=1 rising edge for 16'hE17E
    en_evs = [(t, v) for t, v in evs["viterbi_enable"] if v == 1]
    t_accept = None
    for t, _ in en_evs:
        # find first output_done == 1 after t
        dones = [td for td, vd in evs["output_done"] if vd == 1 and td > t]
        if dones:
            t_accept = t
            t_done = dones[0]
            break
    # Align t_accept to nearest rising clock edge
    clk_rises = [tc for tc, vc in evs["clk"] if vc == 1]
    e0 = min((c for c in clk_rises if c >= t_accept), default=t_accept)
    e78 = e0 + 78 * 5000
    draw_waveform(
        evs, max(0, e0 - 15000), e78 + 20000,
        "xsim Waveform — Full Transaction 16'hE17E -> 8'hB2 (RTL_seq_v12, Latency = 78 cycles = 390 ns)",
        "sim_v12_full_transaction.png",
        markers=[(e0, "Edge 0 (Accept)", "#FFA657"), (e78, "Edge 78 (Done, 0xB2)", "#3FB950")],
        show_sub=True,
    )

    # Find first rstn=0 abort after rstn goes 1 initially (> 50ns)
    rst_falls = [tr for tr, vr in evs["rstn"] if vr == 0 and tr > 50000]
    if rst_falls:
        tr0 = rst_falls[0]
        draw_waveform(
            evs, max(0, tr0 - 40000), tr0 + 80000,
            "xsim Waveform — Asynchronous Reset Abort & Busy Ignore (RTL_seq_v12)",
            "sim_v12_corner_cases.png",
            markers=[(tr0, "Async rstn=0", "#F85149")],
            show_sub=False,
        )
    render_transcript()
    print("Generated 3 simulation figures in Specification/Figures/.")
