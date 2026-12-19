`timescale 1ns / 1ps

module shift_register_128 (
    input wire clk,              // System clock
    input wire reset,            // Flushes the register back to zero
    input wire shift_enable,     // A trigger that tells it to grab the new bit
    input wire data_in,          // The single 1 or 0 coming from your comparator
    output reg [127:0] key_out,  // The massive 128-bit storage vault
    output reg key_ready         // A flag that goes HIGH when the vault is full!
);

    reg [7:0] bit_counter; // A small internal counter to track how many bits we have

    // We use 'posedge clk' so it stays perfectly synchronized with your FPGA
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            key_out <= 128'b0;
            bit_counter <= 8'b0;
            key_ready <= 1'b0;
        end else if (shift_enable && !key_ready) begin
            // THE CONVEYOR BELT:
            // This takes the current 127 bits, shifts them to the left, 
            // and plugs the brand new PUF bit into the empty slot on the right.
            key_out <= {key_out[126:0], data_in};
            
            // Tally that we collected another bit
            bit_counter <= bit_counter + 1;

            // Check if we hit the magic number
            if (bit_counter == 8'd127) begin
                key_ready <= 1'b1; // Boom. 128 bits collected!
            end
        end
    end

endmodule
