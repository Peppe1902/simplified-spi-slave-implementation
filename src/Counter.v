//TO DO
module Counter( //contatore a 3 bit (MOD 8)
    input clk,
    input rst,
    input clear,
    input en,
    output reg count_done,
    output reg [2:0] cnt
);


always @(posedge clk) begin
    if(rst) begin
        cnt <= 3'b0;
        count_done <= 1'b0;
    end
    else begin
        if(clear) begin
            cnt <= 3'b0;
            count_done <= 1'b0;
        end
        else if(en) begin
           
            if(cnt < 8-1) begin
                cnt <= cnt + 1'b1;
                count_done <= 1'b0;
            end
            else begin
                cnt <= 3'b0;
                count_done <= 1'b1;
            end
        end
        else begin
            count_done <= 1'b0; 
        end
    end
end


endmodule