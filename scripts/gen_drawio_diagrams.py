#!/usr/bin/env python3
"""
Generate 15 clean, non-overlapping .drawio diagrams for Viterbi Decoder (RTL_seq_v12).
Rules enforced:
- Ample spacing between blocks (>= 70-100px) so orthogonal wires never cross blocks.
- No long text labels placed directly on top of edges; use dedicated clean label boxes
  or short labels with white padding on dedicated straight segments.
- Exact LEF dimensions used for ch5_floorplan_v12.drawio.
"""
import os
import xml.etree.ElementTree as ET

OUT_DIR = "/home/phong/VLSI/Specification/Figures/drawio"
os.makedirs(OUT_DIR, exist_ok=True)


class DrawioDiagram:
    def __init__(self, width=1160, height=700):
        self.width = width
        self.height = height
        self.next_id = 2
        self.cells = []

    def _id(self):
        i = self.next_id
        self.next_id += 1
        return str(i)

    def box(self, x, y, w, h, label, fill="#DAE8FC", stroke="#6C8EBF",
            font_size=11, bold=True, rounded=1, align="center", dashed=0,
            font_color="#1A1A1A", stroke_width=1.5, vertical_align="middle"):
        cid = self._id()
        b = "1" if bold else "0"
        style = (
            f"rounded={rounded};whiteSpace=wrap;html=1;fillColor={fill};"
            f"strokeColor={stroke};strokeWidth={stroke_width};"
            f"fontSize={font_size};fontStyle={b};fontColor={font_color};"
            f"align={align};verticalAlign={vertical_align};dashed={dashed};"
            f"fontFamily=Helvetica;"
        )
        self.cells.append({
            "id": cid, "value": label, "style": style,
            "vertex": "1", "parent": "1",
            "x": x, "y": y, "w": w, "h": h
        })
        return cid

    def circle(self, x, y, d, label, fill="#FFF2CC", stroke="#D6B656",
               font_size=11, bold=True, stroke_width=1.8):
        cid = self._id()
        b = "1" if bold else "0"
        style = (
            f"ellipse;whiteSpace=wrap;html=1;aspect=fixed;fillColor={fill};"
            f"strokeColor={stroke};strokeWidth={stroke_width};"
            f"fontSize={font_size};fontStyle={b};fontFamily=Helvetica;"
        )
        self.cells.append({
            "id": cid, "value": label, "style": style,
            "vertex": "1", "parent": "1",
            "x": x, "y": y, "w": d, "h": d
        })
        return cid

    def text(self, x, y, w, h, label, font_size=11, bold=False,
             align="center", color="#222222", bg="none"):
        cid = self._id()
        b = "1" if bold else "0"
        style = (
            f"text;html=1;strokeColor=none;fillColor={bg};align={align};"
            f"verticalAlign=middle;whiteSpace=wrap;rounded=0;"
            f"fontSize={font_size};fontStyle={b};fontColor={color};fontFamily=Helvetica;"
        )
        self.cells.append({
            "id": cid, "value": label, "style": style,
            "vertex": "1", "parent": "1",
            "x": x, "y": y, "w": w, "h": h
        })
        return cid

    def arrow(self, src=None, dst=None, label="", points=None,
              stroke="#2C3E50", width=1.6, dashed=0, font_size=10,
              entry_x=None, entry_y=None, exit_x=None, exit_y=None,
              end_arrow="block", start_arrow="none", ortho=True):
        cid = self._id()
        edge_style = "edgeStyle=orthogonalEdgeStyle;" if ortho else ""
        style = (
            f"{edge_style}rounded=1;orthogonalLoop=1;jettySize=auto;html=1;"
            f"strokeColor={stroke};strokeWidth={width};dashed={dashed};"
            f"endArrow={end_arrow};endFill=1;startArrow={start_arrow};startFill=1;"
            f"fontSize={font_size};fontFamily=Helvetica;labelBackgroundColor=#FFFFFF;"
            f"labelBorderColor=none;"
        )
        if exit_x is not None:
            style += f"exitX={exit_x};exitY={exit_y};exitDx=0;exitDy=0;"
        if entry_x is not None:
            style += f"entryX={entry_x};entryY={entry_y};entryDx=0;entryDy=0;"
        self.cells.append({
            "id": cid, "value": label, "style": style,
            "edge": "1", "parent": "1",
            "source": src, "target": dst,
            "points": points or []
        })
        return cid

    def save(self, filename):
        mxfile = ET.Element("mxfile", host="app.diagrams.net", version="24.7.17")
        diagram = ET.SubElement(mxfile, "diagram", id="diag1", name="Page-1")
        model = ET.SubElement(
            diagram, "mxGraphModel",
            dx="1200", dy="800", grid="1", gridSize="10",
            guides="1", tooltips="1", connect="1", arrows="1",
            fold="1", page="1", pageScale="1",
            pageWidth=str(self.width), pageHeight=str(self.height),
            math="0", shadow="0"
        )
        root = ET.SubElement(model, "root")
        ET.SubElement(root, "mxCell", id="0")
        ET.SubElement(root, "mxCell", id="1", parent="0")
        for c in self.cells:
            attrs = {"id": c["id"], "value": c["value"], "style": c["style"], "parent": c["parent"]}
            if "vertex" in c:
                attrs["vertex"] = "1"
                cell = ET.SubElement(root, "mxCell", **attrs)
                ET.SubElement(cell, "mxGeometry", x=str(c["x"]), y=str(c["y"]),
                              width=str(c["w"]), height=str(c["h"]), **{"as": "geometry"})
            else:
                attrs["edge"] = "1"
                if c.get("source"):
                    attrs["source"] = c["source"]
                if c.get("target"):
                    attrs["target"] = c["target"]
                cell = ET.SubElement(root, "mxCell", **attrs)
                geom = ET.SubElement(cell, "mxGeometry", relative="1", **{"as": "geometry"})
                if not c.get("source") and c.get("points"):
                    p0 = c["points"][0]
                    ET.SubElement(geom, "mxPoint", x=str(p0[0]), y=str(p0[1]), **{"as": "sourcePoint"})
                    p1 = c["points"][-1]
                    ET.SubElement(geom, "mxPoint", x=str(p1[0]), y=str(p1[1]), **{"as": "targetPoint"})
                    mid = c["points"][1:-1]
                else:
                    mid = c.get("points", [])
                if mid:
                    arr = ET.SubElement(geom, "Array", **{"as": "points"})
                    for px, py in mid:
                        ET.SubElement(arr, "mxPoint", x=str(px), y=str(py))
        path = os.path.join(OUT_DIR, filename)
        tree = ET.ElementTree(mxfile)
        ET.indent(tree, space="  ")
        tree.write(path, encoding="utf-8", xml_declaration=True)
        return path


