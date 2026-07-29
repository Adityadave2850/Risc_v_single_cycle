module DataMemory #(parameter Width = 32) (
    input clk, 
    input MemWrite, 
    input MemRead, 
    input [Width-1:0] address, 
    input [Width-1:0] WriteData,
    output reg [Width-1:0] ReadData
);

    reg [Width-1:0] mem1[511:0];
    integer i;

    // --- Memory Initialization ---
    initial begin
        // 1. First, fill all 512 memory slots with 0s to kill any 'X' states
        for (i = 0; i < 512; i = i + 1) begin
            mem1[i] = 32'd0; 
        end
        
        // 2. Then, load your specific test values
        mem1[0] = 32'h00000000;
        mem1[1] = 32'h00000001;
        mem1[2] = 32'h00000002;
        mem1[3] = 32'h00000003;
        mem1[4] = 32'h00000004;
        mem1[5] = 32'h00000005;
        mem1[6] = 32'h00000006;
        mem1[7] = 32'h00000007;
        
        // Load address 13 (Hex d) so your 'lw x7, 3(x1)' instruction reads 99 instead of X!
        mem1[13] = 32'd99; 
    end

    // --- Synchronous Memory Write ---
    // Memory should only ever update precisely on the clock edge
    always @(posedge clk) begin
        if (MemWrite == 1'b1) begin
            mem1[address] <= WriteData;
        end
    end

    // --- Asynchronous Memory Read ---
    // Single-cycle processors need the read data immediately during the cycle
    always @(*) begin
        if (MemRead == 1'b1) begin
            ReadData = mem1[address];
        end else begin
            ReadData = 32'd0; // Prevents Verilog from inferring a latch
        end
    end

endmodule