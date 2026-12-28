# VGA Game – Pong 2 người (Digilent Arty A7-35T)

Đề tài học phần **Thực tập cơ sở 2** – Khoa Điện tử – Vi mạch, Học viện Kỹ thuật Mật mã.

- **Sinh viên thực hiện:** Bùi Trung Kiên (DT070228)
- **Giảng viên hướng dẫn:** ThS. Nguyễn Thanh Ngọc
- **Nền tảng phần cứng:** Digilent Arty A7-35T (`xc7a35ticsg324-1L`) + Digilent Pmod VGA
- **Công cụ & Ngôn ngữ:** AMD Vivado 2025.2, thuần phần cứng VHDL (VHDL-2008), không sử dụng IP tạo sẵn

---

## 1. Giới thiệu dự án

Hệ thống triển khai trò chơi **Pong 2 người chơi** hoàn toàn bằng phần cứng VHDL thuần, xuất hình ảnh trực tiếp ra màn hình chuẩn **VGA 640×480 @ 60 Hz** thông qua module **Digilent Pmod VGA (12-bit RGB444)**. Toàn bộ mạch chạy đồng bộ trên một miền xung nhịp duy nhất **100 MHz** kết hợp xung cho phép **Clock Enable 25 MHz**, kết xuất đồ họa 6 lớp ưu tiên trực tiếp theo tọa độ quét (không sử dụng Block RAM hay DSP48E1) và áp dụng kiến trúc **Pipeline 4 nhịp** trong khối xử lý trò chơi để tối ưu đường tới hạn.

### Điều khiển & Kết nối phần cứng

| Tín hiệu / Cổng | Chân FPGA (Arty A7-35T) | Chức năng |
| :--- | :---: | :--- |
| `clk100` | `E3` | Nguồn xung nhịp chính 100 MHz |
| `SW0` (`reset`) | `A8` | Reset trò chơi (tích cực mức cao) |
| `SW1` (`sw1`) | `C11` | Điều khiển thanh đỡ Người chơi 1 (`1`: lên, `0`: xuống) |
| `SW2` (`sw2`) | `C10` | Điều khiển thanh đỡ Người chơi 2 (`1`: lên, `0`: xuống) |
| Pmod `JB` (`vga_r[3:0]`, `vga_b[3:0]`) | `E15..J15` | Kênh màu Đỏ & Xanh dương 4-bit (đầu `J1` Pmod VGA) |
| Pmod `JC` (`vga_g[3:0]`, `hsync`, `vsync`) | `U12..V14` | Kênh màu Xanh lá 4-bit & xung đồng bộ `HS`/`VS` (đầu `J2` Pmod VGA) |

---

## 2. Kết quả tổng hợp & Tối ưu (Post-Route, Vivado 2025.2)

| Thông số | Trước tối ưu | Sau tối ưu | Ghi chú |
| :--- | :---: | :---: | :--- |
| Trạng thái Timing (`100 MHz`) | FAILED | **MET (PASS)** | 0 lỗi Setup / Hold / Pulse Width |
| Setup Slack (`WNS`) | `-1.397 ns` | **`+3.186 ns`** | Cải thiện `+4.583 ns` |
| Tần số cực đại (`Fmax`) | `87.74 MHz` | **`146.76 MHz`** | Tăng `+67.3%` (độ sâu giảm `17 → 7` mức) |
| Slice LUTs (`20,800`) | `1,363 (6.55%)` | **`320 (1.54%)`** | Giảm `76.5%` |
| `CARRY4` | `329` | **`34`** | Giảm `89.7%` |
| Slice Registers / FF (`41,600`) | `74 (0.18%)` | **`144 (0.35%)`** | Thêm thanh ghi Pipeline 4 nhịp, đồng bộ 2-FF & chốt ngõ ra |
| BRAM / DSP48E1 / MMCM | `0 / 0 / 0` | **`0 / 0 / 0`** | Không dùng bộ nhớ khối hay IP clock |
| Công suất & DRC | — | **`65 mW` / `0 DRC`** | Nhiệt độ tiếp giáp `25.3 °C`, 0 Errors / 0 Warnings |

---

## 3. Cấu trúc kho lưu trữ

```text
Pong2Player/
├── báo cáo Latex_PDF/        # Báo cáo PDF (45 trang), mã nguồn main.tex & liên kết Overleaf
├── Pong2Player.srcs/
│   ├── sources_1/new/        # vga_controller.vhd, pong_game.vhd, pong_top.vhd
│   ├── constrs_1/new/        # arty_a7.xdc (ràng buộc 18 chân I/O, clock 100 MHz, CFGBVS)
│   └── sim_1/new/            # tb_vga_controller.vhd, tb_pong_game.vhd
├── scripts/
│   └── build_project.tcl     # Script Tcl tạo lại project Vivado độc lập phiên bản
├── video thực tế/            # Video chạy thử nghiệm trên kit thật
└── Ảnh thử nghiệm/           # Ảnh thực tế, khung hình VGA giải mã & báo cáo Vivado
```

---

## 4. Hướng dẫn tạo lại Project Vivado

Mở Vivado Tcl Console (hoặc dòng lệnh tại thư mục gốc của kho lưu trữ) và chạy:

```tcl
source scripts/build_project.tcl
```

Hoặc từ terminal:

```bash
vivado -mode batch -source scripts/build_project.tcl
```

---

## 5. Demo chạy thực tế trên kit Arty A7-35T

https://github.com/user-attachments/assets/e05a54be-f1f5-49e0-be60-db8edf0e5aff
