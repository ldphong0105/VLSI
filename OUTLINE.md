# VITERBI DECODER DESIGN SPECIFICATION — Dàn ý

Giữ mục tiêu 60 trang A4 nội dung chính, chưa tính bìa/mục lục/tham khảo. Phân bổ đã xác nhận: Chương 1: 8 trang; Chương 2: 12 trang; Chương 3: 30 trang; Chương 4: 6 trang; Chương 5: 4 trang. Các số trang này bao gồm cả khoảng trắng dành cho hình vẽ và bảng biểu; không tự chuyển số trang giữa các chương. Phân bổ cho từng mục nhỏ bên dưới là định hướng trong phạm vi ngân sách chương.

## Quy cách áp dụng cho tất cả các chương
- Các mục “diagram”, “block diagram”, “state diagram”, “trellis” và “timing” bên dưới là vị trí dành cho hình do người dùng tự thiết kế; không yêu cầu Codex tự vẽ. Không tạo hình tạm.
- Chừa khoảng trắng kích thước phù hợp trong PDF, không có khung bao. Mỗi hình có caption đầy đủ, label riêng biệt, số thứ tự tự động, tên file dự kiến trong Figures/ và ghi chú hướng dẫn chi tiết; đoạn văn vẫn tham chiếu bằng label/ref.
- Hướng dẫn nêu mục đích, khối chức năng, tín hiệu vào/ra, độ rộng, hướng dữ liệu và kết nối giữa các thành phần. Ghi TBD cho thông tin chưa chốt; không sửa kiến trúc hoặc quy ước để phù hợp hình.
- Timing Diagram chỉ có ghi chú tín hiệu, sự kiện, điều kiện, mốc và quan hệ thời gian cần thể hiện. Không giả định waveform hoặc số chu kỳ khi chưa xác định timing chính xác.
- Dùng IfFileExists hoặc macro tương đương để tự nạp hình khi có file trong Figures/; thiếu hình vẫn biên dịch và giữ khoảng trắng. Không sử dụng fbox hoặc hình minh họa thay thế.
- Ghi chú trong PDF phải dễ nhận biết và dễ xóa hoặc ẩn khi hoàn thiện; đồng thời lưu toàn bộ hướng dẫn và tên file dự kiến dưới dạng comment TODO trong nguồn LaTeX. Ghi chú không thay caption.
- Bảng thiếu dữ liệu có vị trí bổ sung, ghi chú các cột, hàng hoặc thông tin cần trình bày và comment TODO; phần chưa có dữ liệu ghi TBD, không bịa thông tin. Giữ caption, label, số thứ tự và tham chiếu đối với bảng được đánh số.
- Tiếp tục cấu trúc project hiện tại, mỗi chương một file LaTeX, dùng XeLaTeX. Kiểm tra dung lượng theo PDF sau biên dịch, tính cả vị trí dành cho hình và bảng.

## Front matter
Cover page; Revision History; Document Purpose; Document Scope; Abbreviations and Terminology; Table of Contents; List of Figures; List of Tables.

## Chapter 1 — Design Overview (8 trang)
- 1.1 Functional Overview: giới thiệu, mục tiêu, chức năng chính, phạm vi và giới hạn, thông số kỹ thuật.
- 1.2 Viterbi Decoding Algorithm: convolutional code; K và R; generator polynomials; encoder states; state transition; trellis; hard decision; survivor selection; traceback và khôi phục dữ liệu.
- 1.3 Top-Level Block Diagram: sơ đồ top, luồng input-output, nguyên lý điều khiển.
- 1.4 Top-Level I/O Specification: I/O table, clock/reset, input control, output data/done.
- 1.5 Operational Requirements: điều kiện bắt đầu/kết thúc, chấp nhận input, reset/enable/busy.

## Chapter 2 — Architecture (12 trang)
- 2.1 Architecture Overview (2): traceback, module partitioning, datapath/control path, xử lý 8 symbol.
- 2.2 Detailed Block Diagram (2): sơ đồ, BMU–ACS, ACS–PMU, PMU/TBD/TBU, FSM connections.
- 2.3 Module Instance Table (1): danh sách và chức năng, phân loại tổ hợp/tuần tự.
- 2.4 Internal Signal Specification (2): clock/reset, control/enable, BM, PM, survivor, traceback.
- 2.5 Data Path Architecture (2): input register, symbol selection, BM calculation, PM update, survivor memory, traceback, output register.
- 2.6 Control Path Architecture (2): FSM, symbol counter, trace pointer, enable generation, phase transitions.
- 2.7 Architectural Design Considerations (1): chọn traceback, 4 ACS song song, độ rộng metric, area/timing/power.

## Chapter 3 — Detailed Block Description (30 trang)
- 3.1 BMU (4): overview, diagram, I/O, BM calculation, Hamming distance, lookup table, detailed operation, timing, reset/enable.
- 3.2 ACS (5): overview, diagram, I/O, add, compare, select, PM update, survivor generation, initialization/INF, tie-breaking, detailed operation, timing, corner cases.
- 3.3 PMU (4): overview, diagram, I/O, survivor memory architecture, storage, shift register, write control, detailed operation, timing, reset/enable.
- 3.4 TBD (3): overview, diagram, I/O, metric comparison, minimum selection, best-state encoding, tie priority, detailed operation, timing.
- 3.5 TBU (5): overview, diagram, I/O, traceback architecture, initial state loading, survivor memory selection, state update, pointer, decoded bit reconstruction, output ordering, detailed operation, timing, example.
- 3.6 FSM CONTROL (5): overview, diagram, I/O, state diagram, seven state descriptions (IDLE, LOAD_HD, ADD_HD, WRITE_PATH, BEST_STATE, TRACEBACK, OUTPUT), transition table, control signals, symbol counter, trace pointer, output data/done, detailed operation, timing.
- 3.7 VITERBI_TOP (4): overview, internal block diagram, I/O, interconnections, symbol MUX, PM initialization, enable coordination, output assembly, reset/global control, timing, overall operation.

## Chapter 4 — System Operation and Timing (6 trang)
- 4.1 Complete Decoding Operation (2): initialization, input loading, BM calculation, PM update, survivor storage, best state selection, traceback, output generation.
- 4.2 System Timing Analysis (2): overall timing, symbol processing, ACS/PMU relation, traceback, done, latency/throughput.
- 4.3 Decoding Example (1): encoded word, BM and PM evolution, survivor decisions, final state, traceback result.
- 4.4 Special Operating Conditions (1): reset during decoding, enable during busy, consecutive transactions, equal metrics, input errors.

## Chapter 5 — Design Constraints and Verification Requirements (4 trang)
- 5.1 Functional Design Constraints (1): interface, clock/reset, data processing, state initialization, correctness.
- 5.2 PPA Design Requirements (1): frequency, area, power, potential critical paths, optimization.
- 5.3 Functional Verification Requirements (1): reset, enable, correctness, error handling, consecutive transactions, module-level verification.
- 5.4 Coverage and Acceptance Criteria (1): directed tests, reference model, statement/branch/condition/expression/FSM coverage, acceptance criteria.

## References
Chỉ sử dụng tài liệu thực tế, không tạo nguồn giả.