# 1. 01_flow.drawio
def gen_01_flow():
    d = DrawioDiagram(1180, 350)
    d.box(15, 15, 1150, 320, "", fill="#FAFAFA", stroke="#CCCCCC", rounded=1, dashed=1)
    d.text(30, 22, 650, 24, "<b>Viterbi Decoding Flow (RTL_seq_v12 — Latency = 78 cycles, II = 79 cycles)</b>", font_size=13, align="left")

    b_idle = d.box(35, 110, 125, 72, "<b>IDLE</b><br>Latch input_data[15:0]<br>PM = (0,31,31,31)", fill="#E1D5E7", stroke="#9673A6", font_size=10)
    d.box(205, 62, 420, 185, "", fill="#EBF5FB", stroke="#2E86C1", rounded=1, dashed=1)
    d.text(215, 68, 400, 22, "<b>Forward Processing (8 symbols × 4 sub_states × 2 cycles = 64 cyc)</b>", font_size=10, color="#1B4F72")
    b_load = d.box(225, 110, 150, 72, "<b>LOAD_HD (bmu_en)</b><br>Compute h_a[1:0] for<br>(symbol, sub_state)", fill="#DAE8FC", stroke="#6C8EBF", font_size=10)
    b_write = d.box(445, 110, 160, 72, "<b>WRITE_PATH (pmu_en)</b><br>1-ACS Folded + In-place<br>PM &amp; Shift PMU[sub_state]", fill="#DAE8FC", stroke="#6C8EBF", font_size=10)

    b_fbest = d.box(670, 110, 125, 72, "<b>FIND_BEST</b><br>Scan pm0..pm3<br>(4 cycles)", fill="#FFF2CC", stroke="#D6B656", font_size=10)
    b_bstate = d.box(835, 110, 125, 72, "<b>BEST_STATE</b><br>Load best_state<br>into TBU (1 cyc)", fill="#FFF2CC", stroke="#D6B656", font_size=10)
    b_tb = d.box(1000, 110, 145, 72, "<b>TRACEBACK</b><br>8 steps (ptr 7→0)<br>Shift decoded_word", fill="#D5E8D4", stroke="#82B366", font_size=10)
    b_out = d.box(1000, 240, 145, 68, "<b>OUTPUT</b><br>output_data[7:0]<br>output_done=1 (1 cyc)", fill="#F8CECC", stroke="#B85450", font_size=10)

    d.arrow(b_idle, b_load, exit_x=1, exit_y=0.5, entry_x=0, entry_y=0.5)
    d.text(155, 122, 55, 22, "en=1", font_size=9, bg="#FAFAFA")
    d.arrow(b_load, b_write, exit_x=1, exit_y=0.5, entry_x=0, entry_y=0.5)
    d.text(380, 122, 60, 22, "1 cyc", font_size=9, bg="#EBF5FB")
    d.arrow(b_write, b_load, points=[(525, 215), (300, 215)], exit_x=0.5, exit_y=1, entry_x=0.5, entry_y=1)
    d.text(320, 218, 190, 20, "loop sub_state 0..3, sym 0..7", font_size=9, bg="#EBF5FB")
    d.arrow(b_write, b_fbest, exit_x=1, exit_y=0.5, entry_x=0, entry_y=0.5)
    d.text(608, 122, 62, 22, "sym7,s3", font_size=9, bg="#FAFAFA")
    d.arrow(b_fbest, b_bstate, exit_x=1, exit_y=0.5, entry_x=0, entry_y=0.5)
    d.text(795, 122, 42, 22, "4 cyc", font_size=9, bg="#FAFAFA")
    d.arrow(b_bstate, b_tb, exit_x=1, exit_y=0.5, entry_x=0, entry_y=0.5)
    d.text(960, 122, 42, 22, "1 cyc", font_size=9, bg="#FAFAFA")
    d.arrow(b_tb, b_out, exit_x=0.5, exit_y=1, entry_x=0.5, entry_y=0)
    d.text(1078, 198, 70, 22, "ptr=0 (8c)", font_size=9, bg="#FAFAFA")
    d.arrow(b_out, b_idle, points=[(1000, 274), (97, 274)], exit_x=0, exit_y=0.5, entry_x=0.5, entry_y=1)
    d.text(430, 278, 220, 20, "Back to IDLE (next word at Cycle 79, II=79)", font_size=10, bg="#FAFAFA")
    d.save("01_flow.drawio")


# 2. 04_survivor_traceback.drawio
def gen_04_survivor_traceback():
    d = DrawioDiagram(1020, 410)
    d.box(20, 20, 460, 370, "", fill="#F8F9F9", stroke="#85929E", dashed=1)
    d.text(35, 28, 430, 24, "<b>1. Forward ACS: Survivor Decision Generation</b>", font_size=12, align="left")
    a = d.box(40, 80, 125, 52, "Candidate A<br>PM_A + h_a", fill="#DAE8FC", stroke="#6C8EBF")
    b = d.box(40, 175, 125, 52, "Candidate B<br>PM_B + h_b", fill="#DAE8FC", stroke="#6C8EBF")
    cmp_b = d.box(215, 110, 115, 85, "Comparator<br>eff_a &gt; eff_b ?", fill="#FFF2CC", stroke="#D6B656")
    dec = d.box(370, 80, 90, 52, "d_out (1b)<br>0: A, 1: B", fill="#D5E8D4", stroke="#82B366")
    wpm = d.box(370, 175, 90, 52, "win_pm<br>[4:0]", fill="#D5E8D4", stroke="#82B366")
    d.text(40, 260, 420, 105,
           "• <b>d_out</b> chỉ cho biết nhánh tiền nhiệm nào thắng (A=0 hay B=1).<br>"
           "• <b>d_out</b> KHÔNG phải là decoded bit!<br>"
           "• Lưu vào PMU (4 thanh ghi P0..P3 × 8-bit) theo chiều dịch phải:<br>"
           "  <code>Pj &lt;= {d_in, Pj[7:1]}</code> → bit[7] mới nhất, bit[0] cũ nhất.",
           font_size=10.5, align="left")
    d.arrow(a, cmp_b, exit_x=1, exit_y=0.5, entry_x=0, entry_y=0.3)
    d.arrow(b, cmp_b, exit_x=1, exit_y=0.5, entry_x=0, entry_y=0.7)
    d.arrow(cmp_b, dec, exit_x=1, exit_y=0.3, entry_x=0, entry_y=0.5)
    d.arrow(cmp_b, wpm, exit_x=1, exit_y=0.7, entry_x=0, entry_y=0.5)

    d.box(510, 20, 490, 370, "", fill="#F8F9F9", stroke="#85929E", dashed=1)
    d.text(525, 28, 460, 24, "<b>2. Backward Traceback: Decoded Bit Reconstruction</b>", font_size=12, align="left")
    pmu_b = d.box(530, 80, 155, 95, "<b>PMU (P0..P3)</b><br>8-bit × 4 regs<br>Read P[tb_reg][trace_ptr]", fill="#DAE8FC", stroke="#6C8EBF", font_size=10)
    tbu_b = d.box(780, 80, 185, 95, "<b>TBU (tb_reg[1:0])</b><br>Init: best_state<br>Next: {tb_reg[0], survivor_bit}", fill="#D5E8D4", stroke="#82B366", font_size=10)
    out_b = d.box(755, 215, 225, 65, "<b>decoded_word[7:0]</b><br><code>{tb_reg[1], decoded_word[7:1]}</code><br>(trace_ptr: 7 → 0)", fill="#F8CECC", stroke="#B85450", font_size=10)
    d.text(530, 295, 455, 80,
           "• Lấy <b>decoded bit = tb_reg[1]</b> TRƯỚC khi cập nhật tb_reg.<br>"
           "• Vì encoder next_state = {u_k, m1}, MSB của state hiện tại chính là u_k.<br>"
           "• Đọc từ trace_ptr=7 về 0, dịch phải để bit đầu tiên vào output_data[7].",
           font_size=10.5, align="left")
    d.arrow(pmu_b, tbu_b, exit_x=1, exit_y=0.5, entry_x=0, entry_y=0.5)
    d.text(685, 102, 95, 22, "survivor_bit", font_size=9.5, bg="#F8F9F9")
    d.arrow(tbu_b, out_b, exit_x=0.5, exit_y=1, entry_x=0.5, entry_y=0)
    d.text(875, 182, 65, 22, "tb_reg[1]", font_size=9.5, bg="#F8F9F9")
    d.save("04_survivor_traceback.drawio")


