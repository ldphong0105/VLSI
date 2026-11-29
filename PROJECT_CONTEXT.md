# PROJECT_CONTEXT.md — Viterbi Decoder Design Specification

## Bối cảnh và tiến độ
Workspace Windows: `C:\Users\ldp01\Workspace\VLSI`. Người dùng đã trao đổi dàn ý khoảng 60 trang, tạo project LaTeX tách file đến hết Chương 1. Chương 1–5 hiện đã có bản thảo LaTeX; số trang thực tế và bố cục toàn bộ báo cáo chưa được nghiệm thu. Người dùng tự bổ sung hình và bảng sau. Nguồn: requirement - functional_spec - Vplan - Viterbi.pdf; vlsi.docx (bản thiết kế ban đầu 14 trang); ảnh mục lục tham khảo. Đọc bản gốc và LaTeX thực tế trước khi viết. Đã tạo bản RTL Verilog-2001 và testbench trong RTL/ và Testbench/; chưa có kết quả mô phỏng HDL, coverage hoặc PPA ASIC được xác nhận.

## Yêu cầu chính thức
Các yêu cầu trong mục này lấy từ tài liệu yêu cầu môn học; quy cách biên soạn do người dùng xác nhận được ghi riêng bên dưới.
K=3, R=1/2, G1=x²+x+1 (111), G2=x²+1 (101). Giải mã Trellis 16 bit thành 8 bit cho mọi tổ hợp đầu vào. Frequency ≥200 MHz (ưu tiên cao nhất), area ≤7000 µm², power ≤1.5 mW. Không đổi giao diện top. Testbench cuối kỳ do giảng viên cung cấp file input/output.

| Port | Direction | Width | Description |
|---|---|---|---|
| clk | Input | 1 | Rising edge clock |
| rstn | Input | 1 | Active-low asynchronous reset |
| viterbi_enable | Input | 1 | Start decoding |
| input_data | Input | 16 | Encoded word |
| output_data | Output | 8 | Decoded word |
| output_done | Output | 1 | Completion pulse |

Tên module dùng trong báo cáo: viterbi_top; kiểm tra tên module chính xác với tài liệu và RTL. Không thêm busy/ready vào top.

## Kiến trúc hiện tại
Hard Decision, Traceback Architecture, giải mã từng word độc lập (truncated decoding), trạng thái đầu S0=00, cuối tự do chọn metric nhỏ nhất. 4 state, 8 nhánh mỗi bước, 8 symbol × 2 bit. Branch Metric 2 bit (0–2), Path Metric 5 bit, INF=31, cận trên metric đường hợp lệ=16. Survivor memory 4×8 bit; traceback 8 bước, không dùng continuous decoding depth 15.

6 loại module con, 9 instance: BMU (1), ACS (4), PMU (1), TBD (1), TBU (1), FSM CONTROL (1). Top có MUX chọn symbol, khởi tạo metric và kết nối nội bộ.
- BMU: tính h1–h8 từ symbol 2 bit, bảng tra Hamming distance.
- ACS: cộng hai candidate metric, so sánh, chọn metric nhỏ nhất và survivor decision; INF phải giữ nguyên khi cộng.
- PMU: P0–P3, mỗi thanh ghi 8 bit, dịch phải và đưa bit mới vào MSB theo bản hiện tại.
- TBD: so sánh bốn metric cuối, xuất best_state[1:0], logic tổ hợp.
- TBU: nạp best_state, đọc Px[trace_ptr], truy về predecessor, khôi phục bit thông tin.
- FSM CONTROL: IDLE → LOAD_HD → ADD_HD → WRITE_PATH (lặp 8 symbol) → BEST_STATE → TRACEBACK (8 bước) → OUTPUT → IDLE. Quản lý enable, cnt_symbol, trace_ptr và output. Số chu kỳ từng trạng thái chưa xác nhận.

## Encoder và Trellis
S={m1,m2}, c1=u XOR m1 XOR m2, c2=u XOR m2, next_state={u,m1}. S0=00, S1=01, S2=10, S3=11. Symbol đề xuất {c1,c2}.

