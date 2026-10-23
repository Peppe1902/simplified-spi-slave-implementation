`timescale 1ns/1ps

module tb_Top_Module;

reg clk;
reg rst;
reg CS;
reg sclk;
reg mosi;

wire miso;
wire [7:0] y;

Top_Module dut(
    .clk(clk),
    .rst(rst),
    .CS(CS),
    .sclk(sclk),
    .mosi(mosi),
    .miso(miso),
    .y(y)
);

initial clk = 0;
always #10 clk = ~clk;

reg [7:0] rx_master;
integer i;

initial begin
    rst = 1;
    CS = 1;
    sclk = 0;
    mosi = 0;
    rx_master = 0;

    #200;
    rst = 0;

    #200;

    CS = 0;

    #100;

    for(i = 7; i >= 0; i = i - 1) begin

        mosi = (i==7) ? 1 :
               (i==6) ? 0 :
               (i==5) ? 1 :
               (i==4) ? 0 :
               (i==3) ? 0 :
               (i==2) ? 1 :
               (i==1) ? 0 :
                        1;

        #80;
        sclk = 1;

        #20;
        rx_master[i] = miso;

        #60;
        sclk = 0;

    end

    #200;

    CS = 1;

    #300;

    $display("Slave RX (y) = %h", y);
    $display("Master RX    = %h", rx_master);
    $display("MISO final   = %b", miso);

    if(rx_master == 8'h37)
        $display("OK: master ha ricevuto 0x37");
    else
        $display("ERROR: master NON ha ricevuto 0x37");

    $finish;
end

initial begin
    $dumpfile("spi.vcd");
    $dumpvars(0, tb_Top_Module);
end

endmodule
