module architecture(
    input clk,
    input reset
);

    // 1. Standardized all buses to 32-bit for RV32I
    wire [31:0] RD1, RD2, Writedata, immediateout, Mux1output, ALUOut, DataOutput, shiftoutput, Mux10output;
    wire [31:0] RD, PC, PCPlus4;
    wire [31:0] branchaddress, PCinput, PCaddress;
    wire [3:0]  Control; 
    wire [1:0]  Aluop, MemtoReg;
    
    // 2. Explicitly declared control wires to prevent implicit net warnings
    wire ALUSrc, RegWrite, MemRead, MemWrite, Branch, jump, Asel, Zero, andoutput;

    // --- Control Path ---
    mainController M1 (RD[6:0], ALUSrc, MemtoReg, RegWrite, MemRead, MemWrite, Branch, jump, Asel, Aluop);
    ALUControl A3 (Aluop, RD[30], RD[14:12], Control);

    // --- Instruction Fetch ---
    MUX #(32) M9 (PCaddress, ALUOut, jump, PCinput);
    PCCounter P1 (clk, reset, PCinput, PC); // Reset is connected here
    adder A1 (PC, PCPlus4);
    instructionmemory I1 (PC, RD);

    // --- Register File & Immediate Generation ---
    // If the internal Registerfile module is 64-bit, passing a 32-bit Writedata will safely zero-extend it.
    Registerfile R1 (clk, RegWrite, RD[19:15], RD[24:20], RD[11:7], Writedata, RD1, RD2);
    immediategeneration S1 (RD, immediateout);

    // --- Execution (ALU) ---
    MUX #(32) M10 (RD1, PC, Asel, Mux10output);
    MUX #(32) M4 (RD2, immediateout, ALUSrc, Mux1output);
    ALU A2 (Control, Mux10output, Mux1output, ALUOut, Zero);

    // --- Memory & Writeback ---
    DataMemory D1 (clk, MemWrite, MemRead, ALUOut, RD2, DataOutput);
    
    // MUX1 selects Writeback data: ALUOut, DataMemory, or PC+4
    MUX1 #(32) M2 (ALUOut, DataOutput, PCPlus4, MemtoReg, Writedata);

    // --- Branching Logic ---
    and Q1 (andoutput, Branch, Zero);
    shift S12 (immediateout, shiftoutput);
    add A23 (PC, shiftoutput, branchaddress);
    MUX #(32) M3 (PCPlus4, branchaddress, andoutput, PCaddress);

endmodule