| Branch | Source | Input bit | Destination | Symbol |
|---|---|---|---|---|
| h1 | S0 | 0 | S0 | 00 |
| h2 | S1 | 0 | S0 | 11 |
| h3 | S0 | 1 | S2 | 11 |
| h4 | S1 | 1 | S2 | 00 |
| h5 | S2 | 0 | S1 | 10 |
| h6 | S3 | 0 | S1 | 01 |
| h7 | S2 | 1 | S3 | 01 |
| h8 | S3 | 1 | S3 | 10 |

ACS1 (S0): S0+h1, S1+h2; ACS2 (S1): S2+h5, S3+h6; ACS3 (S2): S0+h3, S1+h4; ACS4 (S3): S2+h7, S3+h8. Khởi tạo mỗi giao dịch PM0=0, PM1=PM2=PM3=INF. BM=popcount(received XOR expected); PM mới=min(PM cũ+BM) trên nhánh hợp lệ.

## Hiệu chỉnh Traceback quan trọng
Bản vlsi.docx nhầm survivor decision bit với decoded bit. Với quy ước trên và nhánh A/B theo bảng (A=0, B=1): decoded_bit=current_state[1]; previous_state={current_state[0],survivor_bit}. Lấy decoded bit trước khi cập nhật trạng thái để tránh lệch chu kỳ. Sau 8 lần PMU dịch phải và đưa bit mới vào MSB, bit 7 mới nhất, bit 0 cũ nhất; trace_ptr từ 7 về 0. Phân biệt lớp trạng thái t=0..8 với chỉ số symbol 0..7.

## Quy ước đề xuất trong Chương 1 — cần đối chiếu RTL/testbench
- Symbol theo MSB→LSB, đầu input_data[15:14], cuối [1:0]; G1 bit cao, G2 bit thấp; bit thông tin đầu tiên output_data[7].
- ACS tie ưu tiên A (<=); survivor A=0, B=1. TBD tie ưu tiên state chỉ số nhỏ hơn.
- Chốt input_data tại cạnh clock chấp nhận enable trong IDLE. Bỏ qua yêu cầu khi busy, không có hàng đợi.
- Enable nên là xung 1 chu kỳ; nếu giữ cao khi về IDLE có thể khởi động giao dịch mới theo giao thức lấy mẫu mức.
- output_data giữ kết quả cũ đến lúc kết quả mới hoàn thành; output_done xung 1 chu kỳ cùng kết quả hợp lệ.
- Reset hủy giao dịch và đưa output_data/output_done về 0; mỗi giao dịch mới khởi tạo metric độc lập.

## Vấn đề chưa chốt
Latency chính xác, timing cập nhật PM/ghi PMU/nạp best_state/lấy decoded bit, cách ghép output, thời điểm FSM về IDLE, enable giữ cao, tên và độ rộng tín hiệu nội bộ, tie-breaking và bit ordering tương thích testbench giảng viên, công nghệ/thư viện/PVT và điều kiện đánh giá PPA. Không biến giả định thành yêu cầu chính thức.

## Verification
Requirement: Vplan Excel riêng, directed test có check tự động, không bắt buộc SVA. Code coverage 100%: statement, branch, FSM (nếu có), condition, expression. Đề xuất đối chiếu toàn bộ 65536 word với reference model nếu khả thi. Giải mã mọi đầu vào không có nghĩa sửa đúng mọi lỗi: chọn codeword có Hamming distance nhỏ nhất theo quy tắc tie đã chốt.

## Công việc tiếp theo
Rà soát Chương 1, đọc nguồn, xác nhận các điểm mở, sau đó viết Chương 2 theo OUTLINE.md. Chương 3 nên triển khai từng module. Không tự ý sửa nội dung đã hoàn thành khi chỉ được yêu cầu đọc.