# 3. 05_top.drawio — Sạch hoàn toàn, đường dây tách làn
def gen_05_top():
    d = DrawioDiagram(1140, 560)
    d.box(165, 25, 795, 515, "", fill="#F9FBFD", stroke="#2C3E50", stroke_width=2)
    d.text(440, 32, 460, 22, "<b>viterbi_top (5 Hard Macros — RTL_seq_v12)</b>", font_size=13, align="right")

    p_clk = d.box(15, 95, 115, 32, "clk (1b)", fill="#E8DAEF", stroke="#8E44AD")
    p_rst = d.box(15, 140, 115, 32, "rstn (1b)", fill="#E8DAEF", stroke="#8E44AD")
    p_en  = d.box(15, 185, 115, 32, "viterbi_enable (1b)", fill="#E8DAEF", stroke="#8E44AD", font_size=10)
    p_in  = d.box(15, 230, 115, 34, "input_data[15:0]", fill="#E8DAEF", stroke="#8E44AD", font_size=10)

    p_out  = d.box(1000, 125, 125, 36, "output_data[7:0]", fill="#FADBD8", stroke="#C0392B", font_size=10)
    p_done = d.box(1000, 180, 125, 32, "output_done (1b)", fill="#FADBD8", stroke="#C0392B", font_size=10)

    fsm = d.box(205, 85, 180, 235,
                "<b>u_fsm_ctrl</b><br>(fsm_control)<br><br>7-State FSM<br>input_word[15:0]<br>decoded_word[7:0]<br>sub_state, trace_ptr",
                fill="#FFF2CC", stroke="#D6B656", font_size=10.5)
    bmu = d.box(485, 120, 150, 95, "<b>u_bmu</b><br>(bmu)<br>1-ref LUT &amp; HD<br>h_a[1:0]", fill="#DAE8FC", stroke="#6C8EBF", font_size=10.5)
    acs = d.box(745, 105, 170, 130, "<b>u_acs</b><br>(acs)<br>1-Butterfly Folded<br>pm0..pm3, tmp_pm<br>d_out, pm_scan[4:0]", fill="#DAE8FC", stroke="#6C8EBF", font_size=10.5)
    tbd = d.box(485, 340, 150, 100, "<b>u_tbd</b><br>(tbd)<br>Seq Min-Finder<br>best_state[1:0]", fill="#D5E8D4", stroke="#82B366", font_size=10.5)
    tb  = d.box(745, 330, 170, 120, "<b>u_traceback</b><br>(traceback)<br>u_pmu (4×8b)<br>+ u_tbu (tb_reg[1:0])", fill="#D5E8D4", stroke="#82B366", font_size=10.5)

    # External inputs
    d.arrow(p_clk, fsm, exit_x=1, exit_y=0.5, entry_x=0, entry_y=0.11)
    d.arrow(p_rst, fsm, exit_x=1, exit_y=0.5, entry_x=0, entry_y=0.30)
    d.arrow(p_en,  fsm, exit_x=1, exit_y=0.5, entry_x=0, entry_y=0.50)
    d.arrow(p_in,  fsm, exit_x=1, exit_y=0.5, entry_x=0, entry_y=0.69)

    # External outputs routed cleanly above all blocks (y=55, y=72)
    d.arrow(fsm, p_out, points=[(295, 55), (975, 55), (975, 143)], exit_x=0.5, exit_y=0, entry_x=0, entry_y=0.5)
    d.arrow(fsm, p_done, points=[(345, 72), (965, 72), (965, 196)], exit_x=0.78, exit_y=0, entry_x=0, entry_y=0.5)

    # Internal links in dedicated corridors
    d.arrow(fsm, bmu, exit_x=1, exit_y=0.35, entry_x=0, entry_y=0.5)
    d.text(392, 142, 86, 22, "symbol, bmu_en", font_size=9, bg="#F9FBFD")

    d.arrow(bmu, acs, exit_x=1, exit_y=0.5, entry_x=0, entry_y=0.5)
    d.text(650, 142, 65, 22, "h_a[1:0]", font_size=9.5, bg="#F9FBFD")

    d.arrow(fsm, acs, points=[(385, 260), (705, 260), (705, 210)], exit_x=1, exit_y=0.75, entry_x=0, entry_y=0.8, dashed=1)
    d.text(460, 264, 195, 20, "sub_state, transaction_init, pmu_en, commit_pm", font_size=9, bg="#F9FBFD")

    d.arrow(acs, tbd, points=[(790, 295), (560, 295)], exit_x=0.26, exit_y=1, entry_x=0.5, entry_y=0)
    d.text(610, 297, 85, 20, "pm_scan[4:0]", font_size=9, bg="#F9FBFD")

    d.arrow(acs, tb, exit_x=0.75, exit_y=1, entry_x=0.75, entry_y=0)
    d.text(875, 275, 65, 20, "d_out (1b)", font_size=9, bg="#F9FBFD")

    d.arrow(tbd, tb, exit_x=1, exit_y=0.5, entry_x=0, entry_y=0.5)
    d.text(642, 365, 95, 22, "best_state[1:0]", font_size=9, bg="#F9FBFD")

    d.arrow(fsm, tbd, points=[(330, 390), (485, 390)], exit_x=0.7, exit_y=1, entry_x=0, entry_y=0.5, dashed=1)
    d.text(335, 368, 130, 20, "tbd_init, tbd_en, sub_state", font_size=8.5, bg="#F9FBFD")

    d.arrow(tb, fsm, points=[(830, 490), (260, 490)], exit_x=0.5, exit_y=1, entry_x=0.3, entry_y=1)
    d.text(490, 494, 90, 20, "tb_reg[1:0]", font_size=9.5, bg="#F9FBFD")
    d.save("05_top.drawio")


# 4. 06_protocol.drawio
def gen_06_protocol():
    d = DrawioDiagram(1040, 440)
    d.box(20, 20, 1000, 400, "", fill="#FFFFFF", stroke="#BDC3C7", dashed=1)
    d.text(35, 28, 650, 24, "<b>Top-Level Handshake &amp; Timing Protocol (RTL_seq_v12: Latency = 78, II = 79)</b>", font_size=13, align="left")

    signals = ["clk", "rstn", "viterbi_enable", "input_data[15:0]", "FSM State", "output_data[7:0]", "output_done"]
    for idx, s in enumerate(signals):
        d.text(30, 75 + idx * 45, 135, 30, f"<b>{s}</b>", font_size=11, align="right")

    d.box(185, 65, 125, 325, "", fill="#F4F6F7", stroke="#D5D8DC", dashed=1)
    d.text(185, 395, 125, 20, "Edge 0 (Accept)", font_size=10, bold=True)
    d.box(320, 65, 285, 325, "", fill="#EBF5FB", stroke="#AED6F1", dashed=1)
    d.text(320, 395, 285, 20, "Busy: Cycles 1..77 (Forward 64 + TBD 5 + TB 8)", font_size=10, bold=True)
    d.box(615, 65, 145, 325, "", fill="#FDEDEC", stroke="#F5B7B1", dashed=1)
    d.text(615, 395, 145, 20, "Edge 78 (OUTPUT→IDLE)", font_size=10, bold=True)
    d.box(770, 65, 230, 325, "", fill="#EAFAF1", stroke="#A9DFBF", dashed=1)
    d.text(770, 395, 230, 20, "Edge 79+ (Next Accept, II=79)", font_size=10, bold=True)

    d.box(190, 78, 805, 24, "Rising-edge clock (200+ MHz, T ≤ 5.0 ns)", fill="#E8DAEF", stroke="#8E44AD", font_size=10)
    d.box(190, 123, 805, 24, "rstn = 1 (rstn = 0 bất đồng bộ lập tức hủy giao dịch, đưa FSM→IDLE, output=0)", fill="#D5F5E3", stroke="#27AE60", font_size=10)
    d.box(190, 168, 115, 24, "enable = 1", fill="#FCF3CF", stroke="#F1C40F", font_size=10)
    d.box(325, 168, 275, 24, "Ignored during Busy (no queue)", fill="#EAECEE", stroke="#ABB2B9", font_size=10)
    d.box(775, 168, 220, 24, "enable = 1 → Accept new word at Edge 79", fill="#FCF3CF", stroke="#F1C40F", font_size=10)

    d.box(190, 213, 115, 24, "Word_0 latched", fill="#D6EAF8", stroke="#2E86C1", font_size=10)
    d.box(325, 213, 275, 24, "External changes ignored (latched in input_word)", fill="#EAECEE", stroke="#ABB2B9", font_size=10)
    d.box(775, 213, 220, 24, "Word_1 latched", fill="#D6EAF8", stroke="#2E86C1", font_size=10)

    d.box(190, 258, 115, 24, "IDLE → LOAD_HD", fill="#FEF9E7", stroke="#B7950B", font_size=10)
    d.box(325, 258, 275, 24, "LOAD_HD/WRITE_PATH → FIND_BEST → BEST_STATE → TB", fill="#FEF9E7", stroke="#B7950B", font_size=9)
    d.box(620, 258, 135, 24, "OUTPUT → IDLE", fill="#FADBD8", stroke="#C0392B", font_size=10)
    d.box(775, 258, 220, 24, "IDLE → LOAD_HD (Next word)", fill="#FEF9E7", stroke="#B7950B", font_size=10)

    d.box(190, 303, 410, 24, "Previous output_data held", fill="#EAECEE", stroke="#ABB2B9", font_size=10)
    d.box(620, 303, 375, 24, "Valid Decoded_0 (held until next word OUTPUT)", fill="#D5F5E3", stroke="#27AE60", font_size=10)

    d.box(190, 348, 410, 24, "0", fill="#EAECEE", stroke="#ABB2B9", font_size=10)
    d.box(620, 348, 135, 24, "1 (1-cycle pulse)", fill="#F5B7B1", stroke="#C0392B", font_size=10)
    d.box(775, 348, 220, 24, "0 (cleared at Edge 79)", fill="#EAECEE", stroke="#ABB2B9", font_size=10)
    d.save("06_protocol.drawio")


