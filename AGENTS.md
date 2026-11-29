# AGENTS.md — Chỉ dẫn cho Codex

## Mục tiêu
Hoàn thiện Viterbi Decoder Design Specification khoảng 60 trang A4 nội dung chính, bằng LaTeX, phục vụ môn VLSI. Đây là đặc tả phần cứng mức RTL, đủ chi tiết để triển khai RTL và kiểm chứng, không phải báo cáo lý thuyết đơn thuần.

## Nguồn và thứ tự ưu tiên
Đọc PROJECT_CONTEXT.md, OUTLINE.md, Requirement PDF, vlsi.docx, ảnh mục lục tham khảo và các file LaTeX hiện có. Tìm trong Documents/ và Specification/ hoặc vị trí thực tế trong workspace; không giả định tên thư mục tuyệt đối. Ưu tiên yêu cầu chính thức, quyết định người dùng xác nhận, ngữ cảnh dự án, bản thiết kế hiện tại, rồi kiến thức bổ sung. Nếu mâu thuẫn, nêu rõ và không tự ý thay kiến trúc. Nếu thiếu tài liệu, báo rõ.

## Văn phong và nội dung
- Viết tiếng Việt học thuật, giữ thuật ngữ chuyên ngành tiếng Anh. Không emoji, không hội thoại, không lặp ý để tăng số trang.
- Tập trung vào logic phần cứng, thanh ghi, tín hiệu, phương trình, reset, enable, điều kiện biên và timing từng chu kỳ.
- Phân biệt yêu cầu bắt buộc, kiến trúc hiện tại và quy ước đề xuất chưa xác nhận.
- Không bịa kết quả mô phỏng, synthesis, timing, layout, PPA hay tài liệu tham khảo.
- Tuân thủ quy cách hình và bảng dưới đây; không tự tạo hình hoặc bịa dữ liệu còn thiếu.

## Dung lượng báo cáo
Giữ nguyên dàn ý 5 chương và mục tiêu 60 trang A4 nội dung chính: Chương 1: 8 trang; Chương 2: 12 trang; Chương 3: 30 trang; Chương 4: 6 trang; Chương 5: 4 trang. Số trang mỗi chương bao gồm cả khoảng trắng dành cho hình vẽ và bảng biểu; không tính bìa, mục lục và tài liệu tham khảo. Không tự chuyển ngân sách trang giữa các chương. Không lặp ý hoặc tự thay đổi kiến trúc để đạt dung lượng.

## Hình vẽ và bảng biểu
1. Người dùng tự thiết kế và bổ sung toàn bộ hình. Không tự tạo hình vẽ, sơ đồ khối, sơ đồ FSM, Trellis Diagram, Timing Diagram hoặc hình minh họa tạm thời.
2. Tại mỗi vị trí cần hình, chừa khoảng trắng có kích thước phù hợp trong PDF, không vẽ khung bao quanh. Ghi rõ kích thước khoảng trắng trong khai báo LaTeX để điều chỉnh bố cục theo ngân sách trang.
3. Mỗi hình phải có caption đầy đủ, label duy nhất, số thứ tự tự động, tên file dự kiến trong Figures/ và ghi chú chi tiết hướng dẫn vẽ. Đặt label sau caption; giữ tham chiếu đến hình trong đoạn văn bằng label/ref.
4. Ghi chú phải nêu mục đích hình; các khối chức năng; tín hiệu vào/ra và độ rộng; hướng truyền dữ liệu; kết nối giữa các thành phần. Nội dung chưa xác nhận ghi TBD, không tự chốt thông số.
5. Với Timing Diagram, chỉ mô tả tín hiệu, sự kiện, điều kiện, mốc thời gian và quan hệ thời gian cần thể hiện. Không tự giả định waveform, latency hoặc số chu kỳ khi timing thiết kế chưa được xác định chính xác.
6. Dùng IfFileExists hoặc macro LaTeX tương đương: tự hiển thị hình khi người dùng thêm đúng file vào Figures/; khi thiếu file, giữ khoảng trắng và vẫn biên dịch bình thường. Không dùng fbox hoặc hình tạm thay cho khoảng trắng.
7. Ghi chú hướng dẫn phải dễ nhận biết trong PDF, chẳng hạn tiền tố “TODO — Hướng dẫn bổ sung hình”, và dễ xóa hoặc ẩn khi hoàn thiện. Đồng thời lưu toàn bộ nội dung hướng dẫn dưới dạng comment TODO trong mã nguồn LaTeX. Tên file dự kiến phải có trong ghi chú và comment TODO; ghi chú không thay thế caption.
8. Với bảng chưa đủ dữ liệu, chừa vị trí bổ sung và ghi chú các cột, hàng hoặc thông tin cần trình bày; dữ liệu thiếu ghi TBD. Không tự bịa dữ liệu. Dùng ghi chú dễ nhận biết và comment TODO tương tự hình; giữ caption, label và tham chiếu khi bảng được đánh số.
9. Không thay đổi kiến trúc Viterbi, giao diện hoặc quy ước thiết kế chỉ để phù hợp với hình minh họa.

## LaTeX
- Giữ định dạng main.tex hiện tại, dùng XeLaTeX, mỗi chương một file .tex riêng, không thêm preamble vào file chương.
- Đánh số tự động; dùng label/ref, môi trường toán học và escape ký tự đặc biệt trong tên tín hiệu.
- Giữ cấu trúc project hiện có và nội dung các chương đã hoàn thành, trừ khi được yêu cầu sửa.
- Giữ 5 chương theo OUTLINE.md và phân bổ 8/12/30/6/4 trang đã xác nhận, bao gồm vị trí hình và bảng; Chương 3 là trọng tâm.

## Quy trình làm việc
1. Đọc nguồn và các phần liên quan trước khi viết.
2. Kiểm tra tính nhất quán với kiến trúc, giao diện và các chương trước.
3. Sửa trực tiếp file .tex tương ứng khi được yêu cầu, không chỉ trả code trong chat. Kích hoạt chương trong main.tex nếu cần.
4. Biên dịch nếu môi trường hỗ trợ: `latexmk -xelatex -interaction=nonstopmode -halt-on-error main.tex` (hoặc xelatex đủ số lần) tại thư mục chứa main.tex.
5. Kiểm tra lỗi, tham chiếu, mục lục, bảng và công thức. Không khẳng định đã biên dịch nếu chưa thực hiện.
6. Báo các file đã sửa, các giả định và vấn đề còn mở. Cập nhật PROJECT_CONTEXT.md khi người dùng xác nhận thay đổi kỹ thuật.

Mỗi module Chương 3: tổng quan, block diagram, I/O table, tín hiệu/thanh ghi nội bộ, logic và phương trình, reset/enable, timing diagram, corner cases. Mô tả rõ lấy mẫu, xử lý, cập nhật và truyền kết quả tại chu kỳ nào.

Không đổi tên, hướng, độ rộng các port top-level. Verification Plan Excel là tài liệu riêng.
