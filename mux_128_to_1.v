`timescale 1ns / 1ps

module mux_128_to_1(
    input wire [127:0] in_bus,   // All 128 Ring Oscillator outputs
    input wire [6:0] sel,        // 7-bit selection (Challenge)
    output wire out              // The one signal we want to listen to
);

    // This is a data-flow multiplexer. 
    // It picks the specific bit at the index 'sel'.
    assign out = in_bus[sel];

endmodule