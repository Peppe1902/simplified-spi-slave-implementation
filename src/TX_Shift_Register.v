//TO DO
module TX_Shift_Register(
    input clk,
    input rst,
    input ls, //ls=1 -> load, ls=0 -> shift
    input en,
    input [7:0] data,
    output miso    //output shift register parallelo seriale
);


reg [7:0] data_reg = 8'b0;

always @(posedge clk) begin
    if (rst) begin
        data_reg <= 0;
    end
    else if (en) begin
        if (ls == 1'b1) begin
            data_reg <= data;
        end
        else begin
            data_reg <= {data_reg[6:0], 1'b0};
        end

    end
end

assign miso = data_reg[7];
endmodule