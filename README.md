# ĐỀ TÀI 22: TÁCH KHÓA PHIÊN BẰNG HKDF

## 1. Thông tin đồ án

**Khoa Công nghệ Thông tin – Trường Đại học Công Thương TP. Hồ Chí Minh (HUIT)**

| Thông tin | Nội dung |
| --- | --- |
| Môn học | Mật mã học |
| Giảng viên hướng dẫn | **TS. Vũ Đức Thịnh** |
| Lớp học phần | `15DHBM01` |
| Nhóm thực hiện | **Nhóm 61** |
| Ngày nộp bài | **16/12/2026** |

[Báo cáo Word](BaoCao/BaoCao_DeTai22.docx) · [Báo cáo PDF](BaoCao/BaoCao_DeTai22.pdf) · [Slide thuyết trình](ThuyetTrinh/ThuyetTrinh_DeTai22.pptx)

## 2. Thành viên và phân công công việc

| Thành viên | MSSV | Phân công |
| --- | --- | --- |
| **Phan Văn Vinh** · Nhóm trưởng | 2033240376 | Quản lý dự án, tổng hợp báo cáo, hiện thực ECDH P-256 và `hkdf_extract()`. Kiểm thử TC01, TC02, TC09, TC10 và đo kịch bản D. |
| **Lê Minh Khôi** | 2033240160 | Chuẩn hóa chuỗi `Context info`, hiện thực `hkdf_expand()` và `K_export`. Kiểm thử TC03, TC04, TC06, TC08, TC13, TC14 và đo các kịch bản A, B. |
| **Nguyễn Thanh Đăng Khoa** | 2033240151 | Xây dựng `SecureSession` và hai kênh Control, Data dùng AES-256-GCM. Kiểm thử TC05, TC07, TC11, mô phỏng tình huống 1–2 và đo kịch bản C. |
| **Đỗ Đặng Hiếu Trung** | 2033240357 | Xây dựng kênh Audit dùng HMAC-SHA-256, `zeroize_memory()` và `terminate_session()`. Kiểm thử TC12, TC15, mô phỏng tình huống 3 và đo kịch bản E. |
| **Lương Gia Huy** | 2033240125 | Xây dựng `benchmark_harness.py`, `plot_benchmarks.py` và menu `main.py`. Tích hợp 15 ca kiểm thử, tổng hợp thống kê và xuất biểu đồ 300 DPI. |

## 3. Kiến trúc và điểm nổi bật kỹ thuật