## Yêu cầu biên soạn do người dùng xác nhận ngày 29/11/2026
- Giữ nguyên dàn ý 5 chương, mục tiêu 60 trang A4 nội dung chính: Chương 1: 8; Chương 2: 12; Chương 3: 30; Chương 4: 6; Chương 5: 4 trang. Mỗi ngân sách trang đã bao gồm khoảng trắng dành cho hình và bảng; không tính bìa, mục lục và tham khảo. Thay thế quy định cũ cho phép linh hoạt chuyển số trang giữa các chương.
- Người dùng tự thiết kế và bổ sung toàn bộ hình. Không tự tạo hình, sơ đồ khối, FSM, Trellis Diagram, Timing Diagram hoặc hình minh họa tạm thời.
- Mỗi vị trí hình phải có khoảng trắng kích thước phù hợp trong PDF, không có khung bao; caption đầy đủ, label duy nhất, số thứ tự tự động, tên file dự kiến trong Figures/ và ghi chú hướng dẫn chi tiết. Giữ tham chiếu đến hình trong đoạn văn.
- Ghi chú nêu mục đích, các khối chức năng, tín hiệu vào/ra, độ rộng, hướng dữ liệu và kết nối. Timing Diagram chỉ ghi tín hiệu, sự kiện, điều kiện, mốc và quan hệ thời gian cần thể hiện; không tự giả định waveform hoặc số chu kỳ khi chưa xác định timing. Thông tin chưa xác nhận ghi TBD.
- Dùng IfFileExists hoặc macro tương đương để tự hiển thị hình khi được thêm vào Figures/; thiếu hình vẫn biên dịch bình thường và giữ khoảng trắng. Không dùng khung hay hình tạm.
- Ghi chú hiển thị phải dễ nhận biết, dễ xóa hoặc ẩn; đồng thời lưu đầy đủ nội dung, gồm tên file dự kiến, trong comment TODO của nguồn LaTeX. Không dùng ghi chú thay cho caption.
- Bảng thiếu dữ liệu phải có vị trí bổ sung và ghi chú các cột, hàng, thông tin cần trình bày; dùng TBD cho dữ liệu thiếu, không bịa số liệu. Lưu hướng dẫn bằng ghi chú và comment TODO; giữ caption/label/tham chiếu cho bảng được đánh số.
- Không đổi kiến trúc hoặc quy ước Viterbi để phù hợp hình minh họa. Tiếp tục cấu trúc LaTeX hiện tại, mỗi chương một file và biên dịch bằng XeLaTeX.
- Lần cập nhật này chỉ sửa ba file chỉ dẫn Markdown. Macro placeholder và các vị trí hình trong LaTeX chưa được chuyển sang quy cách mới; thực hiện khi được yêu cầu sửa LaTeX.

## Bản RTL được triển khai ngày 29/11/2026
Theo yêu cầu tạo code từ spec, đã thêm 7 file module Verilog-2001 trong RTL/, đúng 9 instance con và 6 port top. Testbench và script nằm ở Testbench/ và scripts/; hướng dẫn chi tiết trong RTL_README.md. Không sửa các chương LaTeX trong bước tạo RTL.

Các quyết định triển khai cụ thể hóa TBD cho bản code này, chưa phải xác nhận thay đổi chính thức của người dùng/giảng viên: BMU register ở LOAD_HD; ACS register suma/sumb ở ADD_HD và compare/select tổ hợp; top giữ 4 PM hiện hành, cập nhật cùng PMU tại WRITE_PATH; BEST_STATE nạp TBU; TRACEBACK thực hiện 8 bước; OUTPUT công bố kết quả sau cạnh thu bit cuối. Nhận word tại cạnh0, BM/ACS/PMU tại 1+3k/2+3k/3+3k, load cạnh25, traceback cạnh26..33, output/done cạnh34. Latency RTL chọn là34 khoảng clock, II nhỏ nhất35 nếu nguồn giữ enable. Đây không phải kết quả timing closure.

Dùng MSB-first, ACS ưu tiên A, TBD ưu tiên chỉ số nhỏ, chốt input tại IDLE; enable trong Busy bị bỏ qua và giữ cao khi về IDLE sẽ nhận lại. TBU ưu tiên reset > load > step. PMU chỉ reset ngoài, mỗi word ghi đè đủ8 bước. Reset: PM=(0,31,31,31), ACS candidates=31, BM/PMU/TBU/input/output/decoded/done=0, counter0, pointer7. Những lựa chọn này được ghi riêng trong RTL_README.md để đối chiếu testbench giảng viên, không tự coi các bảng TBD trong spec đã được phê duyệt.

Kiểm tra thực hiện: GowinSynthesis V1.9.11.03 Education đã phân tích/biên dịch RTL và tạo netlist; model Python register-exchange và lịch register đã kiểm tra65.536 input cùng nearest-codeword minimum. Chưa chạy testbench bằng Icarus/Questa do không có simulator trong môi trường và tải công cụ bị lỗi DNS; kiểm tra Python không thay thế mô phỏng Verilog. Chưa tuyên bố100% coverage hoặc đạt frequency/area/power đề bài. Log ở build/.
