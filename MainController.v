module mainController (
    input      [6:0] Opcode,
    output reg       ALUSrc,
    output reg [1:0] MemtoReg, 
    output reg       RegWrite,
    output reg       MemRead,
    output reg       MemWrite,
    output reg       Branch,
    output reg       jump,
    output reg       Asel,
    output reg [1:0] Aluop
);

    // Drive the outputs directly inside the always block
    // Order: {ALUSrc, MemtoReg(2), RegWrite, MemRead, MemWrite, Branch, jump, Asel, Aluop(2)} = 11 bits total
    
    always @(*) begin
        case(Opcode)
            7'b0110011 : {ALUSrc, MemtoReg, RegWrite, MemRead, MemWrite, Branch, jump, Asel, Aluop} = 11'b0_00_1_0_0_0_0_0_10; // R-type (e.g., ADD)
            7'b0000011 : {ALUSrc, MemtoReg, RegWrite, MemRead, MemWrite, Branch, jump, Asel, Aluop} = 11'b1_01_1_1_0_0_0_0_00; // lw
            7'b0100011 : {ALUSrc, MemtoReg, RegWrite, MemRead, MemWrite, Branch, jump, Asel, Aluop} = 11'b1_00_0_0_1_0_0_0_00; // sw
            7'b1100011 : {ALUSrc, MemtoReg, RegWrite, MemRead, MemWrite, Branch, jump, Asel, Aluop} = 11'b0_00_0_0_0_1_0_0_01; // branch
            7'b0010011 : {ALUSrc, MemtoReg, RegWrite, MemRead, MemWrite, Branch, jump, Asel, Aluop} = 11'b1_00_1_0_0_0_0_0_11; // I-type (e.g., ADDI)
            7'b1101111 : {ALUSrc, MemtoReg, RegWrite, MemRead, MemWrite, Branch, jump, Asel, Aluop} = 11'b0_10_1_0_0_0_1_1_00; // jal
            7'b1100111 : {ALUSrc, MemtoReg, RegWrite, MemRead, MemWrite, Branch, jump, Asel, Aluop} = 11'b1_10_1_0_0_0_1_0_00; // jalr
            default    : {ALUSrc, MemtoReg, RegWrite, MemRead, MemWrite, Branch, jump, Asel, Aluop} = 11'b0_00_0_0_0_0_0_0_00; // Safe default
        endcase
    end
endmodule