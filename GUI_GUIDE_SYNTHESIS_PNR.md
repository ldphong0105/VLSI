# Hướng Dẫn Các Bước Lớn Thực Hành GUI — Giai Đoạn 4 & Giai Đoạn 5

Tài liệu tóm tắt lộ trình thực hành **Synthesis (Cadence Genus)** và **Layout / PnR (Cadence Innovus GUI)** cho khối `viterbi_top` từ một thư mục trống trên server (đã cài sẵn phần mềm Cadence và PDK).

---

## GIAI ĐOẠN 4: TỔNG HỢP MẠCH (SYNTHESIS — CADENCE GENUS)

1. **Chuẩn bị thư mục & dữ liệu đầu vào:**
   * Tạo cấu trúc thư mục làm việc (`rtl/`, `constraints/`, `syn/`, `pnr/`).
   * Chuẩn bị đầy đủ file RTL Verilog (`bmu.v`, `acs.v`, `pmu.v`, `tbd.v`, `tbu.v`, `fsm_control.v`, `viterbi_top.v`).
   * Xác định đường dẫn thư viện PDK chuẩn (`.lib` góc slow/typical/fast, `.tlef`, `.lef`).

2. **Tạo file ràng buộc thời gian (`.sdc`):**
   * Khai báo xung clock (`create_clock`, mục tiêu $\ge 200\text{ MHz}$, gợi ý `3.8 ns` $\approx 263\text{ MHz}$), `clock_uncertainty`, `input_delay`, `output_delay`, `driving_cell`, `load`, và `set_false_path` cho `rstn`.

3. **Khởi động Genus & nạp thiết kế:**
   * Mở Genus (chế độ GUI hoặc terminal tương tác `genus -gui`).
   * Nạp thư viện `.lib` và `.lef`, đọc RTL, thực hiện `elaborate viterbi_top` và kiểm tra lỗi kết nối (`check_design`).

4. **Chạy tổng hợp & tối ưu PPA:**
   * Nạp file `.sdc`, bật clock gating (để giảm công suất $\le 1.5\text{ mW}$).
   * Chạy lần lượt 3 bước: `syn_generic` $\rightarrow$ `syn_map` $\rightarrow$ `syn_opt`.

5. **Kiểm tra báo cáo PPA & xuất file cho PnR:**
   * Xem báo cáo `timing`, `area`, `power`, `qor` (đảm bảo `WNS >= 0`, `Area <= 7000 µm²`, `Power <= 1.5 mW`).
   * Xuất netlist sau tổng hợp (`*_syn.v`), ràng buộc (`*_syn.sdc`) và delay (`*_syn.sdf`).

---

## GIAI ĐOẠN 5: THIẾT KẾ VẬT LÝ / LAYOUT (PNR — CADENCE INNOVUS GUI)

1. **Chuẩn bị file MMMC & khởi tạo thiết kế (`Import Design`):**
   * Tạo file `.mmmc` khai báo 3 góc thư viện (`slow`, `typical`, `fast`), file `.sdc`, và file công nghệ RC (`qrcTechFile`).
   * Mở `innovus` (GUI), vào **File $\rightarrow$ Import Design** để nạp netlist `*_syn.v`, top cell `viterbi_top`, `.tlef` + `.lef`, nguồn `VDD`/`VSS`, và file `.mmmc`.

2. **Floorplan & Power Planning:**
   * Tạo khung chip (**Floorplan $\rightarrow$ Specify Floorplan**): chọn tỷ lệ `1:1`, mật độ cell (utilization ~`75%–80%` để gọn dưới `7000 µm²`), chừa lề cho power ring.
   * Khai báo kết nối nguồn toàn cục (`Global Net Connections`: `VDD`/`VSS` tới `VPWR`/`VGND`/`VPB`/`VNB`).
   * Vẽ **Power Ring** bao quanh core, **Power Stripes** dọc/ngang, và chạy **Special Route (`sroute`)** nối nguồn vào từng hàng standard cell.

3. **Placement (Đặt cell tự động):**
   * Cấu hình lớp đi dây tối thiểu (`met1`, tránh dùng `li1` để không đụng DRC với filler).
   * Chạy **Place $\rightarrow$ Place Standard Cell** (kèm tối ưu Pre-CTS) và kiểm tra mật độ, độ tắc nghẽn (congestion) trên GUI.

4. **Clock Tree Synthesis (CTS):**
   * Khai báo danh sách `clkbuf` / `clkinv` của thư viện và thông số skew/transition mục tiêu.
   * Chạy **CCOpt / Clock Tree Synthesis** để cân bằng cây xung nhịp tới toàn bộ Flip-Flop, kiểm tra cây clock và skew trên GUI.

5. **Routing & Post-Route Optimization:**
   * Chạy **Route $\rightarrow$ NanoRoute $\rightarrow$ Route** để đi dây tín hiệu.
   * Chuyển sang chế độ phân tích **OCV** (`onChipVariation`) và chạy **Optimize Design (Post-Route)** cho cả Setup và Hold.
   * Chèn **Filler cells** lấp đầy các khoảng trống trên hàng cell.

6. **Kiểm tra Sign-off & Xuất kết quả:**
   * Chạy **Verify $\rightarrow$ Verify Geometry / DRC** (mục tiêu `0` lỗi) và **Verify Connectivity**.
   * Chạy **Timing $\rightarrow$ Report Timing (Post-Route)** cho cả Setup & Hold, xem **Area** và **Power** cuối cùng.
   * Lưu thiết kế (`.enc`), xuất netlist sau layout (`*_pnr.v`), `.sdf`, `.def` / `.gds` để lưu hồ sơ và chạy mô phỏng hậu kiểm.
