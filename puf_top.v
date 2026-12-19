`timescale 1ns / 1ps

module puf_top (
    input  wire clk,             // 125 MHz Clock
    input  wire start_count_0,   // BTN1 Physical Trigger
    output wire [127:0] puf_id_out, // 128-bit Generated Key Output
    output wire done             // Execution Complete Flag
);

    // Button Edge Detector
    reg btn_sync0, btn_sync1, btn_sync2;
    always @(posedge clk) begin
        btn_sync0 <= start_count_0;
        btn_sync1 <= btn_sync0;
        btn_sync2 <= btn_sync1;
    end
    wire btn_pulse = btn_sync1 && !btn_sync2;

    wire [6:0] chall_a;
    wire [6:0] chall_b;
    wire en_ro;
    wire start_counting;
    wire clr_counters;
    wire shift_enable;
    wire puf_bit_voted;

    wire [127:0] ro_array_a_out;
    wire [127:0] ro_array_b_out;

    wire selected_ro_a;
    wire selected_ro_b;

    wire [15:0] count_a;
    wire [15:0] count_b;
    wire [127:0] raw_key_out;

    assign puf_id_out = raw_key_out;

    // 256 Ring Oscillator Instantiation
    genvar i;
    generate
        for (i = 0; i < 128; i = i + 1) begin : RO_BANK_A
            ring_osc u_ro_a (.enable(en_ro), .osc_out(ro_array_a_out[i]));
        end
        for (i = 0; i < 128; i = i + 1) begin : RO_BANK_B
            ring_osc u_ro_b (.enable(en_ro), .osc_out(ro_array_b_out[i]));
        end
    endgenerate

    // MUX Logic
    mux_128_to_1 u_mux_a (.in_bus(ro_array_a_out), .sel(chall_a), .out(selected_ro_a));
    mux_128_to_1 u_mux_b (.in_bus(ro_array_b_out), .sel(chall_b), .out(selected_ro_b));

    // Frequency Counters
    freq_counter u_freq_counter_a (
        .clk(clk), .reset(1'b0), .clr(clr_counters),
        .start(start_counting), .osc_in(selected_ro_a), .count(count_a)
    );

    freq_counter u_freq_counter_b (
        .clk(clk), .reset(1'b0), .clr(clr_counters),
        .start(start_counting), .osc_in(selected_ro_b), .count(count_b)
    );

    // Controller
    puf_controller u_controller (
        .clk(clk),
        .reset(1'b0),
        .start_puf(btn_pulse),
        .count_a(count_a),
        .count_b(count_b),
        .en(en_ro),
        .start_count(start_counting),
        .clr_counters(clr_counters),
        .chall_a(chall_a),
        .chall_b(chall_b),
        .puf_bit_voted(puf_bit_voted),
        .shift_enable(shift_enable),
        .puf_done(done)
    );

    // Shift Register
    shift_register_128 u_shift_register (
        .clk(clk),
        .reset(btn_pulse),
        .shift_enable(shift_enable),
        .data_in(puf_bit_voted),
        .key_out(raw_key_out),
        .key_ready()
    );

endmodule