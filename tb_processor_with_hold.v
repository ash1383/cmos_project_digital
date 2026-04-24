`timescale 1ns/1ps

module tb_processor_with_hold;

    reg clk;
    reg rst;
    reg hold;

    wire [7:0] pc;
    wire [7:0] ir;
    wire [7:0] r0;
    wire [7:0] r1;
    wire [7:0] mem0;

    processor_with_hold #(
        .DATA_W(8),
        .ADDR_W(8)
    ) dut (
        .clk(clk),
        .rst(rst),
        .hold(hold),
        .pc(pc),
        .ir(ir),
        .r0(r0),
        .r1(r1),
        .mem0(mem0)
    );

    // clock: 10ns period
    initial clk = 0;
    always #5 clk = ~clk;

    // snapshot regs for hold-check
    reg [7:0] pc_snap, ir_snap, r0_snap, r1_snap, mem0_snap;

    initial begin
        $display("==== HOLD FUNCTION TEST START ====");
        $display(" time   rst hold | pc  ir  r0  r1 mem0");
        $monitor("%5t   %b    %b  | %02h  %02h  %02h  %02h  %02h",
                 $time, rst, hold, pc, ir, r0, r1, mem0);

        // reset
        rst  = 1;
        hold = 0;
        #20;
        rst = 0;

        // run normally for few cycles
        repeat (5) @(posedge clk);

        // snapshot before hold
        pc_snap   = pc;
        ir_snap   = ir;
        r0_snap   = r0;
        r1_snap   = r1;
        mem0_snap = mem0;

        // assert hold
        hold = 1;
        $display("\nAsserting hold at time %0t", $time);

        // stay in hold for 5 cycles and verify all state unchanged
        repeat (5) begin
            @(posedge clk);
            if (pc !== pc_snap || ir !== ir_snap || r0 !== r0_snap || r1 !== r1_snap || mem0 !== mem0_snap) begin
                $display("ERROR: State changed during hold at time %0t", $time);
                $display("Expected pc=%02h ir=%02h r0=%02h r1=%02h mem0=%02h",
                         pc_snap, ir_snap, r0_snap, r1_snap, mem0_snap);
                $display("Actual   pc=%02h ir=%02h r0=%02h r1=%02h mem0=%02h",
                         pc, ir, r0, r1, mem0);
                $stop;
            end
        end
        $display("PASS: State remained frozen while hold=1");

        // deassert hold and confirm resume
        hold = 0;
        $display("\nDeasserting hold at time %0t", $time);

        @(posedge clk);
        if (pc == pc_snap && ir == ir_snap && r0 == r0_snap && r1 == r1_snap && mem0 == mem0_snap) begin
            $display("ERROR: State did not resume after hold release.");
            $stop;
        end
        else begin
            $display("PASS: State resumed after hold release.");
        end

        repeat (5) @(posedge clk);
        $display("\n==== TEST COMPLETED SUCCESSFULLY ====");
        $finish;
    end

endmodule