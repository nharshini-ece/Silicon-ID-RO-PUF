`timescale 1ns / 1ps

module tb_ring_osc();
    // Control Signals
    reg clk;
    reg reset;
    reg en_top;
    reg start_count;
    
    // Challenges
    reg [6:0] chall_a;
    reg [6:0] chall_b;
    
    // Results
    wire puf_bit;

    // Connect the Complete PUF System
    puf_top dut (
        .clk(clk),
        .reset(reset),
        .en(en_top),
        .start_count(start_count),
        .chall_a(chall_a),
        .chall_b(chall_b),
        .puf_bit(puf_bit)
    );

    // 1. Create a 100MHz System Clock (10ns period)
    always #5 clk = ~clk;

    initial begin
        // =======================================================
        // TEST CASE 1: Force Count A > Count B (Expect puf_bit = 1)
        // =======================================================
        $display("--- Starting Test 1: Forcing A to win ---");
        clk = 0;
        reset = 1;
        en_top = 0;
        start_count = 0;
        chall_a = 7'd7;   
        chall_b = 7'd111; 
        
        #100;
        reset = 0;        
        en_top = 1;       
        
        #200;
        start_count = 1;  // OPEN THE COUNTING WINDOW
        
        #1000;            // Let them race halfway...
        
        // THE NEW HACK: Freeze RO B's clock for 50ns so it loses the race!
        // NOTE: Change 'out_b' to whatever your internal RO B wire is named inside puf_top
        force dut.out_b = 1'b0; 
        #50;
        release dut.out_b;
        
        #1000;            // Finish the race
        start_count = 0;  // CLOSE THE WINDOW
        
        #100;             // Wait 100ns for the comparator to evaluate


        // =======================================================
        // TEST CASE 2: Force Count B > Count A (Expect puf_bit = 0)
        // =======================================================
        $display("--- Starting Test 2: Forcing B to win ---");
        reset = 1;        // Flush the counters back to zero
        #100;
        reset = 0;
        
        // Reset the challenges
        chall_a = 7'd7;   
        chall_b = 7'd111; 
        
        #200;
        start_count = 1;  // OPEN THE COUNTING WINDOW
        
        #1000;            // Let them race halfway...
        
        // THE NEW HACK: Freeze RO A's clock for 50ns so it loses the race!
        // NOTE: Change 'out_a' to whatever your internal RO A wire is named inside puf_top
        force dut.out_a = 1'b0; 
        #50;
        release dut.out_a;
        
        #1000;            // Finish the race
        start_count = 0;  // CLOSE THE WINDOW
        
        #100;             // Wait 100ns for the comparator to evaluate
        
        $display("--- Simulation Complete ---");
        $stop;
    end
endmodule