# 5. ch2_01_partition.drawio
def gen_ch2_01_partition():
    d = DrawioDiagram(1040, 460)
    d.box(20, 20, 1000, 165, "", fill="#FEF9E7", stroke="#D6B656", dashed=1)
    d.text(35, 26, 300, 22, "<b>Control Path (u_fsm_ctrl)</b>", font_size=12, align="left")
    c1 = d.box(45, 62, 190, 95, "<b>7-State FSM</b><br>IDLE, LOAD_HD, WRITE_PATH<br>FIND_BEST, BEST_STATE<br>TRACEBACK, OUTPUT", fill="#FFF2CC", stroke="#D6B656", font_size=10)
    c2 = d.box(275, 62, 200, 95, "<b>Counters &amp; Enables</b><br>sub_state[1:0] (0..3)<br>trace_ptr[2:0] (0..7 / 7..0)<br>bmu_en, pmu_en, commit_pm...", fill="#FFF2CC", stroke="#D6B656", font_size=10)
    c3 = d.box(515, 62, 215, 95, "<b>Input Shift Register</b><br>input_word[15:0]<br>symbol = input_word[15:14]<br>shift left 2b per symbol", fill="#FFF2CC", stroke="#D6B656", font_size=10)
    c4 = d.box(770, 62, 220, 95, "<b>Output Assembly</b><br>decoded_word[7:0]<br>output_data[7:0], output_done", fill="#F8CECC", stroke="#B85450", font_size=10)

    d.box(20, 240, 1000, 195, "", fill="#EBF5FB", stroke="#2E86C1", dashed=1)
    d.text(35, 246, 400, 22, "<b>Datapath (4 Hard Macros: u_bmu, u_acs, u_tbd, u_traceback)</b>", font_size=12, align="left")
    dp1 = d.box(45, 290, 180, 105, "<b>u_bmu</b><br>1-ref LUT (0→2→1→3)<br>h_a[1:0] (reg)", fill="#DAE8FC", stroke="#6C8EBF", font_size=10.5)
    dp2 = d.box(285, 290, 215, 105, "<b>u_acs</b><br>1-Butterfly Folded<br>h_b = 2 - h_a<br>pm0..pm3 + tmp_pm (5b)<br>d_out (1b), pm_scan[4:0]", fill="#DAE8FC", stroke="#6C8EBF", font_size=10)
    dp3 = d.box(565, 290, 175, 105, "<b>u_tbd</b><br>Sequential Min-Finder<br>best_pm[4:0]<br>best_state[1:0]", fill="#D5E8D4", stroke="#82B366", font_size=10.5)
    dp4 = d.box(800, 290, 195, 105, "<b>u_traceback</b><br>u_pmu (4×8b shift regs)<br>+ u_tbu (tb_reg[1:0])", fill="#D5E8D4", stroke="#82B366", font_size=10.5)

    # Control -> Datapath in dedicated horizontal band y=200..225
    d.arrow(c3, dp1, points=[(622, 200), (135, 200)], exit_x=0.5, exit_y=1, entry_x=0.5, entry_y=0)
    d.text(145, 182, 85, 18, "symbol[1:0]", font_size=9.5, bg="#FFFFFF")

    d.arrow(c2, dp2, points=[(375, 222), (392, 222)], exit_x=0.5, exit_y=1, entry_x=0.5, entry_y=0, dashed=1)
    d.text(395, 208, 175, 18, "sub_state, pmu_en, commit_pm", font_size=9, bg="#FFFFFF")

    d.arrow(dp1, dp2, exit_x=1, exit_y=0.5, entry_x=0, entry_y=0.5)
    d.text(227, 318, 56, 20, "h_a[1:0]", font_size=9, bg="#EBF5FB")

    d.arrow(dp2, dp3, exit_x=1, exit_y=0.5, entry_x=0, entry_y=0.5)
    d.text(500, 318, 65, 20, "pm_scan", font_size=9, bg="#EBF5FB")

    d.arrow(dp2, dp4, points=[(450, 415), (860, 415)], exit_x=0.75, exit_y=1, entry_x=0.3, entry_y=1)
    d.text(620, 416, 75, 18, "d_out (1b)", font_size=9, bg="#EBF5FB")

    d.arrow(dp3, dp4, exit_x=1, exit_y=0.5, entry_x=0, entry_y=0.5)
    d.text(740, 318, 60, 20, "best_st", font_size=9, bg="#EBF5FB")

    d.arrow(dp4, c4, exit_x=0.5, exit_y=0, entry_x=0.5, entry_y=1)
    d.text(902, 205, 75, 20, "tb_reg[1:0]", font_size=9.5, bg="#FFFFFF")
    d.save("ch2_01_partition.drawio")


# 6. ch2_02_detail.drawio — Clean 3-corridor layout, zero overlapping text
def gen_ch2_02_detail():
    d = DrawioDiagram(1180, 620)
    d.box(160, 25, 860, 565, "", fill="#FAFAFA", stroke="#2C3E50", stroke_width=2)
    d.text(500, 30, 480, 22, "<b>Detailed Interconnect of viterbi_top (RTL_seq_v12)</b>", font_size=13, align="right")

    p_clk = d.box(15, 105, 115, 30, "clk", fill="#E8DAEF", stroke="#8E44AD")
    p_rst = d.box(15, 150, 115, 30, "rstn", fill="#E8DAEF", stroke="#8E44AD")
    p_en  = d.box(15, 195, 115, 30, "viterbi_enable", fill="#E8DAEF", stroke="#8E44AD", font_size=10)
    p_in  = d.box(15, 240, 115, 30, "input_data[15:0]", fill="#E8DAEF", stroke="#8E44AD", font_size=10)

    p_out  = d.box(1050, 110, 115, 32, "output_data[7:0]", fill="#FADBD8", stroke="#C0392B", font_size=10)
    p_done = d.box(1050, 160, 115, 30, "output_done", fill="#FADBD8", stroke="#C0392B", font_size=10)

    fsm = d.box(190, 95, 195, 415,
                "<b>u_fsm_ctrl (fsm_control)</b><br><br>"
                "Inputs: clk, rstn,<br>viterbi_enable, input_data[15:0],<br>tb_reg[1:0]<br><br>"
                "Outputs:<br>transaction_init, bmu_en,<br>pmu_en, commit_pm,<br>tbd_init, tbd_en,<br>tbu_load_state, tbu_en,<br>sub_state[1:0], symbol[1:0],<br>trace_ptr[2:0],<br>output_data[7:0], output_done",
                fill="#FFF2CC", stroke="#D6B656", font_size=10)

    bmu = d.box(495, 110, 185, 110, "<b>u_bmu (bmu)</b><br>bmu_en, in_data[1:0],<br>sub_state[1:0] → h_a[1:0]", fill="#DAE8FC", stroke="#6C8EBF", font_size=10)
    acs = d.box(795, 95, 200, 165, "<b>u_acs (acs)</b><br>transaction_init, pmu_en,<br>commit_pm, sub_state[1:0],<br>h_a[1:0]<br>→ pm_scan[4:0], d_out", fill="#DAE8FC", stroke="#6C8EBF", font_size=10)
    tbd = d.box(495, 330, 185, 115, "<b>u_tbd (tbd)</b><br>tbd_init, tbd_en,<br>sub_state[1:0], pm_in[4:0]<br>→ best_state[1:0]", fill="#D5E8D4", stroke="#82B366", font_size=10)
    tb  = d.box(795, 330, 200, 175, "<b>u_traceback (traceback)</b><br>u_pmu + u_tbu<br>pmu_en, sub_state[1:0], d_in,<br>tbu_load_state, tbu_en,<br>best_state[1:0], trace_ptr[2:0]<br>→ tb_reg[1:0]", fill="#D5E8D4", stroke="#82B366", font_size=10)

    d.arrow(p_clk, fsm, exit_x=1, exit_y=0.5, entry_x=0, entry_y=0.06)
    d.arrow(p_rst, fsm, exit_x=1, exit_y=0.5, entry_x=0, entry_y=0.17)
    d.arrow(p_en,  fsm, exit_x=1, exit_y=0.5, entry_x=0, entry_y=0.28)
    d.arrow(p_in,  fsm, exit_x=1, exit_y=0.5, entry_x=0, entry_y=0.39)

    # Top output channels above all blocks (y=52, y=70)
    d.arrow(fsm, p_out, points=[(260, 52), (1030, 52), (1030, 126)], exit_x=0.35, exit_y=0, entry_x=0, entry_y=0.5)
    d.arrow(fsm, p_done, points=[(320, 70), (1010, 70), (1010, 175)], exit_x=0.66, exit_y=0, entry_x=0, entry_y=0.5)

    # FSM -> BMU
    d.arrow(fsm, bmu, exit_x=1, exit_y=0.17, entry_x=0, entry_y=0.5)
    d.text(390, 140, 100, 22, "symbol, bmu_en", font_size=9, bg="#FAFAFA")

    # BMU -> ACS
    d.arrow(bmu, acs, exit_x=1, exit_y=0.5, entry_x=0, entry_y=0.42)
    d.text(700, 140, 75, 22, "h_a[1:0]", font_size=9.5, bg="#FAFAFA")

    # FSM -> ACS (corridor y=268)
    d.arrow(fsm, acs, points=[(385, 272), (760, 272), (760, 228)], exit_x=1, exit_y=0.43, entry_x=0, entry_y=0.81, dashed=1)
    d.text(445, 250, 260, 20, "transaction_init, pmu_en, commit_pm, sub_state", font_size=9, bg="#FAFAFA")

    # ACS -> TBD (corridor y=296)
    d.arrow(acs, tbd, points=[(840, 298), (587, 298)], exit_x=0.22, exit_y=1, entry_x=0.5, entry_y=0)
    d.text(650, 276, 95, 20, "pm_scan[4:0]", font_size=9, bg="#FAFAFA")

    # ACS -> TRACEBACK
    d.arrow(acs, tb, exit_x=0.75, exit_y=1, entry_x=0.75, entry_y=0)
    d.text(950, 285, 65, 20, "d_out (1b)", font_size=9, bg="#FAFAFA")

    # FSM -> TBD
    d.arrow(fsm, tbd, exit_x=1, exit_y=0.70, entry_x=0, entry_y=0.5, dashed=1)
    d.text(390, 362, 100, 24, "tbd_init, tbd_en", font_size=9, bg="#FAFAFA")

    # TBD -> TRACEBACK
    d.arrow(tbd, tb, exit_x=1, exit_y=0.5, entry_x=0, entry_y=0.33)
    d.text(688, 364, 100, 22, "best_state[1:0]", font_size=9, bg="#FAFAFA")

    # FSM -> TRACEBACK (corridor y=472)
    d.arrow(fsm, tb, points=[(385, 472), (795, 472)], exit_x=1, exit_y=0.91, entry_x=0, entry_y=0.81, dashed=1)
    d.text(465, 450, 250, 20, "tbu_load_state, tbu_en, trace_ptr[2:0]", font_size=9, bg="#FAFAFA")

    # TRACEBACK -> FSM feedback (bottom corridor y=545)
    d.arrow(tb, fsm, points=[(895, 545), (287, 545)], exit_x=0.5, exit_y=1, entry_x=0.5, entry_y=1)
    d.text(540, 524, 90, 20, "tb_reg[1:0]", font_size=9.5, bg="#FAFAFA")
    d.save("ch2_02_detail.drawio")


