`timescale 1ns / 1ps

module tb_puf_top();

    // Inputs
    reg clk;
    reg reset;
    reg en;
    reg start_count;
    reg [6:0] chall_a;
    reg [6:0] chall_b;

    // Output
    wire puf_bit;

    // Instantiate the Top Module
    puf_top uut (
        .clk(clk),
        .reset(reset),
        .en(en),
        .start_count(start_count),
        .chall_a(chall_a),
        .chall_b(chall_b),
        .puf_bit(puf_bit)
    );

    // Generate a standard 100MHz system clock
    always #5 clk = ~clk; 

    // The Simulation Sequence
    initial begin
        // 1. Initialize all inputs
        clk = 0;
        reset = 1; // Assert reset initially
        en = 0;
        start_count = 0;
        
        // Test Challenge: Race Oscillator 5 against Oscillator 120
        chall_a = 7'd5;   
        chall_b = 7'd120; 
        
        // Wait 100ns, then drop reset
        #100;
        reset = 0;

        // 2. Turn on the Ring Oscillators
        #50;
        en = 1;
        #50; 

        // 3. Open the 300ns counting window
        start_count = 1;
        
        // Wait exactly 300ns 
        #300;

        // 4. Close the counting window!
        start_count = 0;

        // Wait 100ns to observe the final puf_bit
        #100;

        // End the simulation
        $finish;
    end

endmodule