`timescale 1ns / 1ps

module puf_controller #(
    parameter COUNT_CYCLES = 16'd255 
)(
    input  wire clk,
    input  wire reset,
    input  wire start_puf,       
    
    input  wire [15:0] count_a,
    input  wire [15:0] count_b,
    
    output reg en,
    output reg start_count,
    output reg clr_counters,
    output reg [6:0] chall_a,
    output reg [6:0] chall_b,
    output reg puf_bit_voted,    
    output reg shift_enable,     
    output reg puf_done          
);

    // =========================================================================
    // XILINX 7-SERIES DEVICE DNA (Globally unique silicon serial number per board)
    // =========================================================================
    wire [56:0] dna_data;
    DNA_PORT #(
        .SIM_DNA_VALUE(57'h0)
    ) u_dna_inst (
        .DOUT(dna_data),
        .DIN(1'b0),
        .READ(1'b1),
        .CLK(clk)
    );

    // Extract lower bits of the unique DNA to act as an automatic board-specific offset
    wire [6:0] board_dna_offset = dna_data[6:0];

    localparam IDLE         = 3'd0;
    localparam SETUP_CHALL  = 3'd1;
    localparam SPIN_UP      = 3'd2;
    localparam COUNTING     = 3'd3;
    localparam EVALUATE     = 3'd4;
    localparam SAVE_BIT     = 3'd5;
    localparam CHECK_DONE   = 3'd6;

    reg [2:0] state, next_state;
    reg [15:0] timer;
    reg [7:0] bit_count;          
    reg [3:0] sample_counter;     
    reg [3:0] vote_ones_count;    

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            state           <= IDLE;
            timer           <= 16'd0;
            bit_count       <= 8'd0;
            sample_counter  <= 4'd0;
            vote_ones_count <= 4'd0;
            puf_bit_voted   <= 1'b0;
        end else begin
            state <= next_state;
            
            if (state == SPIN_UP || state == COUNTING) begin
                timer <= timer + 16'd1;
            end else begin
                timer <= 16'd0;
            end
            
            if (state == IDLE) begin
                bit_count       <= 8'd0;
                sample_counter  <= 4'd0;
                vote_ones_count <= 4'd0;
                puf_bit_voted   <= 1'b0;
            end else if (state == EVALUATE) begin
                if (count_a > count_b) begin
                    vote_ones_count <= vote_ones_count + 4'd1;
                end
                
                // Stable 15-Run Majority Vote
                if (sample_counter == 4'd14) begin
                    if ((vote_ones_count + (count_a > count_b ? 4'd1 : 4'd0)) >= 4'd8) begin
                        puf_bit_voted <= 1'b1;
                    end else begin
                        puf_bit_voted <= 1'b0;
                    end
                end
                
                sample_counter <= sample_counter + 4'd1;
            end else if (state == SAVE_BIT) begin
                sample_counter  <= 4'd0;
                vote_ones_count <= 6'd0; // (or 4'd0)
                vote_ones_count <= 4'd0;
                bit_count       <= bit_count + 8'd1;
            end
        end
    end

    always @(*) begin
        next_state   = state;
        en           = 1'b0;
        start_count  = 1'b0;
        clr_counters = 1'b0;
        shift_enable = 1'b0;
        puf_done     = 1'b0;
        
        // =====================================================================
        // AUTOMATIC DNA-DRIVEN CHALLENGE DIVERSIFICATION
        // Board 1 and Board 2 read different factory serial numbers, causing 
        // Bank B's challenge path to shift differently on each physical board.
        // =====================================================================
        chall_a = bit_count[6:0];
        chall_b = (bit_count[6:0] + board_dna_offset) & 7'h7F; 

        case (state)
            IDLE:        if (start_puf) next_state = SETUP_CHALL;
            SETUP_CHALL: begin clr_counters = 1'b1; next_state = SPIN_UP; end
            SPIN_UP:     begin en = 1'b1; if (timer == 16'd10) next_state = COUNTING; end
            COUNTING:    begin en = 1'b1; start_count = 1'b1; if (timer == COUNT_CYCLES) next_state = EVALUATE; end
            EVALUATE:    begin en = 1'b1; if (sample_counter == 4'd14) next_state = SAVE_BIT; else next_state = SETUP_CHALL; end
            SAVE_BIT:    begin shift_enable = 1'b1; next_state = CHECK_DONE; end
            CHECK_DONE:  if (bit_count == 8'd128) begin puf_done = 1'b1; next_state = IDLE; end else next_state = SETUP_CHALL;
            default:     next_state = IDLE;
        endcase
    end

endmodule