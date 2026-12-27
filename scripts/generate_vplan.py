"""Generate Vplan_Viterbi_Decoder.xlsx matching the course Verification Plan format.

Zero external dependencies: writes a standard Office Open XML (.xlsx) workbook
using Python's built-in zipfile and xml.sax.saxutils modules.
"""
from pathlib import Path
from xml.sax.saxutils import escape
import zipfile


VPLAN_ROWS = [
    # (big_no, big_item, med_no, med_item, small_no, small_item, desc, num, fin, prio, pic, pat_file, task_name, r1_res, r1_date, r1_note, r2_res, r2_date, r2_note)
    (1, "Reset & Initialization", 1, "Asynchronous Reset", 1, "Initial Power-on Reset",
     "Assert rstn=0 asynchronously; verify output_data=0, output_done=0, PM=(0,31,31,31), PMU=0, TBU=0.",
     1, 1, "High", "Team", "tb_viterbi_top.v / tb_viterbi_units.v", "initial async reset", "Not Run", "", "Pending HDL sim", "Not Run", "", ""),
    (1, "Reset & Initialization", 1, "Asynchronous Reset", 2, "Reset During Active Transaction",
     "Assert rstn=0 between clock edges at every cycle offset 0..33; verify immediate clear and no ghost done.",
     1, 1, "High", "Team", "tb_viterbi_top.v", "abort_transaction(0..33)", "Not Run", "", "Pending HDL sim", "Not Run", "", ""),
    (1, "Reset & Initialization", 1, "Asynchronous Reset", 3, "Reset During output_done Pulse",
     "Assert rstn=0 while output_done=1; verify output_done and output_data clear immediately and next decode works.",
     1, 1, "High", "Team", "tb_viterbi_top.v", "done reset setup", "Not Run", "", "Pending HDL sim", "Not Run", "", ""),

    (2, "Control & Handshake", 1, "Enable & Busy Protocol", 1, "Single-Cycle Enable in IDLE",
     "Pulse viterbi_enable=1 for 1 cycle in IDLE; verify input_data is latched and output_done pulses after 34 cycles.",
     1, 1, "High", "Team", "tb_viterbi_top.v", "decode_and_check(word, 0)", "Not Run", "", "Pending HDL sim", "Not Run", "", ""),
    (2, "Control & Handshake", 1, "Enable & Busy Protocol", 2, "Ignore Enable & Input Noise While Busy",
     "Toggle viterbi_enable and input_data during busy cycles 1..33; verify current decode is unaffected.",
     1, 1, "High", "Team", "tb_viterbi_top.v", "decode_and_check(word, 1)", "Not Run", "", "Pending HDL sim", "Not Run", "", ""),
    (2, "Control & Handshake", 1, "Enable & Busy Protocol", 3, "Held Enable Back-to-Back",
     "Keep viterbi_enable=1 across multiple words; verify II=35 cycles, no early restart, and clean output_done pulse.",
     1, 1, "Medium", "Team", "tb_viterbi_top.v", "held_enable_test", "Not Run", "", "Pending HDL sim", "Not Run", "", ""),

    (3, "Unit-Level Verification", 1, "BMU (Branch Metric Unit)", 1, "Hamming Distance Lookup & Hold",
     "Drive all 4 symbols (00,01,10,11) with bmu_en=1 and verify h1..h8; verify outputs hold when bmu_en=0.",
     1, 1, "High", "Team", "tb_viterbi_units.v", "BMU lookup & hold", "Not Run", "", "Pending HDL sim", "Not Run", "", ""),
    (3, "Unit-Level Verification", 2, "ACS (Add-Compare-Select)", 1, "Candidate Sum, INF Saturation & Tie",
     "Sweep PMa,PMb in [0..16,31] and BMa,BMb in [0..2]; verify INF=31 absorbs, min select, tie prefers A (sur=0).",
     1, 1, "High", "Team", "tb_viterbi_units.v", "ACS candidate/INF/tie", "Not Run", "", "Pending HDL sim", "Not Run", "", ""),
    (3, "Unit-Level Verification", 2, "ACS (Add-Compare-Select)", 2, "ACS Enable Hold",
     "Deassert acs_en=0 with changing inputs; verify registered suma/sumb and outputs hold.",
     1, 1, "Medium", "Team", "tb_viterbi_units.v", "ACS hold", "Not Run", "", "Pending HDL sim", "Not Run", "", ""),
    (3, "Unit-Level Verification", 3, "PMU (Path Memory Unit)", 1, "8-Step Right Shift & Hold",
     "Shift 8 survivor decision vectors into p0..p3 (MSB-in); verify bit[7] newest and hold when pmu_en=0.",
     1, 1, "High", "Team", "tb_viterbi_units.v", "PMU shift & hold", "Not Run", "", "Pending HDL sim", "Not Run", "", ""),
    (3, "Unit-Level Verification", 4, "TBD (Traceback Decision)", 1, "Minimum Metric & Tie-Breaking",
     "Test 256 combinations of (0,1,16,31) on sta0..sta3; verify lowest metric wins and ties prefer lowest state index.",
     1, 1, "High", "Team", "tb_viterbi_units.v", "TBD priority/minimum", "Not Run", "", "Pending HDL sim", "Not Run", "", ""),
    (3, "Unit-Level Verification", 5, "TBU (Traceback Unit)", 1, "Load, Step, Hold & Load Priority",
     "Test load (best_state), predecessor step across all 4 states and ptr 0..7, hold, and load>step priority.",
     1, 1, "High", "Team", "tb_viterbi_units.v", "TBU load/step/hold/priority", "Not Run", "", "Pending HDL sim", "Not Run", "", ""),

    (4, "System-Level Decoding", 1, "Clean & Corner Patterns", 1, "Boundary & Alternating Words",
     "Decode 0x0000, 0xFFFF, 0xAAAA, 0x5555, 0xE17E and verify exact decoded output and 1-cycle output_done.",
     1, 1, "High", "Team", "tb_viterbi_top.v", "Boundary decode_and_check", "Not Run", "", "Pending HDL sim", "Not Run", "", ""),
    (4, "System-Level Decoding", 1, "Clean & Corner Patterns", 2, "All 256 Clean Codewords",
     "Encode all 256 8-bit messages and verify viterbi_top recovers 100% of original bytes.",
     1, 1, "High", "Team", "tb_viterbi_top.v", "256 clean codewords loop", "Not Run", "", "Pending HDL sim", "Not Run", "", ""),
    (4, "System-Level Decoding", 2, "Error Correction & Nearest Codeword", 1, "Single-Bit Error Injection",
     "Inject single-bit errors across all 16 bit positions on sampled codewords; verify error correction.",
     1, 1, "High", "Team", "tb_viterbi_top.v", "1-bit error injection loop", "Not Run", "", "Pending HDL sim", "Not Run", "", ""),
    (4, "System-Level Decoding", 2, "Error Correction & Nearest Codeword", 2, "Exhaustive 65,536-Word Regression",
     "Decode all 65,536 possible 16-bit inputs and compare against register-exchange nearest-codeword reference.",
     1, 1, "High", "Team", "tb_viterbi_top.v", "65536 exhaustive loop", "Not Run", "", "Pending HDL sim", "Not Run", "", ""),
    (4, "System-Level Decoding", 3, "External File Vectors", 1, "File-Based output.txt / input.txt Check",
     "Read 16-bit vectors from output.txt (hex or binary) and compare decoded 8-bit output against input.txt (100% pass).",
     1, 1, "High", "Team", "tb_viterbi_top.v", "+INPUT_FILE / +EXPECTED_FILE", "Not Run", "", "Pending HDL sim", "Not Run", "", ""),

    (5, "Code Coverage Sign-off", 1, "DUT 100% Coverage", 1, "Statement, Branch, FSM, Condition, Expression",
     "Run QuestaSim coverage (+cover=bcestf) on viterbi_top and all submodules; verify 100% on all 5 metrics.",
     1, 1, "High", "Team", "scripts/run_questa.do", "vcover report -details", "Not Run", "", "Pending QuestaSim", "Not Run", "", ""),
]


