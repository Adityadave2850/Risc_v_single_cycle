`timescale 1ns / 1ps

module testbench();
    reg clk;
    reg reset;

    // Instantiate your top-level processor
    architecture dut (
        .clk(clk),
        .reset(reset)
    );
    // VCD generation for GTKWave
    initial begin
        $dumpfile("waveform.vcd");
        $dumpvars(0, testbench); // 0 means dump all variables in the testbench and below
    end

    // Continuous clock (100 MHz)
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // Simulation Execution & Console Monitoring
    initial begin
        // 1. Assert Reset
        reset = 1;
        
        // 2. Pre-load the Register File!
        // Because the first instruction is an ADD, we must inject 
        // values into the source registers so the ALU doesn't output 'X'.
        // (Assuming standard RISC-V x1, x2, x4, x6 usage based on the hex opcodes)
        dut.R1.Register[1] = 32'd10;
        dut.R1.Register[2] = 32'd20;
        dut.R1.Register[4] = 32'd40;
        dut.R1.Register[6] = 32'd60;

        // 3. Print a clean, aligned header
        $display("==========================================================================");
        $display(" Time | PC | Inst_Hex | ALUOut   | x1 | x2 | x3 | x5 | x7");
        $display("==========================================================================");
        
        // 4. Auto-Monitor the specific registers used in your memory block
        $monitor("%0t | %h | %h | %h | %0d | %0d | %0d | %0d | %0d", 
                 $time, 
                 dut.PC, 
                 dut.I1.RD, 
                 dut.ALUOut, 
                 dut.R1.Register[1], 
                 dut.R1.Register[2], 
                 dut.R1.Register[3],
                 dut.R1.Register[5],
                 dut.R1.Register[7]);

        // 5. Release reset
        #20;
        reset = 0; 

        // 6. Run simulation long enough for all instructions to execute
        // There are 17 instructions up to PC=64. Allowing 25 cycles accounts for branches/jumps.
        #250;
        
        $display("==========================================================================");
        $display("--- SIMULATION COMPLETE ---");
        $stop;
    end
endmodule
