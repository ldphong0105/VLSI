# Viterbi Decoder RTL và testbench

Bản triển khai Verilog-2001 cho K=3, R=1/2, G1=111, G2=101, hard decision, truncated word 16 bit → 8 bit. Top là `viterbi_top`, có đúng sáu port trong Requirement. Không có port busy/ready.

## File và cấu trúc

| File | Chức năng |
|---|---|
| `RTL/viterbi_top.v` | Tích hợp chín instance; input latch, symbol MUX và bốn PM hiện hành |
| `RTL/bmu.v` | Lookup Hamming, tám output 2 bit được đăng ký |
| `RTL/acs.v` | Candidate suma/sumb 5 bit được đăng ký; compare/select tổ hợp, bảo toàn INF |
| `RTL/pmu.v` | Bốn thanh ghi survivor 8 bit, dịch phải, chèn MSB |
| `RTL/tbd.v` | Minimum theo cặp, ưu tiên state index nhỏ khi hòa |
| `RTL/tbu.v` | State truy vết, đọc decision và cập nhật predecessor |
| `RTL/fsm_control.v` | FSM bảy state, chỉ số, thu decoded bit và đăng ký output/done |
| `Testbench/tb_viterbi_top.v` | Kiểm tra toàn hệ thống và reference model |
| `Testbench/tb_viterbi_units.v` | Kiểm tra riêng BMU, ACS, PMU, TBD, TBU |
| `Testbench/viterbi_reference.vh` | Encoder và model register-exchange độc lập với bộ nhớ traceback DUT |
| `scripts/run_sim.ps1` | Biên dịch/chạy hai testbench bằng Icarus trên Windows |
| `scripts/run_sim.sh` | Lệnh tương đương cho Linux |
| `scripts/run_questa.do` | Chạy hai testbench trên Questa/ModelSim |
| `scripts/verify_models.py` | Kiểm tra Python; không thay thế mô phỏng Verilog |

`RTL/files.f` liệt kê các file RTL theo đường dẫn tương đối từ gốc project. Không cần sửa đường dẫn tuyệt đối trong HDL.

## Các lựa chọn triển khai cho những mục còn TBD trong spec

Những lựa chọn dưới đây cụ thể hóa bản RTL này; chưa phải quy ước đã được giảng viên xác nhận. File LaTeX được giữ nguyên. Cần đối chiếu testbench giảng viên trước khi chốt đặc tả.

- State là `{m1,m2}`; encoder `c1=u^m1^m2`, `c2=u^m2`, next state `{u,m1}`.
- Symbol đi từ `input_data[15:14]` tới `[1:0]`; G1 là bit cao. Bit thông tin đầu nằm tại `output_data[7]`.
- ACS ưu tiên A khi hòa, survivor A=0/B=1; TBD ưu tiên state có chỉ số nhỏ nhất.
- Input chốt khi enable được lấy mẫu ở IDLE. Yêu cầu khi Busy bị bỏ qua, không được xếp hàng.
- Enable giữ cao khi về IDLE sẽ tạo giao dịch mới tại cạnh tiếp theo.
- ACS đăng ký hai candidate trong ADD_HD. Compare/select tổ hợp từ candidate; top đăng ký đồng thời bốn PM mới tại WRITE_PATH. PMU cũng ghi decision tại cạnh WRITE_PATH. Như vậy mọi ACS sử dụng cùng vector PM cũ.
- TBU ưu tiên reset, sau đó load, sau đó step. Khi không load/step thì giữ state. FSM không phát load và step cùng lúc.
- PMU chỉ xóa khi reset ngoài; mỗi word mới ghi đè đủ tám bước trước khi đọc. Không thêm port clear.
- Output giữ kết quả cũ trong Busy; done là pulse một chu kỳ. OUTPUT công bố sau cạnh thu bit cuối.
- Reset bất đồng bộ thấp: FSM IDLE, input/decoded/output/done bằng 0, counter 0, pointer 7, PM=(0,31,31,31), candidate ACS=(31,31), BM=0, P0–P3=0, TBU state=00. Các giá trị reset là lựa chọn triển khai.
- PM hữu hạn/candidate được dùng trong miền tám symbol (không vượt 16); INF=31 được bảo toàn khi cộng. Không thêm saturation cho input PM/BM ngoài miền thiết kế.

## Lịch cạnh clock

Gọi cạnh nhận enable ở IDLE là cạnh 0. Mỗi hàng dưới mô tả hành động tại cạnh, dữ liệu mới có hiệu lực sau cập nhật nonblocking.

| Cạnh | State trước cạnh | Hành động |
|---|---|---|
| 0 | IDLE | Chốt input, PM init, counter=0 |
| `1+3k`, k=0..7 | LOAD_HD | BMU chốt BM cho symbol k |
| `2+3k`, k=0..7 | ADD_HD | Bốn ACS chốt suma/sumb |
| `3+3k`, k=0..7 | WRITE_PATH | Top chốt bốn PM; PMU ghi bốn decision |
| 25 | BEST_STATE | TBU nạp state cuối; pointer=7 |
| `26+j`, j=0..7 | TRACEBACK | Thu MSB state hiện tại vào output buffer bit j; TBU cập nhật predecessor; pointer từ 7 về 0 |
| 34 | OUTPUT | Công bố kết quả, done=1; FSM về IDLE |
| 35 | IDLE | Done=0; có thể nhận word tiếp theo |

