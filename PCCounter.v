module PCCounter(
    input clk,
    input reset,        // Add reset to the port list
    input [31:0] PCin,
    output reg [31:0] PCout
);

    // Asynchronous reset ensures the PC clears immediately
    always @(posedge clk or posedge reset) begin
        if (reset == 1'b1) begin
            PCout <= 32'd0; // Force PC to address 0 on reset
        end else begin
            PCout <= PCin;  // Otherwise, load next address
        end
    end

endmodule