# 7. ch2_03_evolution.drawio
def gen_ch2_03_evolution():
    d = DrawioDiagram(1180, 360)
    d.text(20, 15, 760, 24, "<b>Architectural Evolution &amp; PPA Optimization Roadmap (v1 → v6 → v7 → v8..v10 → v11 → v12)</b>", font_size=13, align="left")

    cards = [
        (20,  "<b>v1 (asic_hier)</b><br>4-ACS Parallel<br>9 soft blocks + top glue<br>Latency = 34 cyc<br><br>Area: 6,987.95 µm²<br>Power: 0.894 mW<br>WNS: +0.473 ns", "#EAECEE", "#566573", 1.5),
        (215, "<b>v6 (asic_spec_v6)</b><br>4-ACS Parallel<br>6 soft blocks, CG on<br>No top glue<br><br>Area: 6,576.31 µm²<br>Power: 0.823 mW<br>WNS: +0.428 ns, 0 DRC", "#D5E8D4", "#82B366", 1.5),
        (410, "<b>v7 (asic_macro_v7)</b><br>4-ACS Parallel<br>6 Hard Macros<br>2 µm halo + rings<br><br>Area: 11,216.70 µm²<br><b>FAIL (&gt;7000 µm²)</b><br>WNS: -0.246 ns (FAIL)", "#F8CECC", "#B85450", 1.5),
        (605, "<b>v8 → v10 (Folded)</b><br>1-ACS Time-Multiplexed<br>v9: scan 0→2→1→3<br>v10: 1-ref BMU<br><br>6 Hard Macros<br>Die ~7,799 µm² (FAIL)<br>Power: 0.250 mW", "#FFF2CC", "#D6B656", 1.5),
        (800, "<b>v11 (asic_fence)</b><br>1-ACS Folded<br>6 Soft Fence regions<br>Latency = 110 cyc<br><br>Cell: 5,161.20 µm²<br>Power: 0.628 mW<br>WNS: +0.134 ns", "#E8DAEF", "#8E44AD", 1.5),
        (995, "<b>v12 (Final Macro)</b><br>1-ACS + 5 Macros<br>Merge PMU+TBU<br>Drop suma/sumb regs<br>Latency = 78, II = 79<br><br><b>Die: 6,966.06 µm²</b><br><b>WNS: +0.698 ns, 0 DRC</b>", "#DAE8FC", "#2E86C1", 2.2),
    ]
    prev = None
    for x, lbl, fl, st, sw in cards:
        cur = d.box(x, 60, 170, 255, lbl, fill=fl, stroke=st, stroke_width=sw, font_size=9.5)
        if prev is not None:
            d.arrow(prev, cur, exit_x=1, exit_y=0.5, entry_x=0, entry_y=0.5)
        prev = cur
    d.save("ch2_03_evolution.drawio")


# 8. ch3_bmu_block.drawio
def gen_ch3_bmu_block():
    d = DrawioDiagram(900, 320)
    d.box(150, 25, 595, 265, "", fill="#F9FBFD", stroke="#6C8EBF", stroke_width=1.8)
    d.text(165, 32, 300, 22, "<b>bmu (RTL_seq_v10/bmu.v)</b>", font_size=12, align="left")

    in_sym = d.box(15, 72, 110, 32, "in_data[1:0]", fill="#E8DAEF", stroke="#8E44AD", font_size=10.5)
    in_sub = d.box(15, 152, 110, 32, "sub_state[1:0]", fill="#E8DAEF", stroke="#8E44AD", font_size=10.5)
    in_en  = d.box(15, 222, 110, 30, "bmu_en (1b)", fill="#E8DAEF", stroke="#8E44AD", font_size=10.5)
    out_ha = d.box(775, 115, 105, 36, "h_a[1:0]", fill="#FADBD8", stroke="#C0392B", font_size=11)

    lut   = d.box(185, 140, 145, 75, "<b>ref_a LUT</b><br>0: 00 | 1: 11<br>2: 10 | 3: 01", fill="#FFF2CC", stroke="#D6B656", font_size=10.5)
    xor_b = d.box(385, 80, 100, 75, "<b>XOR</b><br>diff_a =<br>in_data ^ ref_a", fill="#DAE8FC", stroke="#6C8EBF", font_size=10.5)
    pop   = d.box(520, 80, 95, 75, "<b>Popcount</b><br>diff_a[0] +<br>diff_a[1]", fill="#DAE8FC", stroke="#6C8EBF", font_size=10.5)
    reg   = d.box(645, 80, 80, 130, "<b>Reg</b><br>h_a[1:0]<br>(clk, rstn,<br>bmu_en)", fill="#D5E8D4", stroke="#82B366", font_size=10)

    d.arrow(in_sym, xor_b, exit_x=1, exit_y=0.5, entry_x=0, entry_y=0.25)
    d.arrow(in_sub, lut, exit_x=1, exit_y=0.5, entry_x=0, entry_y=0.4)
    d.arrow(lut, xor_b, points=[(355, 177), (355, 132)], exit_x=1, exit_y=0.5, entry_x=0, entry_y=0.7)
    d.text(328, 125, 55, 18, "ref_a", font_size=9, bg="#F9FBFD")
    d.arrow(xor_b, pop, exit_x=1, exit_y=0.5, entry_x=0, entry_y=0.5)
    d.arrow(pop, reg, exit_x=1, exit_y=0.5, entry_x=0, entry_y=0.3)
    d.arrow(in_en, reg, points=[(160, 237), (620, 237), (620, 185)], exit_x=1, exit_y=0.5, entry_x=0, entry_y=0.8)
    d.arrow(reg, out_ha, exit_x=1, exit_y=0.41, entry_x=0, entry_y=0.5)
    d.save("ch3_bmu_block.drawio")


