`timescale 1ns / 1ps

module tb_system_top();

    // Inputs to the motherboard
    reg clk;
    reg reset;
    reg start_puf;

    // Outputs from the motherboard
    wire [127:0] final_key;
    wire key_ready;

    // Instantiate the Master Wrapper
    system_top uut (
        .clk(clk),
        .reset(reset),
        .start_puf(start_puf),
        .final_key(final_key),
        .key_ready(key_ready)
    );

    // Generate a 100MHz System Clock
    always #5 clk = ~clk; 

    initial begin
        // 1. Initialize the system
        clk = 0;
        reset = 1;
        start_puf = 0;
        
        // Wait 100ns, then drop reset to turn the system on
        #100;
        reset = 0;
        #50;

        // 2. Press the "Start" Button!
        // We pulse it high for 20ns to wake up the FSM, then turn it off.
        start_puf = 1;
        #20;
        start_puf = 0;

        // 3. Let the FSM take over. 
        // We will wait 50,000 nanoseconds to give it plenty of time 
        // to run all 128 races, handle the Guardband offsets, and fill the vault.
        #50000;

        // End the simulation
        $finish;
    end

endmodule