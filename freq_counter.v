`timescale 1ns / 1ps

module freq_counter(
    input  wire clk,
    input  wire reset,
    input  wire clr,       // Clears counter to zero before every bit evaluation
    input  wire start,
    input  wire osc_in,
    output reg  [15:0] count
);

    always @(posedge osc_in or posedge reset or posedge clr) begin
        if (reset || clr) begin
            count <= 16'd0;
        end else if (start) begin
            count <= count + 16'd1;
        end
    end

endmodule