# 9. ch3_acs_block.drawio
def gen_ch3_acs_block():
    d = DrawioDiagram(1120, 500)
    d.box(145, 20, 820, 460, "", fill="#F9FBFD", stroke="#6C8EBF", stroke_width=1.8)
    d.text(165, 28, 380, 22, "<b>acs (1-Butterfly Folded — RTL_seq_v12/acs.v)</b>", font_size=12, align="left")

    p_ha   = d.box(15, 70, 100, 32, "h_a[1:0]", fill="#E8DAEF", stroke="#8E44AD", font_size=10.5)
    p_sub  = d.box(15, 195, 100, 32, "sub_state[1:0]", fill="#E8DAEF", stroke="#8E44AD", font_size=10.5)
    p_ctrl = d.box(15, 285, 100, 68, "transaction_init<br>pmu_en<br>commit_pm", fill="#E8DAEF", stroke="#8E44AD", font_size=9.5)

    p_dout = d.box(1000, 105, 105, 34, "d_out (1b)", fill="#FADBD8", stroke="#C0392B", font_size=10.5)
    p_scan = d.box(1000, 380, 105, 34, "pm_scan[4:0]", fill="#FADBD8", stroke="#C0392B", font_size=10.5)

    hb       = d.box(185, 115, 115, 44, "<b>h_b = 2 - h_a</b><br>(2-bit)", fill="#FFF2CC", stroke="#D6B656", font_size=10)
    pm_bank  = d.box(185, 280, 195, 150, "<b>PM Register Bank</b><br>pm0, pm1, pm2, pm3 (5b)<br>tmp_pm (5b)<br>Reset/Init: (0, 31, 31, 31)<br>In-place scan: 0→2→1→3", fill="#D5E8D4", stroke="#82B366", font_size=10)
    mux_in   = d.box(350, 180, 140, 56, "<b>Source MUX</b><br>sub_state[1]?<br>(pm2,pm3) : (pm0,pm1)", fill="#FFF2CC", stroke="#D6B656", font_size=9.5)
    add_inf  = d.box(550, 75, 155, 100, "<b>Add + INF Guard</b><br>cand_a = ina + h_a<br>cand_b = inb + h_b<br>Clamp &amp; preserve INF=31", fill="#DAE8FC", stroke="#6C8EBF", font_size=10)
    cmp_sel  = d.box(770, 75, 165, 100, "<b>Compare &amp; Select</b><br>d_out = (eff_a &gt; eff_b)<br>win_pm = d_out ? eff_b : eff_a<br>(Tie → A=0)", fill="#DAE8FC", stroke="#6C8EBF", font_size=10)
    mux_scan = d.box(770, 355, 150, 82, "<b>pm_scan MUX</b><br>case(sub_state)<br>0..3 → pm0..pm3", fill="#FFF2CC", stroke="#D6B656", font_size=10)

    d.arrow(p_ha, add_inf, exit_x=1, exit_y=0.5, entry_x=0, entry_y=0.2)
    d.arrow(p_ha, hb, points=[(160, 86), (160, 137)], exit_x=1, exit_y=0.5, entry_x=0, entry_y=0.5)
    d.arrow(hb, add_inf, points=[(515, 137), (515, 115)], exit_x=1, exit_y=0.5, entry_x=0, entry_y=0.45)
    d.text(370, 117, 55, 18, "h_b[1:0]", font_size=9, bg="#F9FBFD")

    d.arrow(p_sub, mux_in, exit_x=1, exit_y=0.5, entry_x=0, entry_y=0.5)
    d.arrow(pm_bank, mux_in, points=[(245, 245), (420, 245)], exit_x=0.35, exit_y=0, entry_x=0.5, entry_y=1)
    d.text(245, 224, 70, 18, "pm0..pm3", font_size=9, bg="#F9FBFD")
    d.arrow(mux_in, add_inf, points=[(520, 208), (520, 155)], exit_x=1, exit_y=0.5, entry_x=0, entry_y=0.8)
    d.arrow(add_inf, cmp_sel, exit_x=1, exit_y=0.5, entry_x=0, entry_y=0.5)
    d.text(707, 102, 60, 18, "eff_a/b", font_size=9, bg="#F9FBFD")

    d.arrow(cmp_sel, p_dout, exit_x=1, exit_y=0.47, entry_x=0, entry_y=0.5)
    d.arrow(cmp_sel, pm_bank, points=[(852, 268), (330, 268)], exit_x=0.5, exit_y=1, entry_x=0.75, entry_y=0)
    d.text(600, 248, 80, 18, "win_pm[4:0]", font_size=9, bg="#F9FBFD")

    d.arrow(p_ctrl, pm_bank, exit_x=1, exit_y=0.5, entry_x=0, entry_y=0.35)
    d.arrow(pm_bank, mux_scan, exit_x=1, exit_y=0.77, entry_x=0, entry_y=0.5)
    d.text(540, 375, 70, 18, "pm0..pm3", font_size=9, bg="#F9FBFD")
    d.arrow(mux_scan, p_scan, exit_x=1, exit_y=0.5, entry_x=0, entry_y=0.5)
    d.save("ch3_acs_block.drawio")


# 10. ch3_traceback_block.drawio
def gen_ch3_traceback_block():
    d = DrawioDiagram(980, 400)
    d.box(150, 25, 695, 350, "", fill="#F9FBFD", stroke="#82B366", stroke_width=1.8)
    d.text(165, 32, 460, 22, "<b>traceback (Merged Hard Macro — RTL_seq_v12/traceback.v)</b>", font_size=12, align="left")

    p_din  = d.box(15, 75, 105, 32, "d_in (1b)", fill="#E8DAEF", stroke="#8E44AD", font_size=10.5)
    p_pmu  = d.box(15, 125, 105, 48, "pmu_en<br>sub_state[1:0]", fill="#E8DAEF", stroke="#8E44AD", font_size=10)
    p_best = d.box(15, 215, 105, 32, "best_state[1:0]", fill="#E8DAEF", stroke="#8E44AD", font_size=10)
    p_ptr  = d.box(15, 260, 105, 32, "trace_ptr[2:0]", fill="#E8DAEF", stroke="#8E44AD", font_size=10)
    p_tbu  = d.box(15, 305, 105, 46, "tbu_load_state<br>tbu_en", fill="#E8DAEF", stroke="#8E44AD", font_size=10)

    p_out  = d.box(870, 210, 95, 36, "tb_reg[1:0]", fill="#FADBD8", stroke="#C0392B", font_size=10.5)

    u_pmu = d.box(195, 70, 240, 125,
                  "<b>u_pmu (pmu.v)</b><br>4 × 8-bit Shift Registers (p0..p3)<br>"
                  "case(sub_state):<br>0: p0, 1: p2, 2: p1, 3: p3<br>Shift right: {d_in, p[7:1]}",
                  fill="#DAE8FC", stroke="#6C8EBF", font_size=10)

    u_tbu = d.box(535, 145, 275, 195,
                  "<b>u_tbu (tbu.v)</b><br>"
                  "p_slice = {p3[ptr], p2[ptr], p1[ptr], p0[ptr]}<br>"
                  "survivor_bit = p_slice[tb_reg]<br><br>"
                  "Reg tb_reg[1:0]:<br>"
                  "if (tbu_load_state) tb_reg &lt;= best_state;<br>"
                  "else if (tbu_en) tb_reg &lt;= {tb_reg[0], survivor_bit};",
                  fill="#D5E8D4", stroke="#82B366", font_size=10)

    d.arrow(p_din, u_pmu, exit_x=1, exit_y=0.5, entry_x=0, entry_y=0.2)
    d.arrow(p_pmu, u_pmu, exit_x=1, exit_y=0.5, entry_x=0, entry_y=0.6)
    d.arrow(u_pmu, u_tbu, points=[(485, 132), (485, 185)], exit_x=1, exit_y=0.5, entry_x=0, entry_y=0.2)
    d.text(440, 108, 95, 20, "p0..p3 (4×8b)", font_size=9, bg="#F9FBFD")

    d.arrow(p_best, u_tbu, exit_x=1, exit_y=0.5, entry_x=0, entry_y=0.45)
    d.arrow(p_ptr,  u_tbu, exit_x=1, exit_y=0.5, entry_x=0, entry_y=0.68)
    d.arrow(p_tbu,  u_tbu, exit_x=1, exit_y=0.5, entry_x=0, entry_y=0.90)
    d.arrow(u_tbu,  p_out, exit_x=1, exit_y=0.43, entry_x=0, entry_y=0.5)
    d.save("ch3_traceback_block.drawio")


