
# Simplified SPI Slave Implementation on low-cost FPGA board

The project consistìs of a simplified SPI Slave implementation on low-cost Tang Primer 25K FPGA board. The communication was tested using Luckfox Pico Max as SPI Master. The designed SPI slave controller always returns the value 0x37 and doesn’t support FIFO. The controller implements **SPI mode 0** where `MOSI` is sampled on the rising edge of `SCLK`, while `MISO` is updated on the falling edge.

## Hardware

- **FPGA board:** Sipeed Tang Primer 25K (Gowin GW5A-LV25MG121)
- **SPI master:** Luckfox Pico Max (Rockchip RV1106)

## Tools & Technologies

- **HDL:** Verilog
- **Synthesis & P&R:** Gowin EDA V1.9.11.03 Education (64-bit)

## Design Scheme

The design is implemented using an operational unit and a control unit: 
- the datapath operates synchronously on rising edge clock while the FSM operates on falling edge clock 
- this separation allows the control unit to sample the flags on half cycle and issue updated commands on the next rising edge, without adding extra states to the FSM and using pre-calculated commands.
  
The fundamental blocks of the datapath are listed below: 
- `SCLK`, `MOSI` and `CS_n` synchronizers:  they are responsible for converting the asynchronous signals `SCLK`, `MOSI` and `CS_n` into signals synchronous to the FPGA clock (named `SCLK_sync`, `MOSI_sync` and `CS_n_sync`). 
- **Edge Detector** : is responsible for detecting the two edges of `SCLK_sync` signal
- **RX_Shift_Reg**:  collects the incoming bits from `MOSI_sync`. On each rising edge of `SCLK_sync` signal the control unit asserts `shift_rx_reg` which shifts the register and inserts the new bit into the LSB. Once all the bits has been shifted, the `rx_capture_en` captures the complete byte into `REG`. 
- **TX_Shift_Reg**: holds the byte to be sent back to the master. The constant `0x37` is loaded in parallel when `load_tx_reg` is asserted and after a fallig edge of `SCLK_sync` the control unit asserts `shift_tx_reg` which shifts the register and allows the next bit to appear on `MISO` from the MSB side.
- **Register**: by the time the master has sent all the data bits, the slave will have stored them here. The complete data master will be available on this register.

<p align="center">
  <img width="800" src="https://github.com/user-attachments/assets/c423682b-8c2b-4627-a513-78966bb6b598" />
</p>

## Controller FSM


<p align="center">
  <img width="800" alt="SPI slave FSM" src="https://github.com/user-attachments/assets/80331c29-6729-41dc-89cc-baa6506eb1c3" />
</p>


The meaning of the FSM states are reported below:
- `IDLE`: The controller remains here until `CS_n` is asserted. `RST` signal (which is not shown in the image) brings the FSM here as well.
- `LOAD_TX`: After `CS_n` becomes 0 the FSM goes into this state, where `load_tx_reg` is
asserted. This allows the constant `0x37` to be loaded into **TX_Shift_Reg**.
- `WAIT_SCLK_EDGES`:  the FSM waits for the edge detector to assert `SCLK_rise` or `SCLK_fall`. 
- `SHIFT_RX`: reached on a rising edge of `SCLK`. `shift_rx_reg` is asserted, so the bit on `MOSI_sync` is shifted into the LSB of **RX_Shift_Reg**.
- `INCREMENT`: always follows `SHIFT_RX`. `en_cnt` is asserted to increment the 3-bit counter that tracks how many bits have been received.
- `SHIFT_TX`: reached on a falling edge of `SCLK`. `shift_tx_reg` and `en_tx_reg` are asserted, shifting `TX_Shift_Reg` so that the next bit is presented on
  `MISO` from the MSB side.
- `CAPTURE_RX_REG`: the FSM enters this state when `byte_done` is asserted, i.e. after the eighth bit. `rx_capture_en` latches the complete byte into `REG` and `reset_cnt` clears the counter. The FSM then returns to `LOAD_TX`, ready for the next byte.
  

> **Note:** for readability, two conventions are assumed and are not drawn in the diagram:
> - from **any** state, `CS_n = 1` returns the FSM to `IDLE`;
> - any signal not listed in a state is assumed to be `0`.


# Setup 

Create an empty project on Gowin IDE, selecting Tang Primer 25k as target FPGA board. 
- Right-click on the project tree and select **New File -> Verilog File**. This will create a folder called `Verilog Files` where you can add the files from `src` directory except the two files with extension `.sdc` and `cst`.
- Right-click on the project tree and select **New File → Physical Constraints File**. Copy the contents of `Top_Module.cst` into the newly created file.
- Right-click on the project tree and select **New File → Timing Constraints File**. Copy the contents of `Top_Module.sdc ` into the newly created file.


<img width="1000" alt="image" src="https://github.com/user-attachments/assets/31bdadf2-a1b0-4955-9db5-11fc2a912c03" />


Open the **Process** tab and launch **Synthesize** and **Implementation** to generate bitstream. Then click on **Programmer** to load generated bitstream onto the board:


<img width="715" height="580" alt="image" src="https://github.com/user-attachments/assets/9e31c639-38a6-43e1-99c5-9882bb6cb1c4" />


## Communication testing

### FPGA side
<img width="1004" height="753" alt="image" src="https://github.com/user-attachments/assets/f73c2997-212d-4cad-8008-0330be7deb62" />

The eight leds of PMOD shows the value received from SPI master on Luckfox Pico Max board (`0xA5 = 1010_0101`)

### Luckfox Pico Max side

The `spidev` interface is used to allow Luckfox Pico Max, acting as a master, to send data to FPGA board. 

<img width="500" alt="image" src="https://github.com/user-attachments/assets/fb1e18fa-4bad-4c21-ba6c-862a0392bf5c" />

> [!IMPORTANT]
> The master clock frequency must be much lower than the FPGA clock frequency.
> In this setup the SPI `SCLK` frequency is set to `1 MHz`, while the FPGA board
> operates at `50 MHz`.