Latency **34 khoảng clock**, không đếm cả hai cạnh đầu/cuối. Nếu nguồn duy trì enable đúng giao thức, khoảng cách nhận tối thiểu **35 khoảng clock**. Đây là lịch RTL, không phải bằng chứng đạt tần số 200 MHz. Clock 5 ns trong testbench chỉ là stimulus chức năng. Chưa có STA/ASIC synthesis/layout để xác nhận frequency, area hoặc power theo đề bài.

Decoded bit là `tb_reg[1]` TRƯỚC cạnh cập nhật; predecessor là `{tb_reg[0], survivor_bit}`. Trong traceback, pointer k ghi bit `7-k` của vùng thu kết quả. Không xuất nguyên Pj làm output.

## Chạy trên Windows bằng Icarus

Cần có `iverilog.exe` và `vvp.exe`. Từ thư mục gốc Workspace:

```powershell
.\scripts\run_sim.ps1 -ToolDirectory 'C:\iverilog\bin'
```

Nếu hai chương trình đã có trong PATH:

```powershell
.\scripts\run_sim.ps1
```

Kiểm tra nhanh, bỏ vòng toàn bộ 65.536 input:

```powershell
.\scripts\run_sim.ps1 -ToolDirectory 'C:\iverilog\bin' -Quick
```

Tạo VCD thực từ mô phỏng để xem bằng waveform viewer:

```powershell
.\scripts\run_sim.ps1 -ToolDirectory 'C:\iverilog\bin' -Quick -Wave
```

VCD nằm tại `build/viterbi_top.vcd`. Không có waveform minh họa tự tạo. Không nên bật dump cho toàn bộ exhaustive nếu không cần vì file rất lớn.

Chạy trực tiếp nếu không dùng script:

```powershell
New-Item -ItemType Directory -Force build | Out-Null
iverilog -g2005 -Wall -I Testbench -s tb_viterbi_top -o build/top.vvp -c RTL/files.f Testbench/tb_viterbi_top.v
vvp build/top.vvp +QUICK
```

Testbench dùng `$finish` của Verilog; exit code simulator có thể vẫn là 0 khi báo lỗi. Script kiểm tra cả log: phải có dòng `PASS:` của đúng testbench và không có `FAIL:`.

## Linux và Questa

```bash
bash scripts/run_sim.sh +QUICK
bash scripts/run_sim.sh
vsim -c -do scripts/run_questa.do
```

Chạy Questa từ gốc project. File `.do` có kiểm tra các dòng PASS/FAIL của cả hai testbench.

## Phạm vi kiểm tra HDL được chuẩn bị

- Toàn hệ thống: ví dụ E17E → B2; các mẫu 0000/FFFF/AAAA/5555; 256 codeword sạch; các lỗi một bit trên những codeword được chọn.
- Mặc định thêm toàn bộ 65.536 input nhị phân, so output chính xác với model có cùng tie-breaking.
- Kiểm tra latency 34, done đúng một chu kỳ, output giữ trong Busy, input ngoài thay đổi sau cạnh chốt, enable trong Busy không ghi đè/queue.
- Reset bất đồng bộ ở 34 vị trí trước completion và phục hồi bằng word mới; reset khi done đang cao.
- Enable giữ cao qua ba word, nhận lại ở cạnh kế tiếp sau OUTPUT (II=35).
- Module: bảng BM, 2.916 tổ hợp PM A/B từ 0..16 hoặc INF và BM 0..2; giữ register; TBD trên 256 tổ hợp gồm 0,1,16,31; PMU đủ tám lần ghi; TBU mọi state/pointer, hold và load priority.

Reference model trong testbench giữ lịch sử bit thông tin theo register exchange, không sao chép TBU/PMU của DUT. Với word có lỗi, expected được tính từ model minimum-path; không giả định mọi lỗi một bit đều sửa về dữ liệu phát ban đầu.

Có thể kiểm tra file vector ngoài, mỗi dòng là một số HEX thuần (input 4 chữ số, expected 2 chữ số), không header/comment. Cần chuyển định dạng file giảng viên nếu khác quy ước này:

```powershell
.\scripts\run_sim.ps1 -Quick -InputFile 'Testbench/vectors/smoke_input.hex' -ExpectedFile 'Testbench/vectors/smoke_expected.hex'
```

Script chạy các kiểm tra chuẩn rồi kiểm tra thêm vector ngoài. Model không khớp expected sẽ báo lỗi quy ước, không tự đổi bit ordering hoặc tie-breaking.

## Trạng thái kiểm tra trong phiên tạo mã

- RTL đã qua phân tích/biên dịch module và tạo netlist bằng GowinSynthesis V1.9.11.03 Education; xem `build/gowin_frontend.log`. Cả hai file testbench cũng đã qua bước phân tích cú pháp với top tổng hợp vẫn là viterbi_top (`build/gowin_syntax.log`); chúng chưa được chạy mô phỏng. Đây không phải đánh giá PPA ASIC.
- Model Python độc lập và model lịch register đã kiểm tra đủ 65.536 input, minimum so với 256 codeword, lịch 34 chu kỳ, held-enable và reset-abort; xem `build/model_verification.log`. Đây KHÔNG phải mô phỏng Verilog.
- Chưa chạy Icarus/Questa trong phiên này: không tìm thấy simulator; tải công cụ bị lỗi DNS. Chưa có kết quả PASS của testbench HDL hoặc báo cáo coverage 100%.
- Có thể chạy lại kiểm tra Python bằng `python scripts/verify_models.py`. Thêm `--vectors Testbench/vectors/exhaustive` để xuất toàn bộ vector hex.
- Chưa có testbench giảng viên, chưa chốt PVT/library/PPA. Lựa chọn timing ở trên cần đồng bộ trở lại spec khi được xác nhận.
