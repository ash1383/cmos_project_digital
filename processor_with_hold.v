`timescale 1ns/1ps

module processor_with_hold #(
    parameter DATA_W = 8,
    parameter ADDR_W = 8
)(
    input  wire                 clk,
    input  wire                 rst,     // active high reset
    input  wire                 hold,    // active high hold
    output reg  [ADDR_W-1:0]    pc,
    output reg  [DATA_W-1:0]    ir,
    output reg  [DATA_W-1:0]    r0,
    output reg  [DATA_W-1:0]    r1,
    output reg  [DATA_W-1:0]    mem0     // exposed for observation
);

    // Simple instruction/data memory
    reg [DATA_W-1:0] mem [0:(1<<ADDR_W)-1];

    integer i;

    // Sequential processor state updates with HOLD support
    // If hold=1, state is frozen (PC, IR, registers, memory).
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            pc <= 0;
            ir <= 0;
            r0 <= 0;
            r1 <= 0;

            // initialize memory to known values
            for (i = 0; i < (1<<ADDR_W); i = i + 1)
                mem[i] <= 0;

            mem[0] <= 8'h11;
            mem[1] <= 8'h22;
            mem[2] <= 8'h33;
            mem[3] <= 8'h44;
            mem[4] <= 8'h55;
            mem[5] <= 8'h66;
        end
        else if (!hold) begin
            // Fetch
            ir <= mem[pc];

            // Dummy "execution" to show state changes:
            // r0 accumulates IR, r1 increments by 1
            r0 <= r0 + mem[pc];
            r1 <= r1 + 1'b1;

            // Example memory write every cycle (to prove memory also freezes on hold)
            mem[8'h10] <= mem[8'h10] + 1'b1;

            // PC increment
            pc <= pc + 1'b1;
        end
        // else: hold=1 => no updates (all state retained)
    end

    // Debug visibility
    always @(*) begin
        mem0 = mem[8'h10];
    end

endmodule