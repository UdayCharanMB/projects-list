
`timescale 1ns/1ps

module alu_sv_tb;

    bit clk = 0;

    always #5 clk = ~clk;

    logic [3:0] A;
    logic [3:0] B;
    logic [2:0] opcode;

    wire [3:0] result;
    wire zero;
    wire carry;
    wire overflow;
    wire negative;

    int pass_count = 0;
    int fail_count = 0;

    // Transaction class
    class alu_transaction;

        rand bit [3:0] A;
        rand bit [3:0] B;
        rand bit [2:0] opcode;

        constraint valid_opcode {
            opcode inside {[0:7]};
        }

    endclass

    alu_transaction txn;

    // DUT
    alu dut (
        .A(A),
        .B(B),
        .opcode(opcode),
        .result(result),
        .zero(zero),
        .carry(carry),
        .overflow(overflow),
        .negative(negative)
    );

    // Independent reference model
    function automatic logic [3:0] ref_result(
        input logic [3:0] a,
        input logic [3:0] b,
        input logic [2:0] op
    );

        case (op)

            3'b000: ref_result = a + b;
            3'b001: ref_result = a - b;
            3'b010: ref_result = a & b;
            3'b011: ref_result = a | b;
            3'b100: ref_result = a ^ b;
            3'b101: ref_result = ~a;
            3'b110: ref_result = a << 1;
            3'b111: ref_result = a >> 1;

            default: ref_result = 4'b0000;

        endcase

    endfunction

    // Functional coverage
    covergroup alu_cg @(posedge clk);

        cp_opcode:
            coverpoint opcode {
                bins operations[] = {[0:7]};
            }

        cp_A:
            coverpoint A {
                bins zero_value = {0};
                bins max_value = {15};
                bins middle_values = {[1:14]};
            }

        cp_B:
            coverpoint B {
                bins zero_value = {0};
                bins max_value = {15};
                bins middle_values = {[1:14]};
            }

        cp_result:
            coverpoint result {
                bins zero_result = {0};
                bins negative_result = {[8:15]};
                bins positive_result = {[1:7]};
            }

        cross_opcode_A:
            cross cp_opcode, cp_A;

    endgroup

    alu_cg coverage_inst = new();

    // Scoreboard
    task automatic check_result();

        logic [3:0] expected;
        logic expected_zero;
        logic expected_carry;
        logic expected_overflow;
        logic expected_negative;
        logic [4:0] temp;

        expected = ref_result(A, B, opcode);

        expected_zero = (expected == 0);
        expected_negative = expected[3];

        expected_carry = 0;
        expected_overflow = 0;

        case (opcode)

            3'b000: begin

                temp = {1'b0, A} + {1'b0, B};

                expected_carry = temp[4];

                expected_overflow =
                    (~(A[3] ^ B[3])) &
                    (expected[3] ^ A[3]);

            end

            3'b001: begin

                expected_overflow =
                    (A[3] ^ B[3]) &
                    (expected[3] ^ A[3]);

            end

        endcase

        if ((result !== expected) ||
            (zero !== expected_zero) ||
            (carry !== expected_carry) ||
            (overflow !== expected_overflow) ||
            (negative !== expected_negative)) begin

            fail_count++;

            $error("ALU FAIL");
            $display("A=%b B=%b OP=%b",
                     A, B, opcode);

            $display("Expected=%b Actual=%b",
                     expected, result);

            $display("Expected Carry=%b Actual Carry=%b",
                     expected_carry, carry);

            $display("Expected Overflow=%b Actual Overflow=%b",
                     expected_overflow, overflow);

        end
        else begin

            pass_count++;

        end

    endtask

    // SVA: Result correctness
    property p_result_correct;

        @(posedge clk)
        result == ref_result(A, B, opcode);

    endproperty

    assert_result:
        assert property (p_result_correct)
        else $error("SVA FAILURE: Result mismatch");

    // Test sequence
    initial begin

        txn = new();

        A = 0;
        B = 0;
        opcode = 0;

        // Directed corner cases
        @(negedge clk);
        A = 4'b1111;
        B = 4'b0001;
        opcode = 3'b000;

        @(posedge clk);
        #1;
        check_result();

        @(negedge clk);
        A = 4'b0111;
        B = 4'b0001;
        opcode = 3'b000;

        @(posedge clk);
        #1;
        check_result();

        @(negedge clk);
        A = 4'b1000;
        B = 4'b0001;
        opcode = 3'b001;

        @(posedge clk);
        #1;
        check_result();

        // Constrained-random tests
        repeat (500) begin

            @(negedge clk);

            assert(txn.randomize())
            else $fatal("Randomization failed");

            A = txn.A;
            B = txn.B;
            opcode = txn.opcode;

            @(posedge clk);
            #1;

            check_result();

        end

        $display("--------------------------------");
        $display("SYSTEMVERILOG ALU VERIFICATION");
        $display("PASS = %0d", pass_count);
        $display("FAIL = %0d", fail_count);
        $display("--------------------------------");

        $finish;

    end

endmodule