# 11. ch3_tbd_block.drawio
def gen_ch3_tbd_block():
    d = DrawioDiagram(880, 330)
    d.box(150, 25, 580, 280, "", fill="#F9FBFD", stroke="#82B366", stroke_width=1.8)
    d.text(165, 32, 380, 22, "<b>tbd (Sequential Min-Finder — RTL_seq_v9/tbd.v)</b>", font_size=12, align="left")

    p_pm   = d.box(15, 85, 105, 34, "pm_in[4:0]", fill="#E8DAEF", stroke="#8E44AD", font_size=10.5)
    p_sub  = d.box(15, 145, 105, 34, "sub_state[1:0]", fill="#E8DAEF", stroke="#8E44AD", font_size=10.5)
    p_init = d.box(15, 200, 105, 30, "tbd_init (1b)", fill="#E8DAEF", stroke="#8E44AD", font_size=10.5)
    p_en   = d.box(15, 240, 105, 30, "tbd_en (1b)", fill="#E8DAEF", stroke="#8E44AD", font_size=10.5)

    p_out  = d.box(760, 195, 105, 36, "best_state[1:0]", fill="#FADBD8", stroke="#C0392B", font_size=10.5)

    cmp_b  = d.box(225, 85, 155, 80, "<b>Comparator</b><br>pm_in &lt; best_pm ?<br>(Strict &lt;: tie → small idx)", fill="#FFF2CC", stroke="#D6B656", font_size=10)
    reg_pm = d.box(470, 75, 200, 75, "<b>best_pm[4:0] (Reg)</b><br>tbd_init: pm_in<br>tbd_en &amp; lt: pm_in", fill="#D5E8D4", stroke="#82B366", font_size=10)
    reg_st = d.box(470, 185, 200, 90, "<b>best_state[1:0] (Reg)</b><br>tbd_init: 2'd0<br>tbd_en &amp; lt: sub_state", fill="#D5E8D4", stroke="#82B366", font_size=10)

    d.arrow(p_pm, cmp_b, exit_x=1, exit_y=0.5, entry_x=0, entry_y=0.25)
    d.arrow(p_pm, reg_pm, points=[(185, 102), (185, 55), (435, 55), (435, 95)], exit_x=1, exit_y=0.5, entry_x=0, entry_y=0.25)
    d.arrow(cmp_b, reg_pm, exit_x=1, exit_y=0.45, entry_x=0, entry_y=0.6)
    d.arrow(cmp_b, reg_st, points=[(415, 145), (415, 210)], exit_x=1, exit_y=0.75, entry_x=0, entry_y=0.28)
    d.arrow(reg_pm, cmp_b, points=[(570, 165), (302, 165)], exit_x=0.5, exit_y=1, entry_x=0.5, entry_y=1)
    d.text(390, 166, 60, 18, "best_pm", font_size=9, bg="#F9FBFD")
    d.arrow(p_sub,  reg_st, points=[(175, 162), (175, 225)], exit_x=1, exit_y=0.5, entry_x=0, entry_y=0.45)
    d.arrow(p_init, reg_st, points=[(165, 215), (165, 245)], exit_x=1, exit_y=0.5, entry_x=0, entry_y=0.68)
    d.arrow(p_en,   reg_st, points=[(155, 255), (155, 263)], exit_x=1, exit_y=0.5, entry_x=0, entry_y=0.88)
    d.arrow(reg_st, p_out, exit_x=1, exit_y=0.32, entry_x=0, entry_y=0.5)
    d.save("ch3_tbd_block.drawio")


# 12. ch3_fsm_states.drawio — Sắp xếp dạng vòng chữ U gọn, không chồng chéo
def gen_ch3_fsm_states():
    d = DrawioDiagram(1040, 480)
    d.text(25, 15, 650, 24, "<b>FSM Control State Diagram (RTL_seq_v12/fsm_control.v — 7 States)</b>", font_size=13, align="left")

    s_idle = d.circle(45,  175, 95,  "<b>IDLE</b><br>(3'd0)", fill="#E1D5E7", stroke="#9673A6")
    s_load = d.circle(235, 80,  105, "<b>LOAD_HD</b><br>(3'd1)<br>bmu_en=1", fill="#DAE8FC", stroke="#6C8EBF", font_size=10.5)
    s_wr   = d.circle(475, 80,  105, "<b>WRITE_PATH</b><br>(3'd2)<br>pmu_en=1", fill="#DAE8FC", stroke="#6C8EBF", font_size=10.5)
    s_fb   = d.circle(725, 80,  105, "<b>FIND_BEST</b><br>(3'd3)<br>tbd_init/en", fill="#FFF2CC", stroke="#D6B656", font_size=10.5)
    s_bs   = d.circle(890, 215, 105, "<b>BEST_STATE</b><br>(3'd4)<br>tbu_load=1", fill="#FFF2CC", stroke="#D6B656", font_size=10.5)
    s_tb   = d.circle(635, 315, 105, "<b>TRACEBACK</b><br>(3'd5)<br>tbu_en=1", fill="#D5E8D4", stroke="#82B366", font_size=10.5)
    s_out  = d.circle(330, 315, 105, "<b>OUTPUT</b><br>(3'd6)<br>done=1", fill="#F8CECC", stroke="#B85450", font_size=10.5)

    d.arrow(s_idle, s_load, exit_x=0.85, exit_y=0.15, entry_x=0, entry_y=0.5)
    d.text(105, 105, 110, 20, "viterbi_enable=1", font_size=9.5, bg="#FFFFFF")

    d.arrow(s_load, s_wr, exit_x=1, exit_y=0.35, entry_x=0, entry_y=0.35)
    d.text(370, 92, 75, 20, "1 cycle", font_size=9.5, bg="#FFFFFF")

    d.arrow(s_wr, s_load, points=[(527, 215), (287, 215)], exit_x=0.5, exit_y=1, entry_x=0.5, entry_y=1)
    d.text(340, 218, 130, 20, "sub!=3 OR ptr!=7", font_size=9.5, bg="#FFFFFF")

    d.arrow(s_wr, s_fb, exit_x=1, exit_y=0.5, entry_x=0, entry_y=0.5)
    d.text(590, 108, 125, 20, "sub==3 &amp;&amp; ptr==7", font_size=9.5, bg="#FFFFFF")

    d.arrow(s_fb, s_fb, points=[(755, 45), (800, 45)], exit_x=0.3, exit_y=0, entry_x=0.7, entry_y=0)
    d.text(745, 24, 65, 18, "sub!=3", font_size=9.5, bg="#FFFFFF")

    d.arrow(s_fb, s_bs, exit_x=1, exit_y=0.7, entry_x=0.5, entry_y=0)
    d.text(880, 135, 65, 20, "sub==3", font_size=9.5, bg="#FFFFFF")

    d.arrow(s_bs, s_tb, exit_x=0.25, exit_y=1, entry_x=1, entry_y=0.5)
    d.text(810, 340, 115, 20, "1 cyc (ptr&lt;=7)", font_size=9.5, bg="#FFFFFF")

    d.arrow(s_tb, s_tb, points=[(665, 445), (710, 445)], exit_x=0.3, exit_y=1, entry_x=0.7, entry_y=1)
    d.text(645, 448, 85, 18, "ptr!=0 (ptr--)", font_size=9.5, bg="#FFFFFF")

    d.arrow(s_tb, s_out, exit_x=0, exit_y=0.5, entry_x=1, entry_y=0.5)
    d.text(500, 344, 65, 20, "ptr==0", font_size=9.5, bg="#FFFFFF")

    d.arrow(s_out, s_idle, exit_x=0, exit_y=0.4, entry_x=0.65, entry_y=0.95)
    d.text(165, 315, 75, 20, "1 cycle", font_size=9.5, bg="#FFFFFF")
    d.save("ch3_fsm_states.drawio")


