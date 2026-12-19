`timescale 1ns / 1ps

module puf_comparator_block (
    input  wire         clk,             // Added clk port
    input  wire         btn1_press,      
    input  wire [127:0] puf_id_in,       
    input  wire         puf_done_in,     
    output wire         led_green,       
    output wire         led_red          
);

    localparam [127:0] GOLDEN_ID = 128'h416c9b3a9917d50db9d192bdbdafd07c;
    localparam [7:0] ERROR_THRESHOLD = 8; 

    reg [2:0] btn_sync = 3'd0;
    always @(posedge clk) begin
        btn_sync <= {btn_sync[1:0], btn1_press};
    end
    wire btn_just_pressed = btn_sync[1] && !btn_sync[2]; 

    reg key_valid = 1'b0;
    reg matched = 1'b0;
    reg [7:0] error_count = 8'd0;
    integer i;

    always @(posedge clk) begin
        if (btn_just_pressed) begin
            key_valid   <= 1'b0;
            matched     <= 1'b0;
            error_count <= 8'd0;
        end else if (puf_done_in && !key_valid) begin
            key_valid <= 1'b1;
            error_count = 8'd0;
            for (i = 0; i < 128; i = i + 1) begin
                if (puf_id_in[i] != GOLDEN_ID[i]) begin
                    error_count = error_count + 1;
                end
            end
            if (error_count <= ERROR_THRESHOLD) begin
                matched <= 1'b1;
            end else begin
                matched <= 1'b0;
            end
        end
    end

    assign led_green = key_valid && matched;
    assign led_red   = key_valid && !matched;

endmodule