def col_letter(idx):
    s = ""
    while idx > 0:
        idx, rem = divmod(idx - 1, 26)
        s = chr(65 + rem) + s
    return s


def build_xlsx(out_path: Path):
    # Styles:
    # 0: default
    # 1: title/section header (bold, dark blue fill, white text)
    # 2: phase group header (bold, light blue/orange/gray fill, centered, border)
    # 3: column header (bold, gray fill, centered, border, wrap)
    # 4: data cell (wrap, border, top-aligned)
    # 5: centered data cell (wrap, border, centered)
    # 6: summary label (bold, yellow fill, border)
    # 7: summary formula (bold, border, centered)
    styles_xml = """<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<styleSheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main">
  <fonts count="4">
    <font><sz val="10"/><name val="Calibri"/></font>
    <font><b/><sz val="10"/><name val="Calibri"/></font>
    <font><b/><sz val="11"/><color rgb="FFFFFFFF"/><name val="Calibri"/></font>
    <font><b/><sz val="10"/><color rgb="FF1F4E78"/><name val="Calibri"/></font>
  </fonts>
  <fills count="7">
    <fill><patternFill patternType="none"/></fill>
    <fill><patternFill patternType="gray125"/></fill>
    <fill><patternFill patternType="solid"><fgColor rgb="FF1F4E78"/></patternFill></fill>
    <fill><patternFill patternType="solid"><fgColor rgb="FFD9E1F2"/></patternFill></fill>
    <fill><patternFill patternType="solid"><fgColor rgb="FFFCE4D6"/></patternFill></fill>
    <fill><patternFill patternType="solid"><fgColor rgb="FFE2EFDA"/></patternFill></fill>
    <fill><patternFill patternType="solid"><fgColor rgb="FFFFF2CC"/></patternFill></fill>
  </fills>
  <borders count="2">
    <border><left/><right/><top/><bottom/><diagonal/></border>
    <border>
      <left style="thin"><color rgb="FF808080"/></left>
      <right style="thin"><color rgb="FF808080"/></right>
      <top style="thin"><color rgb="FF808080"/></top>
      <bottom style="thin"><color rgb="FF808080"/></bottom>
      <diagonal/>
    </border>
  </borders>
  <cellStyleXfs count="1"><xf numFmtId="0" fontId="0" fillId="0" borderId="0"/></cellStyleXfs>
  <cellXfs count="10">
    <xf numFmtId="0" fontId="0" fillId="0" borderId="0" xfId="0"/>
    <xf numFmtId="0" fontId="2" fillId="2" borderId="1" xfId="0" applyFont="1" applyFill="1" applyBorder="1" applyAlignment="1"><alignment horizontal="center" vertical="center" wrapText="1"/></xf>
    <xf numFmtId="0" fontId="1" fillId="3" borderId="1" xfId="0" applyFont="1" applyFill="1" applyBorder="1" applyAlignment="1"><alignment horizontal="center" vertical="center" wrapText="1"/></xf>
    <xf numFmtId="0" fontId="1" fillId="4" borderId="1" xfId="0" applyFont="1" applyFill="1" applyBorder="1" applyAlignment="1"><alignment horizontal="center" vertical="center" wrapText="1"/></xf>
    <xf numFmtId="0" fontId="1" fillId="5" borderId="1" xfId="0" applyFont="1" applyFill="1" applyBorder="1" applyAlignment="1"><alignment horizontal="center" vertical="center" wrapText="1"/></xf>
    <xf numFmtId="0" fontId="0" fillId="0" borderId="1" xfId="0" applyBorder="1" applyAlignment="1"><alignment horizontal="left" vertical="top" wrapText="1"/></xf>
    <xf numFmtId="0" fontId="0" fillId="0" borderId="1" xfId="0" applyBorder="1" applyAlignment="1"><alignment horizontal="center" vertical="center" wrapText="1"/></xf>
    <xf numFmtId="0" fontId="1" fillId="6" borderId="1" xfId="0" applyFont="1" applyFill="1" applyBorder="1" applyAlignment="1"><alignment horizontal="center" vertical="center" wrapText="1"/></xf>
    <xf numFmtId="0" fontId="3" fillId="0" borderId="1" xfId="0" applyFont="1" applyBorder="1" applyAlignment="1"><alignment horizontal="center" vertical="center"/></xf>
    <xf numFmtId="10" fontId="1" fillId="0" borderId="1" xfId="0" applyFont="1" applyNumberFormat="1" applyBorder="1" applyAlignment="1"><alignment horizontal="center" vertical="center"/></xf>
  </cellXfs>
</styleSheet>"""

    rows_xml = []
    merges = []

    def make_cell(r, c, val, style=0, is_formula=False):
        ref = f"{col_letter(c)}{r}"
        if is_formula:
            return f'<c r="{ref}" s="{style}"><f>{escape(val)}</f></c>'
        if isinstance(val, (int, float)):
            return f'<c r="{ref}" s="{style}"><v>{val}</v></c>'
        return f'<c r="{ref}" s="{style}" t="inlineStr"><is><t>{escape(str(val))}</t></is></c>'

    first_data_row = 7
    last_data_row = first_data_row + len(VPLAN_ROWS) - 1

    # Row 1: Title & Summary Header
    r1 = [make_cell(1, 1, "VERIFICATION PLAN - VITERBI DECODER (K=3, R=1/2, 16-bit -> 8-bit)", 1)]
    r1 += [make_cell(1, c, "", 1) for c in range(2, 20)]
    merges.append("A1:S1")
    rows_xml.append(f'<row r="1" ht="24" customHeight="1">{"".join(r1)}</row>')

    # Row 2-3: Summary table
    r2 = [
        make_cell(2, 1, "Summary", 7), make_cell(2, 2, "", 7),
        make_cell(2, 3, "Total Items", 7), make_cell(2, 4, "Planned", 7),
        make_cell(2, 5, "Round 1 Pass", 7), make_cell(2, 6, "Round 1 Fail", 7),
        make_cell(2, 7, "Round 1 Pass Rate", 7),
        make_cell(2, 8, "Round 2 Pass", 7), make_cell(2, 9, "Round 2 Fail", 7),
        make_cell(2, 10, "Round 2 Pass Rate", 7),
    ]
    merges.append("A2:B2")
    rows_xml.append(f'<row r="2" ht="20" customHeight="1">{"".join(r2)}</row>')

    r3 = [
        make_cell(3, 1, "DUT: viterbi_top", 8), make_cell(3, 2, "", 8),
        make_cell(3, 3, f"COUNTA(F{first_data_row}:F{last_data_row})", 8, True),
        make_cell(3, 4, f"SUM(H{first_data_row}:H{last_data_row})", 8, True),
        make_cell(3, 5, f'COUNTIF(N{first_data_row}:N{last_data_row},"Pass")', 8, True),
        make_cell(3, 6, f'COUNTIF(N{first_data_row}:N{last_data_row},"Fail")', 8, True),
        make_cell(3, 7, f'IF(C3=0,0,E3/C3)', 9, True),
        make_cell(3, 8, f'COUNTIF(Q{first_data_row}:Q{last_data_row},"Pass")', 8, True),
        make_cell(3, 9, f'COUNTIF(Q{first_data_row}:Q{last_data_row},"Fail")', 8, True),
        make_cell(3, 10, f'IF(C3=0,0,H3/C3)', 9, True),
    ]
    merges.append("A3:B3")
    rows_xml.append(f'<row r="3" ht="20" customHeight="1">{"".join(r3)}</row>')

    # Row 4: blank spacer
    rows_xml.append('<row r="4"/>')

    # Row 5: Group headers
    r5 = [
        make_cell(5, 1, "Feature / Item Breakdown", 2), *[make_cell(5, c, "", 2) for c in range(2, 8)],
        make_cell(5, 8, "Planning Phase", 3), *[make_cell(5, c, "", 3) for c in range(9, 12)],
        make_cell(5, 12, "Test Pattern / Test Implementation Phase", 4), make_cell(5, 13, "", 4),
        make_cell(5, 14, "Execution Phase - Round 1", 2), make_cell(5, 15, "", 2), make_cell(5, 16, "", 2),
        make_cell(5, 17, "Execution Phase - Round 2", 3), make_cell(5, 18, "", 3), make_cell(5, 19, "", 3),
    ]
    merges += ["A5:G5", "H5:K5", "L5:M5", "N5:P5", "Q5:S5"]
    rows_xml.append(f'<row r="5" ht="22" customHeight="1">{"".join(r5)}</row>')

    # Row 6: Column headers
    headers = [
        "No", "Big Item", "No", "Medium Item", "No", "Small Item", "Description",
        "Number", "Finished", "Priority", "PIC",
        "Test Pattern File", "Test Number / Task",
        "Result", "Date", "Note",
        "Result", "Date", "Note",
    ]
    r6 = [make_cell(6, idx + 1, h, 2 if idx < 7 or 13 <= idx <= 15 else (3 if idx < 11 or idx >= 16 else 4)) for idx, h in enumerate(headers)]
    rows_xml.append(f'<row r="6" ht="24" customHeight="1">{"".join(r6)}</row>')

    # Data rows
    for offset, row in enumerate(VPLAN_ROWS):
        r_idx = first_data_row + offset
        cells = []
        for c_idx, val in enumerate(row, start=1):
            style = 6 if c_idx in (1, 3, 5, 8, 9, 10, 11, 14, 15, 17, 18) else 5
            cells.append(make_cell(r_idx, c_idx, val, style))
        rows_xml.append(f'<row r="{r_idx}" ht="32" customHeight="1">{"".join(cells)}</row>')

    widths = [5, 22, 5, 24, 5, 28, 46, 9, 9, 9, 10, 24, 26, 10, 12, 18, 10, 12, 18]
    cols_xml = "".join(
        f'<col min="{i}" max="{i}" width="{w}" customWidth="1"/>'
        for i, w in enumerate(widths, start=1)
    )
    merges_xml = "".join(f'<mergeCell ref="{m}"/>' for m in merges)

    sheet_xml = f"""<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<worksheet xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main">
  <sheetViews><sheetView workbookViewId="0"><pane ySplit="6" topLeftCell="A7" activePane="bottomLeft" state="frozen"/></sheetView></sheetViews>
  <cols>{cols_xml}</cols>
  <sheetData>{"".join(rows_xml)}</sheetData>
  <mergeCells count="{len(merges)}">{merges_xml}</mergeCells>
</worksheet>"""

    content_types = """<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">
  <Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>
  <Default Extension="xml" ContentType="application/xml"/>
  <Override PartName="/xl/workbook.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.sheet.main+xml"/>
  <Override PartName="/xl/worksheets/sheet1.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.worksheet+xml"/>
  <Override PartName="/xl/styles.xml" ContentType="application/vnd.openxmlformats-officedocument.spreadsheetml.styles+xml"/>
</Types>"""

    root_rels = """<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
  <Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="xl/workbook.xml"/>
</Relationships>"""

    workbook_xml = """<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<workbook xmlns="http://schemas.openxmlformats.org/spreadsheetml/2006/main" xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships">
  <sheets><sheet name="Verification Plan" sheetId="1" r:id="rId1"/></sheets>
</workbook>"""

    wb_rels = """<?xml version="1.0" encoding="UTF-8" standalone="yes"?>
<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">
  <Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/worksheet" Target="worksheets/sheet1.xml"/>
  <Relationship Id="rId2" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/styles" Target="styles.xml"/>
</Relationships>"""

    with zipfile.ZipFile(out_path, "w", compression=zipfile.ZIP_DEFLATED) as zf:
        zf.writestr("[Content_Types].xml", content_types)
        zf.writestr("_rels/.rels", root_rels)
        zf.writestr("xl/workbook.xml", workbook_xml)
        zf.writestr("xl/_rels/workbook.xml.rels", wb_rels)
        zf.writestr("xl/styles.xml", styles_xml)
        zf.writestr("xl/worksheets/sheet1.xml", sheet_xml)


if __name__ == "__main__":
    target = Path(__file__).resolve().parent.parent / "Vplan_Viterbi_Decoder.xlsx"
    build_xlsx(target)
    print(f"Generated {target} ({len(VPLAN_ROWS)} test items)")
