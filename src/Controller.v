module Controller(
    input clk,
    input rst,
    input SCLK_rise,
    input SCLK_fall,
    input byte_done,
    input CS,
    output reg en_tx_reg, 
    output reg load_tx_reg, //reg -> assegnabile dentro l'always
    output reg rx_capture_en,
    output reg shift_tx_reg,
    output reg shift_rx_reg,
    output reg reset_cnt,
    output reg en_cnt
);

//Controller dello slave SPI semplice che risponde sempre con lo stesso byte

reg [2:0] state,next_state;

localparam IDLE = 3'b000;
localparam LOAD_TX = 3'b001;
localparam WAIT_SCLK_EDGES = 3'b010;
localparam SHIFT_RX = 3'b011;
localparam SHIFT_TX = 3'b100;
localparam CAPTURE_RX_REG = 3'b101;
localparam INCREMENT = 3'b110;



//la unita di controllo lavora su fronte di discesa (quella operativa su fronte di salita)
//logica sequenziale
always @(negedge clk) begin
    if(rst) 
        state <= IDLE;
    else
        state <= next_state;
end



//logica combinatoria (stato prossimo)
always @(*) begin
    
    case(state)
    
        IDLE : begin
            if(CS == 1'b0) //CS sta per chip select se è basso lo slave è abilitato
                next_state = LOAD_TX;
            else
                next_state = IDLE;
        end

        LOAD_TX : begin //stato per il caricamento dati nel registro TX dello slave 
            if(CS == 1'b1)  
                next_state = IDLE;
            else
                next_state = WAIT_SCLK_EDGES;
        end


        WAIT_SCLK_EDGES : begin //stato per l'attesa dei fronti del clock SCLK trasmesso dal master (i due segnali sono generati da un edge detector)

            if(CS == 1'b1) begin
                next_state = IDLE;
            end

            else begin
        
                if(SCLK_rise == 1'b1)  //fronte salita di SLCK
                    next_state = SHIFT_RX;
                else if(SCLK_fall == 1'b1)     //fronte di discesa di SCLK
                    next_state = SHIFT_TX;
                else
                    next_state = WAIT_SCLK_EDGES;
           end 

        end
               
        SHIFT_RX : begin //stato per lo shift del registro di ricezione (MOSI entra nel LSB)
            if(CS == 1'b1)
                next_state = IDLE;
            else
                next_state = INCREMENT;
        end

        SHIFT_TX : begin //stato per lo shift del registro di ricezione (MISO esce dal MSB)
            if(CS == 1'b1)
                next_state = IDLE;
            else
                next_state = WAIT_SCLK_EDGES;
        end
 
        INCREMENT : begin //stato per incrementare il contatore a 3 bit che traccia il numero di bit ricevuti

            if(CS == 1'b1) begin
                next_state = IDLE;
            end

            else begin
                if(byte_done == 1'b1)  //byte ricevuto
                    next_state = CAPTURE_RX_REG;
                else
                    next_state = WAIT_SCLK_EDGES;
            end

        end

        CAPTURE_RX_REG : begin //stato per catturare l'intero byte ricevuto e memorizzarlo in un altro reg
            if(CS == 1'b1) 
                next_state = IDLE;
            else
                next_state = LOAD_TX;
        end

        default : next_state = IDLE;

    endcase
end




//logica combinatoria (uscita)
always @(*) begin

    load_tx_reg = 1'b0;
    rx_capture_en = 1'b0;
    shift_tx_reg = 1'b0;
    shift_rx_reg = 1'b0;
    en_cnt = 1'b0;
    reset_cnt = 1'b0;
    en_tx_reg=1'b0;
    
    case(state)
    
        IDLE : begin
            load_tx_reg = 1'b0;
            rx_capture_en = 1'b0;
            shift_tx_reg = 1'b0;
            shift_rx_reg = 1'b0;
            en_cnt = 1'b0;
            reset_cnt = 1'b0;
            en_tx_reg=1'b0;
        end

        LOAD_TX : begin
            load_tx_reg = 1'b1; //caricamento dati nel reg TX
            rx_capture_en = 1'b0;
            shift_tx_reg = 1'b0;
            shift_rx_reg = 1'b0;
            en_cnt = 1'b0;
            reset_cnt = 1'b0;
            en_tx_reg=1'b1; //registro TX è abilitato
        end


        WAIT_SCLK_EDGES : begin
            load_tx_reg = 1'b0;
            rx_capture_en = 1'b0;
            shift_tx_reg = 1'b0;
            shift_rx_reg = 1'b0;
            en_cnt = 1'b0;
            reset_cnt = 1'b0;
            en_tx_reg=1'b0;
        end
               
        SHIFT_RX : begin
            load_tx_reg = 1'b0;
            rx_capture_en = 1'b0;
            shift_tx_reg = 1'b0;
            shift_rx_reg = 1'b1; //shift registro RX con MOSI in ingresso
            en_cnt = 1'b0;
            reset_cnt = 1'b0;
            en_tx_reg=1'b0;
        end

        SHIFT_TX : begin
            load_tx_reg = 1'b0;
            rx_capture_en = 1'b0;
            shift_tx_reg = 1'b1; //shift registro TX con MISO in output
            shift_rx_reg = 1'b0;
            en_cnt = 1'b0;
            reset_cnt = 1'b0;
            en_tx_reg=1'b1; //registro TX è abilitato
        end

        INCREMENT : begin
            load_tx_reg = 1'b0;
            rx_capture_en = 1'b0;
            shift_tx_reg = 1'b0;
            shift_rx_reg = 1'b0;
            en_cnt = 1'b1; //abilita contatore
            reset_cnt = 1'b0;
             en_tx_reg=1'b0;
        end

        CAPTURE_RX_REG : begin
            load_tx_reg = 1'b0;
            rx_capture_en = 1'b1; //cattura byte completo ricevuto
            shift_tx_reg = 1'b0;
            shift_rx_reg = 1'b0;
            en_cnt = 1'b0;
            reset_cnt = 1'b1; //resetto il contatore
            en_tx_reg=1'b0;
        end

        default : begin
            load_tx_reg = 1'b0;
            rx_capture_en = 1'b0;
            shift_tx_reg = 1'b0;
            shift_rx_reg = 1'b0;
            en_cnt = 1'b0;
            reset_cnt = 1'b0;
            en_tx_reg=1'b0;
        end
    endcase
end

endmodule

