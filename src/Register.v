//TO DO
module Register #(parameter N = 8
    )(
    input clk,
    input rst,
    input en,
    input [N-1:0] data_in,
    output [N-1:0] data_out
);


reg [N-1:0] data_reg = {N{1'b0}};

always @(posedge clk) begin
    if(rst) begin
        data_reg <= {N{1'b0}};
    end
    else begin
        if(en) begin
            data_reg <= data_in;
        end
    end
end

assign data_out = data_reg;

endmodule