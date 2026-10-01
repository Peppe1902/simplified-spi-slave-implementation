//TO DO
module RX_Shift_Register(
    input clk,
    input rst,
    input mosi,
    input shift,
    output wire [7:0] data
);


reg [7:0] data_reg = 8'b0;

always @(posedge clk) begin
    if(rst) begin
        data_reg <= 8'b0;
    end 
    else begin
        if(shift) begin
            data_reg <= {data_reg[6:0],mosi};
          end
     end
end

assign data = data_reg;

endmodule
