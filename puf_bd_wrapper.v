`timescale 1ns / 1ps

module puf_bd_wrapper (
    input  wire clk,             // 125 MHz System Clock
    input  wire start_count_0,   // Physical BTN1
    output wire led_green,       // Green Match LED
    output wire led_red          // Red Mismatch LED
);

    // Your exact 128-bit key from the earlier ILA waveform
    localparam [127:0] GOLDEN_ID = 128'haadd3b72191cbf1c91a3f8ab87656e0c;
    // Acceptable threshold of flipped bits (e.g., 8 bits = ~6% noise tolerance)
    localparam [7:0] ERROR_THRESHOLD = 8; 

    // =========================================================================
    // ILA DEBUG PROBES
    // =========================================================================
    (* mark_debug = "true" *) wire [127:0] puf_id;
    (* mark_debug = "true" *) wire        done;
    (* mark_debug = "true" *) reg  [7:0]  error_count = 8'd0;

    // =========================================================================
    // BUTTON SYNCHRONIZATION
    // =========================================================================
    reg [2:0] btn_sync = 3'd0;
    always @(posedge clk) begin
        btn_sync <= {btn_sync[1:0], start_count_0};
    end
    
    // Detect the exact moment the button is pressed to clear previous state
    wire btn_just_pressed = btn_sync[1] && !btn_sync[2]; 

    // =========================================================================
    // PUF CORE
    // =========================================================================
    // We pass the CONTINUOUS button signal (btn_sync[1]) so it computes while held
    puf_top u_puf_top (
        .clk(clk),
        .start_count_0(btn_sync[1]), 
        .puf_id_out(puf_id),
        .done(done)
    );

    // =========================================================================
    // CAPTURE & FUZZY COMPARISON (Hamming Distance)
    // =========================================================================
    reg key_valid = 1'b0;
    reg matched = 1'b0;
    integer i;

    always @(posedge clk) begin
        if (btn_just_pressed) begin
            // Clear LEDs and reset error count when button is pressed
            key_valid   <= 1'b0;
            matched     <= 1'b0;
            error_count <= 8'd0;
        end else if (done && !key_valid) begin
            // The exact moment calculation finishes, evaluate the key
            key_valid <= 1'b1;
            
            // Calculate Hamming Distance (count how many bits flipped)
            error_count = 8'd0;
            for (i = 0; i < 128; i = i + 1) begin
                if (puf_id[i] != GOLDEN_ID[i]) begin
                    error_count = error_count + 1;
                end
            end
            
            // Compare the flipped bits against your threshold
            if (error_count <= ERROR_THRESHOLD) begin
                matched <= 1'b1; // Green
            end else begin
                matched <= 1'b0; // Red
            end
        end
    end

    // =========================================================================
    // PHYSICAL LED ASSIGNMENT
    // =========================================================================
    assign led_green = key_valid && matched;
    assign led_red   = key_valid && !matched;

endmodule