//TO DO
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


assign in_rise = in & ~(Q_tmp); //AND tra il segnale in ingresso al FF e l'output della NOT applicato al segnale Q in uscita al FF_D
assign in_fall = ~(in) & Q_tmp;//AND tra la not del segnale in ingresso al FF e il segnale Q in uscita al FF_D


endmodule