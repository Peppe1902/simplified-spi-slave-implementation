module Synchronizer( //sono due Flip Flop in cascata alla fine
    input clk,
    input rst,
    input I,
    output I_sync
);


wire sig_ffd_1_2;

Register #(.N(1)) FF_D_1 (
    .clk(clk),
    .rst(rst),
    .en(1'b1),
    .data_in(I),
    .data_out(sig_ffd_1_2)
);

Register #(.N(1)) FF_D_2 (
    .clk(clk),
    .rst(rst),
    .en(1'b1),
    .data_in(sig_ffd_1_2),
    .data_out(I_sync)
);


endmodule


/*
NOTE
SCLK, MOSI e CS_n arrivano dal Luckfox in modo asincrono rispetto al clock della FPGA: 
possono cambiare valore esattamente sul fronte di clock, causando metastabilità nel flip-flop che li campiona (uscita indeterminata, né 0 né 1).
Campiona il segnale esterno asincrono. Può andare in metastabilità se il segnale cambia troppo vicino al fronte di clock, ma la metastabilità si risolve spontaneamente in un tempo molto inferiore a un periodo di clock.
Ruolo del secondo FF
Aspetta un intero periodo di clock prima di campionare l'uscita del primo FF. In questo tempo il primo FF si è già risolto, 
quindi il secondo campiona un valore definito (0 o 1) e lo passa alla logica interna in modo sicuro.
*/