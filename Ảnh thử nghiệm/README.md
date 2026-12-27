# Ảnh thử nghiệm và kết quả Vivado

## 1. Hình ảnh chạy thực tế trên kit Arty A7-35T + Pmod VGA

| Đang thi đấu (tỷ số 3 – 2) | Kết thúc trận đấu (5 – 2, P1 WIN) |
| :---: | :---: |
| ![Đang chơi thực tế](./real_playing.png) | ![P1 WIN thực tế](./real_win.png) |

## 2. Khung hình VGA 640×480 giải mã từ mô phỏng `xsim`

| Khởi động (`0 - 0`) | Đang chơi (`SW1=1, SW2=0`) | P1 thắng (`5 - 2`) |
| :---: | :---: | :---: |
| ![Start](./vga_frame1_start.png) | ![Playing](./vga_frame2_playing.png) | ![P1 Win](./vga_frame3_p1win.png) |

## 3. Dạng sóng mô phỏng, RTL Schematic và báo cáo Vivado 2025.2

- **RTL Schematic (Elaborated Design):**
  ![RTL Schematic](./vivado_schematic.png)
- **Behavioral Simulation – `vga_controller`:**
  ![VGA Waveform](./sim_vga_wave.png)
- **Behavioral Simulation – `pong_game` (Pipeline 4 nhịp):**
  ![Game Waveform](./sim_game_wave.png)
- **Post-Route Timing Summary (`WNS = +3.186 ns`, `Fmax = 146.76 MHz`):**
  ![Timing Summary](./vivado_timing.png)
- **Utilization Hierarchy (`320 LUTs / 1.54%`, `144 FF / 0.35%`):**
  ![Utilization](./vivado_utilization.png)
