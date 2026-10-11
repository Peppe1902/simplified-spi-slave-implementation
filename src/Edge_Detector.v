module Edge_Detector(
    input clk,  
    input rst,
    input in,
    output in_rise,
    output in_fall
);



wire Q_tmp;



Flip_Flop_D FF_D(
    .clk(clk),
    .rst(rst),
    .D(in),
    .Q(Q_tmp)
);


 assign in_rise = in & ~(Q_tmp);  // AND between the input signal of FF_D and the NOT applied to the Q signal, the FF_D output
assign in_fall = ~(in) & Q_tmp; // AND between the NOT applied to the FF_D input and the Q signal, the FF_D output


endmodule
