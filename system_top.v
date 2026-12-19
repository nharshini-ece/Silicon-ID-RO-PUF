`timescale 1ns / 1ps

module system_top (
    input  wire clk,             // 125 MHz System Clock (Pin H16)
    input  wire start_count_0    // Physical BTN1 (Pin D20)
);

    // ILA Probes (marked so Vivado automatically knows to debug them)
    (* mark_debug = "true" *) wire [127:0] puf_id;
    (* mark_debug = "true" *) wire        done;

    // Synchronize the button press to prevent metastability
    reg [2:0] btn_sync = 3'd0;
    always @(posedge clk) begin
        btn_sync <= {btn_sync[1:0], start_count_0};
    end

    // Instantiate the PUF Core Engine
    puf_top u_puf_top (
        .clk(clk),
        .start_count_0(btn_sync[1]), 
        .puf_id_out(puf_id),
        .done(done)
    );

endmodule