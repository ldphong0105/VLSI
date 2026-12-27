# Báo Cáo Thiết Kế & Layout Bộ Giải Mã Viterbi (Version 1)

**Đề tài:** Thiết kế, kiểm chứng và thực hiện Layout (ASIC) bộ giải mã Viterbi `K=3, R=1/2`  
**Module Top:** `viterbi_top`  
**Công nghệ sử dụng:** SkyWater 130nm HD (`sky130_fd_sc_hd`, góc kiểm tra `ss_100C_1v60` / `ff_100C_1v95`)  
**Công cụ EDA:** Cadence Xcelium 24.09, IMC 23.09, Genus 21.19, Innovus 21.19  

---

## 1. Kết Quả Kiểm Chứng RTL & Code Coverage

* **Mô phỏng chức năng (`xrun`):**
  * `tb_viterbi_units`: **PASS** (`3,216` checks).
  * `tb_viterbi_top`: **PASS 100%** với `66,092` giao dịch (quét toàn bộ `65,536` tổ hợp 16-bit đầu vào, `256` codeword chuẩn, tiêm lỗi bit, `34` vị trí reset bất đồng bộ, test đọc file `output.txt` / `input.txt`).
* **Code Coverage DUT (`imc`):** Đạt **100.00%** trên cả 4 nhóm chỉ tiêu đánh giá của toàn bộ `viterbi_top` và 9 submodule:
  * **Block (Statement):** `100.00%`
  * **Branch:** `100.00%`
  * **Expression / Condition:** `100.00%`
  * **FSM (States & Transitions):** `100.00%` (`15/15`)

---

## 2. Kết Quả Layout Phân Cấp (Version 1 — Giữ Nguyên 9 Submodule)

Thiết kế được tổng hợp giữ nguyên phân cấp (`auto_ungroup none`) và đặt vùng vị trí riêng (`createGuide`) trên floorplan theo luồng dữ liệu:
* **Cột trái:** `bmu` (dưới) và `u_fsm_ctrl` (trên).
* **Cột giữa:** `u_acs1`, `u_acs2`, `u_acs3`, `u_acs4` xếp dọc song song.
* **Cột phải:** `pmu` (dưới), `tbd` (giữa), `tbu` (trên).

### 2.1. Bảng Diện Tích Từng Submodule (Post-Layout)

| Submodule Instance | Module | Số Cell | Diện tích ($\mu\text{m}^2$) | Chức năng |
|---|---|---|---|---|
| `u_fsm_ctrl` | `fsm_control` | 96 | `1132.34` | Máy trạng thái điều khiển & xuất kết quả |
| `pmu` | `pmu` | 33 | `823.29` | Bộ nhớ lưu vết `4 x 8-bit` |
| `u_acs3` | `acs_41` | 63 | `644.37` | Add-Compare-Select trạng thái `S2` |
| `u_acs4` | `acs_40` | 62 | `638.11` | Add-Compare-Select trạng thái `S3` |
| `u_acs2` | `acs_42` | 63 | `625.60` | Add-Compare-Select trạng thái `S1` |
| `u_acs1` | `acs` | 63 | `605.58` | Add-Compare-Select trạng thái `S0` |
| `tbd` | `tbd` | 78 | `454.19` | So sánh chọn `best_state` nhỏ nhất |
| `tbu` | `tbu` | 54 | `387.87` | Truy vết ngược 8 bước |
| `bmu` | `bmu` | 13 | `198.94` | Tính khoảng cách Hamming `h1..h8` |
| *Top glue + Clock Gating* | `viterbi_top` | 100 | `1477.66` | Thanh ghi `pm0..pm3`, `input_word`, mux & CG |
| **Tổng toàn chip** | **`viterbi_top`** | **625** | **`6987.95`** | **Đạt yêu cầu $\le 7000\text{ }\mu\text{m}^2$** |

### 2.2. Tổng Hợp PPA & Kiểm Tra Vật Lý (Sign-off)

| Chỉ tiêu PPA | Yêu cầu đề bài | Genus (Synthesis) | Innovus (Post-Layout) | Đánh giá |
|---|---|---|---|---|
| **Frequency** | $\ge 200\text{ MHz}$ | `208.33 MHz` (`WNS = +6.7 ps`) | `208.33 MHz` (`Setup WNS = +0.473 ns`, $F_{\max} \approx 231.1\text{ MHz}$) | **ĐẠT** (`0` violating paths) |
| **Hold Timing** | `WNS >= 0` | — | `Hold WNS = +0.010 ns` (`TNS = 0.000 ns`) | **ĐẠT** (`0` violating paths) |
| **Cell Area** | $\le 7000\text{ }\mu\text{m}^2$ | `6809.03` $\mu\text{m}^2$ | `6987.95` $\mu\text{m}^2$ | **ĐẠT** |
| **Total Power** | $\le 1.5\text{ mW}$ | `0.751 mW` | `0.894 mW` (Internal `0.530`, Switching `0.359`, Leakage `0.005 mW`) | **ĐẠT** |
| **DRC** | `0` lỗi | — | **0 DRC violations** | **ĐẠT** |