**Thỏa thuận và dẫn xuất khóa.** Client và Server dùng ECDH trên đường cong NIST P-256 để tính cùng bí mật chung Z. Theo [RFC 5869](https://www.rfc-editor.org/rfc/rfc5869.html), pha Extract dùng HMAC-SHA-256 với salt để thu khóa giả ngẫu nhiên PRK từ đầu vào có thể có phân bố thiên lệch. Pha Expand dùng PRK và ngữ cảnh để dẫn xuất khóa cho từng chức năng. [Mã lõi mật mã](ChuongTrinh/01_SourceCode/crypto_engine.py)

**Phân tách miền.** Hàm `build_info_string()` mã hóa các trường theo khuôn dạng dưới đây. Thay đổi kênh, nhãn, mã khóa hoặc độ dài làm thay đổi ngữ cảnh dẫn xuất.

~~~text
HUIT-SEC-V1 || plane || label || key_id || length
~~~

| Khóa phiên | Mục đích | Độ dài |
| --- | --- | --- |
| `K_control` | Bảo vệ lệnh điều khiển | 32 B |
| `K_send` | Bảo vệ dữ liệu chiều Client → Server | 32 B |
| `K_recv` | Bảo vệ dữ liệu chiều Server → Client | 32 B |
| `K_audit` | Xác thực bản ghi kiểm toán | 32 B |
| `K_export` | Vật liệu khóa dành cho xuất khóa | 12 B |

**Ba kênh và Fail-Closed.** Control và Data dùng AES-256-GCM với AAD để xác thực ngữ cảnh gói tin. Data dùng khóa riêng cho mỗi chiều và kiểm tra số thứ tự. Audit dùng HMAC-SHA-256 để xác thực nhật ký. Vòng đời thiết kế là `INIT → ACTIVE → TERMINATED`. Lớp phiên theo dõi trạng thái qua `is_active`. Chương trình từ chối khi xác thực thất bại. Ở các kịch bản ngắt phiên, `terminate_session()` gọi `zeroize_memory()` để ghi `0x00` vào các vùng đệm khóa `bytearray` mà phiên quản lý. [Mã quản lý phiên](ChuongTrinh/01_SourceCode/session_manager.py) · [Mã mô phỏng](ChuongTrinh/01_SourceCode/simulation_runner.py)

## 4. Cấu trúc thư mục dự án

~~~text
MMH_DeTai22/
├── README.md                               # Tài liệu giới thiệu và hướng dẫn chạy
├── BaoCao/
│   ├── BaoCao_DeTai22.docx                  # Báo cáo Word
│   └── BaoCao_DeTai22.pdf                   # Bản PDF của báo cáo
├── ChuongTrinh/
│   ├── Chay_Chuong_Trinh.bat                 # Mở menu trên Windows
│   ├── 01_SourceCode/
│   │   ├── crypto_engine.py                # ECDH, HKDF và dẫn xuất khóa theo ngữ cảnh
│   │   ├── session_manager.py              # Kênh bảo mật, trạng thái phiên và ghi đè khóa
│   │   ├── simulation_runner.py            # Luồng chuẩn và ba kịch bản kiểm tra an toàn
│   │   ├── test_suite.py                   # Bộ 15 ca kiểm thử tự động
│   │   ├── benchmark_harness.py            # Đo và tổng hợp hiệu năng theo kịch bản A–E
│   │   ├── plot_benchmarks.py              # Tạo biểu đồ từ dữ liệu đo
│   │   └── requirements.txt                # Danh sách thư viện Python
│   ├── 02_Program/
│   │   ├── main.py                         # Menu dòng lệnh
│   │   ├── run_simulation.bat               # Chạy mô phỏng
│   │   ├── run_all_tests.bat                # Chạy bộ kiểm thử
│   │   └── run_benchmarks.bat               # Chạy đo hiệu năng
│   ├── 03_TestData/
│   │   └── rfc5869_test_vectors.json       # Dữ liệu đối chiếu với RFC 5869
│   └── 04_ExperimentalResults/
│       ├── benchmark_results.csv           # Số đo thô của các chỉ tiêu
│       ├── statistics_summary.csv          # Thống kê tóm tắt theo chỉ tiêu
│       ├── scenario_d_raw.csv              # Số đo thô cho kịch bản Salt
│       ├── ket_qua_benchmark.txt           # Nhật ký kết quả đo
│       └── charts/
│           ├── fig1_hkdf_latency_boxplot.png              # Phân bố độ trễ HKDF
│           ├── fig2_handshake_and_domain_sep_barchart.png  # Bắt tay và chi phí tách miền
│           └── fig3_aead_session_throughput.png           # Thông lượng và độ trễ AES-GCM
└── ThuyetTrinh/
    └── ThuyetTrinh_DeTai22.pptx             # Slide bảo vệ đồ án
~~~

## 5. Cài đặt và chạy chương trình

### Cách 1 · Khởi chạy nhanh trên Windows

Nhấp đúp [Chay_Chuong_Trinh.bat](ChuongTrinh/Chay_Chuong_Trinh.bat). Tệp tự chuyển đến thư mục `ChuongTrinh` và dùng Python trong `venv` nếu môi trường đã có. Nếu chưa có môi trường hoặc thiếu thư viện, thực hiện Cách 2.

### Cách 2 · Chạy qua dòng lệnh

Trong **Git Bash trên Windows**, chạy từ thư mục chứa README. Dự án hiện dùng Python 3.12.

~~~bash
cd ChuongTrinh
python -m venv venv
source venv/Scripts/activate
python -m pip install -r 01_SourceCode/requirements.txt
python 02_Program/main.py
~~~

Các lệnh tương đương trong **PowerShell**:

~~~powershell
Set-Location 'Z:\MMH\MMH_DeTai22\ChuongTrinh'
python -m venv venv
.\venv\Scripts\Activate.ps1
python -m pip install -r 01_SourceCode\requirements.txt
python 02_Program\main.py
~~~

| Phím | Chức năng |
| :---: | --- |
| `1` | Chạy Happy Path và quan sát một phiên Client–Server trên ba kênh. |
| `2` | Chạy ba mô phỏng kiểm tra việc từ chối lưu lượng hoặc nhật ký sai và xử lý hậu đóng phiên. |
| `3` | Chạy 15 ca kiểm thử tự động. |
| `4` | Đo năm kịch bản A–E và xuất CSV. |
| `5` | Tạo biểu đồ 300 DPI từ dữ liệu đo. |

Nhập `0` để thoát menu. Chức năng `4` và `5` có thể cập nhật các tệp CSV và biểu đồ trong `04_ExperimentalResults/`.

## 6. Kết quả kiểm thử và thực nghiệm

**Kiểm thử tự động.** Lượt minh họa trong báo cáo đạt **15/15 ca (`PASS 100%`) trong `0,006 s`**. Bộ kiểm thử đối chiếu PRK và OKM với vector RFC 5869 được đưa vào ca kiểm thử, đồng thời kiểm tra giới hạn đầu vào, phân tách miền, từ chối bản mã sai và ghi đè vùng đệm khóa. [Mã kiểm thử](ChuongTrinh/01_SourceCode/test_suite.py) · [Báo cáo, Chương 5](BaoCao/BaoCao_DeTai22.pdf)

**Hiệu năng.** Kết quả thực nghiệm ghi nhận trong báo cáo và biểu đồ.

| Chỉ tiêu | Kết quả thực nghiệm |
| --- | ---: |
| Bắt tay toàn trình | 92,5 µs · ECDH 73,4%, HKDF 26,6% |
| HKDF-Expand (L = 8.160 B) | ~180 µs |
| Thông lượng AES-256-GCM (gói 64 KB) | 3.504,4 MB/s |
| Multi-Expand (5 miền) | 20,27 µs |
| Single-Shot (160 B) | 6,30 µs |
| Chênh lệch Multi-Expand − Single-Shot | 13,97 µs |
| Ghi đè 5 vùng đệm khóa (Zeroize RAM) | 4,57 µs |

*Lưu ý: Các chỉ số độ trễ mức micro-giây có thể dao động nhẹ tùy theo tải CPU khi chạy lại chức năng đo hiệu năng (phím 4).*

[Báo cáo PDF](BaoCao/BaoCao_DeTai22.pdf) · [CSV số đo thô](ChuongTrinh/04_ExperimentalResults/benchmark_results.csv) · [CSV thống kê](ChuongTrinh/04_ExperimentalResults/statistics_summary.csv)
