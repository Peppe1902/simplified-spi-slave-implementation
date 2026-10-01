
# Simplified SPI Slave Implementation on low-cost FPGA board
## Hardware

- **FPGA board:** Sipeed Tang Primer 25K (Gowin GW5A-LV25MG121)
- **SPI master:** Luckfox Pico Max (Rockchip RV1106)
- **Toolchain:** Gowin_V1.9.11.03 Education (64-bit)


## Tools & Technologies

- **HDL:** Verilog
- **Synthesis & P&R:** Gowin EDA V1.9.11.03 Education (64-bit)
- **Simulation:** Icarus Verilog
- **Waveform viewer:** GTKWave

### Sottosezione

The project consist of a simplified SPI Slave implementation on low-cost Tang Primer 25K FPGA board. The implementation was previously simulated using ICARUS Verilog on WSL2 and the communication was subsequently tested using Luckfox Pico Max as SPI Master.



<img width="1004" height="713" alt="image" src="https://github.com/user-attachments/assets/c423682b-8c2b-4627-a513-78966bb6b598" />

The designed SPI slave controller always  returns the value 0x37 and doesn’t support FIFO. 