# 13. ch3_top_block.drawio
def gen_ch3_top_block():
    d = DrawioDiagram(960, 430)
    d.box(25, 20, 910, 390, "", fill="#F9FBFD", stroke="#2C3E50", stroke_width=2)
    d.text(45, 28, 560, 22, "<b>viterbi_top Hierarchical Organization (5 Hard Macros — Zero Top Glue Logic)</b>", font_size=12, align="left")

    top_b = d.box(370, 65, 220, 50, "<b>viterbi_top</b><br>Pure structural interconnect", fill="#E8DAEF", stroke="#8E44AD", font_size=11)
    m1 = d.box(45,  175, 155, 110, "<b>u_fsm_ctrl</b><br>fsm_control<br>Control + I/O Regs", fill="#FFF2CC", stroke="#D6B656", font_size=10)
    m2 = d.box(225, 175, 145, 110, "<b>u_bmu</b><br>bmu<br>1-ref HD (h_a)", fill="#DAE8FC", stroke="#6C8EBF", font_size=10)
    m3 = d.box(395, 175, 160, 110, "<b>u_acs</b><br>acs<br>1-Butterfly + PM Bank", fill="#DAE8FC", stroke="#6C8EBF", font_size=10)
    m4 = d.box(580, 175, 145, 110, "<b>u_tbd</b><br>tbd<br>Seq Min-Finder", fill="#D5E8D4", stroke="#82B366", font_size=10)
    m5 = d.box(750, 175, 160, 110, "<b>u_traceback</b><br>traceback<br>Merged PMU + TBU", fill="#D5E8D4", stroke="#82B366", font_size=10)

    sub_pmu = d.box(752, 320, 72, 62, "<b>u_pmu</b><br>4×8b", fill="#EBF5FB", stroke="#5499C7", font_size=10)
    sub_tbu = d.box(836, 320, 72, 62, "<b>u_tbu</b><br>tb_reg", fill="#EBF5FB", stroke="#5499C7", font_size=10)

    for m in (m1, m2, m3, m4, m5):
        d.arrow(top_b, m, exit_x=0.5, exit_y=1, entry_x=0.5, entry_y=0)
    d.arrow(m5, sub_pmu, exit_x=0.25, exit_y=1, entry_x=0.5, entry_y=0)
    d.arrow(m5, sub_tbu, exit_x=0.75, exit_y=1, entry_x=0.5, entry_y=0)
    d.save("ch3_top_block.drawio")


# 14. ch4_operation.drawio
def gen_ch4_operation():
    d = DrawioDiagram(1100, 380)
    d.text(25, 15, 650, 24, "<b>Cycle-by-Cycle Execution Schedule (RTL_seq_v12: Latency = 78 cycles)</b>", font_size=13, align="left")

    p0 = d.box(25,  65, 145, 135, "<b>Cycle 0 (e0)</b><br>IDLE → LOAD_HD<br>• input_word &lt;= in<br>• PM=(0,31,31,31)<br>• ptr=0, sub=0", fill="#E1D5E7", stroke="#9673A6", font_size=10)
    p1 = d.box(200, 65, 255, 135, "<b>Cycles 1..64 (8 × 4 × 2)</b><br>LOAD_HD ↔ WRITE_PATH<br>• Odd: BMU latches h_a<br>• Even: ACS writes tmp/pm,<br>  PMU shifts d_out; commit at s=3", fill="#DAE8FC", stroke="#6C8EBF", font_size=10)
    p2 = d.box(485, 65, 175, 135, "<b>Cycles 65..68</b><br>FIND_BEST (4 cyc)<br>• Scan pm0..pm3<br>• tbd_init at cyc 65<br>• tbd_en at cyc 66..68", fill="#FFF2CC", stroke="#D6B656", font_size=10)
    p3 = d.box(690, 65, 165, 135, "<b>Cycle 69 (eL)</b><br>BEST_STATE (1 cyc)<br>• TBU loads best_state<br>• trace_ptr &lt;= 7", fill="#FFF2CC", stroke="#D6B656", font_size=10)
    p4 = d.box(885, 65, 190, 135, "<b>Cycles 70..77 (8 cyc)</b><br>TRACEBACK<br>• decoded_word shift<br>• tb_reg &lt;= {tb[0], d}<br>• trace_ptr: 7 → 0", fill="#D5E8D4", stroke="#82B366", font_size=10)
    p5 = d.box(485, 245, 370, 100, "<b>Cycle 78 (eO) &amp; Cycle 79</b><br>• Cyc 78: OUTPUT → IDLE, output_data &lt;= decoded_word, output_done &lt;= 1<br>• Cyc 79: output_done &lt;= 0; IDLE accepts next word if enable=1 (II = 79)", fill="#F8CECC", stroke="#B85450", font_size=10)

    d.arrow(p0, p1, exit_x=1, exit_y=0.5, entry_x=0, entry_y=0.5)
    d.arrow(p1, p2, exit_x=1, exit_y=0.5, entry_x=0, entry_y=0.5)
    d.arrow(p2, p3, exit_x=1, exit_y=0.5, entry_x=0, entry_y=0.5)
    d.arrow(p3, p4, exit_x=1, exit_y=0.5, entry_x=0, entry_y=0.5)
    d.arrow(p4, p5, points=[(980, 295)], exit_x=0.5, exit_y=1, entry_x=1, entry_y=0.5)
    d.save("ch4_operation.drawio")


# 15. ch5_floorplan_v12.drawio — Kích thước LEF chính xác 100%
def gen_ch5_floorplan_v12():
    # Die: 120.52 x 57.80 um -> scale 7.5 px/um
    S = 7.5
    ox, oy = 85, 92
    die_w, die_h = 120.52 * S, 57.80 * S

    def tr(x_um, y_um, w_um, h_um):
        px = ox + x_um * S
        py = oy + (57.80 - (y_um + h_um)) * S
        return round(px, 1), round(py, 1), round(w_um * S, 1), round(h_um * S, 1)

    d = DrawioDiagram(1050, 595)
    d.text(ox, 12, 890, 24,
           "<b>viterbi_top v12 Floorplan (Die: 120.52 × 57.80 µm = 6,966.06 µm² | Core: 115.00 × 52.36 µm)</b>",
           font_size=13, align="left")

    d.box(ox, oy, round(die_w, 1), round(die_h, 1), "", fill="#F4F6F7", stroke="#1B2631", stroke_width=2, rounded=0)
    cx, cy, cw, ch = tr(2.76, 2.72, 115.00, 52.36)
    d.box(cx, cy, cw, ch, "", fill="#FFFFFF", stroke="#5D6D7E", dashed=1, rounded=0)

    # Exact LEF sizes from build/asic_macro_v12/macros/*/*.lef & pnr_top_v12.tcl
    macros = [
        ("u_fsm_ctrl (R0)<br>35.42 × 52.36 µm<br>@ (2.76, 2.72)",     2.76,  2.72, 35.42, 52.36, "#FFF2CC", "#D6B656"),
        ("u_bmu (R0)<br>15.64 × 8.84 µm<br>@ (40.94, 2.72)",        40.94, 2.72, 15.64,  8.84, "#DAE8FC", "#6C8EBF"),
        ("u_tbd (MY)<br>24.38 × 14.28 µm<br>@ (61.64, 2.72)",       61.64, 2.72, 24.38, 14.28, "#D5E8D4", "#82B366"),
        ("u_acs (R0)<br>45.08 × 36.04 µm<br>@ (40.94, 19.04)",      40.94, 19.04, 45.08, 36.04, "#DAE8FC", "#2E86C1"),
        ("u_traceback (R0)<br>28.06 × 52.36 µm<br>@ (89.70, 2.72)", 89.70, 2.72, 28.06, 52.36, "#D5E8D4", "#27AE60"),
    ]
    for lbl, x, y, w, h, fl, st in macros:
        px, py, pw, ph = tr(x, y, w, h)
        fs = 8.5 if w < 20 else 10.5
        d.box(px, py, pw, ph, f"<b>{lbl}</b>", fill=fl, stroke=st, font_size=fs, rounded=0)

    d.box(15, oy + 40, 62, 350, "<b>LEFT Pins</b><br>(met3)<br>clk, rstn,<br>enable,<br>input[15:0]", fill="#E8DAEF", stroke="#8E44AD", font_size=9)
    d.box(ox + 20, oy - 36, 330, 28, "<b>TOP Pins (met2, x=2.76..38.18)</b>: output_data[7:0], output_done", fill="#FADBD8", stroke="#C0392B", font_size=9.5)
    d.text(ox, oy + round(die_h, 1) + 12, 900, 24,
           "Power Grid: VDD/VSS Core Rings (met3/met4, 0.6µm) + met5 Stripes (1.6µm, pitch 24µm) | Macro Halo: 0.4 µm",
           font_size=10, align="left", color="#333333")
    d.save("ch5_floorplan_v12.drawio")


if __name__ == "__main__":
    gen_01_flow()
    gen_04_survivor_traceback()
    gen_05_top()
    gen_06_protocol()
    gen_ch2_01_partition()
    gen_ch2_02_detail()
    gen_ch2_03_evolution()
    gen_ch3_bmu_block()
    gen_ch3_acs_block()
    gen_ch3_traceback_block()
    gen_ch3_tbd_block()
    gen_ch3_fsm_states()
    gen_ch3_top_block()
    gen_ch4_operation()
    gen_ch5_floorplan_v12()
    print("Regenerated all 15 clean .drawio files.")
