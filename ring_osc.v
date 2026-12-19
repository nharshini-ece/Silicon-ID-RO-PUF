`timescale 1ns / 1ps

(* DONT_TOUCH = "yes" *)
module ring_osc #(
    parameter DELAY = 1.00
)(
    input wire enable,
    output wire osc_out
);

    (* KEEP = "true", DONT_TOUCH = "true", ALLOW_COMBINATORIAL_LOOPS = "true" *) wire w0, w1, w2, w3, w4;

    // Physical 2-input LUT configured as a NAND gate (~(enable & w4))
    (* DONT_TOUCH = "true" *)
    LUT2 #(.INIT(4'h7)) nand_gate (
        .O(w0),
        .I0(enable),
        .I1(w4)
    );

    // Physical 1-input LUTs configured as Inverters (~I0)
    (* DONT_TOUCH = "true" *) LUT1 #(.INIT(2'h1)) inv1 (.O(w1), .I0(w0));
    (* DONT_TOUCH = "true" *) LUT1 #(.INIT(2'h1)) inv2 (.O(w2), .I0(w1));
    (* DONT_TOUCH = "true" *) LUT1 #(.INIT(2'h1)) inv3 (.O(w3), .I0(w2));
    (* DONT_TOUCH = "true" *) LUT1 #(.INIT(2'h1)) inv4 (.O(w4), .I0(w3));

    assign osc_out = w4;

endmodule