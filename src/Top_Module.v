module Top_Module(
    input clk,
    input rst,
    input CS,
    input sclk,
    input mosi,
    output miso,
    output [7:0] y //uscita locale all'FPGA
);


wire sclk_sync;
wire mosi_sync;
wire CS_sync;
wire [7:0] led;

wire [7:0] data_rx_reg;
wire shift_rx_reg;
wire rx_capture_en;

wire reset_cnt;
wire en_cnt;
wire [2:0] cnt_tmp;
wire byte_done;


wire SCLK_rise;
wire SCLK_fall;

wire en_tx_reg;
wire shift_tx_reg;
wire load_tx_reg;

wire ls;


assign y = ~led;

//cosi ci riconduciamo al segnale ls=0 -> shift, ls=1 load
assign ls = load_tx_reg & ~(shift_tx_reg);

Synchronizer synchronizer_sclk( //sono due Flip Flop in cascata alla fine
    .clk(clk),
    .rst(rst),
    .I(sclk),
    .I_sync(sclk_sync)
);

Synchronizer synchronizer_mosi( //sono due Flip Flop in cascata alla fine
    .clk(clk),
    .rst(rst),
    .I(mosi),
    .I_sync(mosi_sync)
);

Synchronizer synchronizer_cs( //sono due Flip Flop in cascata alla fine
    .clk(clk),
    .rst(rst),
    .I(CS),
    .I_sync(CS_sync)
);


Edge_Detector edge_detector(
    .clk(clk),  
    .rst(rst),
    .in(sclk_sync),
    .in_rise(SCLK_rise),
    .in_fall(SCLK_fall)
);


RX_Shift_Register RX_Shift_Reg(
    .clk(clk),
    .rst(rst),
    .mosi(mosi_sync),
    .shift(shift_rx_reg),
    .data(data_rx_reg)
);



TX_Shift_Register TX_Shift_Reg(
    .clk(clk),
    .rst(rst),
    .ls(ls), //ls=1 -> load, ls=0 -> shift
    .en(en_tx_reg),
    .data(8'h37),      // 0x37 = 55 decimale
    .miso(miso) //output shift register parallelo seriale
);


Register  #(.N(8))
    Reg(
    .clk(clk),
    .rst(rst),
    .en(rx_capture_en),
    .data_in(data_rx_reg),
    .data_out(led)
);


Counter counter( //contatore a 3 bit (MOD 8)
    .clk(clk),
    .rst(rst),
    .clear(reset_cnt),
    .en(en_cnt),
    .count_done(byte_done),
    .cnt(cnt_tmp)
);


Controller UC(
    .clk(clk),
    .rst(rst),
    .SCLK_rise(SCLK_rise),
    .SCLK_fall(SCLK_fall),
    .byte_done(byte_done),
    .CS(CS_sync),
    .en_tx_reg(en_tx_reg),
    .load_tx_reg(load_tx_reg), 
    .rx_capture_en(rx_capture_en),
    .shift_tx_reg(shift_tx_reg),
    .shift_rx_reg(shift_rx_reg),
    .reset_cnt(reset_cnt),
    .en_cnt(en_cnt)
);


endmodule