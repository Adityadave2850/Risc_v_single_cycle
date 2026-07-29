module ALU #(parameter Width = 32)(
    input [3:0] controlsignal, 
    input [Width-1:0] A1, A2,
    output reg [Width-1:0] Y, 
    output zero
);

    always @(*) begin
        case (controlsignal)
            4'b0000: Y = A1 & A2;                        // AND
            4'b0001: Y = A1 | A2;                        // OR
            4'b0010: Y = A1 + A2;                        // ADD
            4'b0110: Y = A1 - A2;                        // SUB
            4'b0011: Y = A1 << A2[4:0];                  // SLL (Logical Shift Left)
            
            // Fix 1: Use $signed() for accurate signed comparison
            4'b0100: Y = ($signed(A1) < $signed(A2)) ? 32'd1 : 32'd0; // SLT (Signed)
            
            // Unsigned comparison works normally
            4'b0101: Y = (A1 < A2) ? 32'd1 : 32'd0;      // SLTU (Unsigned)
            
            4'b0111: Y = A1 ^ A2;                        // XOR
            4'b1000: Y = A1 >> A2[4:0];                  // SRL (Logical Shift Right)
            
            // Fix 2: Use $signed() to force Arithmetic Shift Right behavior
            4'b1010: Y = $signed(A1) >>> A2[4:0];        // SRA (Arithmetic Shift Right)
            
            default: Y = {Width{1'b0}};                  // Safe default of 0 instead of X
        endcase
    end 

    // Zero flag generation (True if Y is exactly 0)
    assign zero = (Y == {Width{1'b0}}) ? 1'b1 : 1'b0;

endmodule