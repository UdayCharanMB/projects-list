
`timescale 1ns/1ps

module alu_tb;

    reg [7:0] A;
    reg [7:0] B;
    reg [3:0] opcode;

    wire [7:0] result;
    wire carry, zero, negative, overflow;

    reg [11:0] expected;

    integer op_i;
    integer a_i;
    integer b_i;
    integer pass_count;
    integer fail_count;

    // DUT
    alu dut (
        .A(A),
        .B(B),
        .opcode(opcode),
        .result(result),
        .carry(carry),
        .zero(zero),
        .negative(negative),
        .overflow(overflow)
    );

    // Independent reference model
    function [11:0] reference_model;

        input [7:0] a;
        input [7:0] b;
        input [3:0] op;

        reg [8:0] temp;
        reg [7:0] r;
        reg c, z, n, v;

        begin

            temp = 9'h000;
            r = 8'h00;
            c = 1'b0;
            v = 1'b0;

            case (op)

                4'h0: begin
                    temp = {1'b0,a} + {1'b0,b};
                    r = temp[7:0];
                    c = temp[8];
                    v = (~(a[7]^b[7])) & (r[7]^a[7]);
                end

                4'h1: begin
                    temp = {1'b0,a} - {1'b0,b};
                    r = temp[7:0];
                    c = (a >= b);
                    v = (a[7]^b[7]) & (r[7]^a[7]);
                end

                4'h2: r = a & b;
                4'h3: r = a | b;
                4'h4: r = a ^ b;
                4'h5: r = ~a;
                4'h6: r = ~(a & b);
                4'h7: r = ~(a | b);
                4'h8: r = a << b[2:0];
                4'h9: r = a >> b[2:0];

                4'hA: begin
                    r = a + 8'd1;
                    c = (a == 8'hFF);
                    v = (a == 8'h7F);
                end

                4'hB: begin
                    r = a - 8'd1;
                    c = (a != 8'h00);
                    v = (a == 8'h80);
                end

                4'hC: r = a;
                4'hD: r = b;
                4'hE: r = (a == b) ? 8'h01 : 8'h00;
                4'hF: r = 8'h00;

                default: r = 8'h00;

            endcase

            z = (r == 8'h00);
            n = r[7];

            reference_model = {c,z,n,v,r};

        end

    endfunction

    // Scoreboard comparison
    task check_result;

        begin

            #1;

            expected = reference_model(A,B,opcode);

            if ({carry,zero,negative,overflow,result}
                 === expected) begin

                pass_count = pass_count + 1;

            end
            else begin

                fail_count = fail_count + 1;

                $display("ERROR: ALU mismatch");
                $display("A=%h B=%h OP=%h",
                          A,B,opcode);

                $display("Expected=%b",
                          expected);

                $display("Actual  =%b",
                          {carry,zero,negative,overflow,result});

            end

        end

    endtask

    // Main test sequence
    initial begin

        A = 0;
        B = 0;
        opcode = 0;

        pass_count = 0;
        fail_count = 0;

        $dumpfile("alu_wave.vcd");
        $dumpvars(0,alu_tb);

        $display("ALU VERIFICATION STARTED");

        // Exhaustive testing
        for (op_i=0; op_i<16; op_i=op_i+1) begin

            for (a_i=0; a_i<256; a_i=a_i+1) begin

                for (b_i=0; b_i<256; b_i=b_i+1) begin

                    opcode = op_i;
                    A = a_i;
                    B = b_i;

                    check_result();

                end

            end

        end

        $display("--------------------------------");
        $display("ALU VERIFICATION COMPLETED");
        $display("TOTAL TESTS = %0d",
                 pass_count+fail_count);
        $display("PASSED      = %0d",pass_count);
        $display("FAILED      = %0d",fail_count);
        $display("--------------------------------");

        if (fail_count == 0)
            $display("TEST STATUS: PASS");
        else
            $display("TEST STATUS: FAIL");

        $finish;

    end

endmodule
