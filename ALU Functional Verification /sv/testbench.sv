
`timescale 1ns/1ps

module alu_sv_tb;

    //================================================
    // 1. SIGNALS
    //================================================

    logic clk;

    logic [3:0] A;
    logic [3:0] B;
    logic [2:0] opcode;

    logic [3:0] result;
    logic zero;
    logic carry;
    logic overflow;
    logic negative;

    int pass_count = 0;
    int fail_count = 0;

    //================================================
    // 2. CLOCK GENERATION
    //================================================

    initial clk = 0;

    always #5 clk = ~clk;

    //================================================
    // 3. DUT INSTANTIATION
    //================================================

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

    //================================================
    // 4. TRANSACTION CLASS
    //================================================

    class alu_transaction;

        rand bit [3:0] A;
        rand bit [3:0] B;
        rand bit [2:0] opcode;

        constraint valid_opcode {
            opcode inside {[0:7]};
        }

    endclass

    alu_transaction txn;

    //================================================
    // 5. REFERENCE MODEL
    //================================================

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

    //================================================
    // 6. FUNCTIONAL COVERAGE
    //================================================

    covergroup alu_cg @(posedge clk);

        cp_opcode:
            coverpoint opcode {
                bins operations[] = {[0:7]};
            }

        cp_A:
            coverpoint A {
                bins zero_value = {0};
                bins max_value  = {15};
                bins middle     = {[1:14]};
            }

        cp_B:
            coverpoint B {
                bins zero_value = {0};
                bins max_value  = {15};
                bins middle     = {[1:14]};
            }

        cp_result:
            coverpoint result {
                bins zero_result     = {0};
                bins positive_result = {[1:7]};
                bins negative_result = {[8:15]};
            }

        cross_opcode_A:
            cross cp_opcode, cp_A;

        cross_opcode_B:
            cross cp_opcode, cp_B;

    endgroup

    alu_cg coverage_inst = new();

    //================================================
    // 7. SCOREBOARD
    //================================================

    task automatic check_result();

        logic [3:0] expected;
        logic expected_zero;
        logic expected_carry;
        logic expected_overflow;
        logic expected_negative;

        logic [4:0] temp;

        begin

            expected = ref_result(A, B, opcode);

            expected_zero     = (expected == 0);
            expected_negative = expected[3];

            expected_carry    = 0;
            expected_overflow = 0;

            case (opcode)

                // ADD FLAGS
                3'b000: begin

                    temp = {1'b0, A} + {1'b0, B};

                    expected_carry = temp[4];

                    expected_overflow =
                        (~(A[3] ^ B[3])) &
                        (expected[3] ^ A[3]);

                end

                // SUB FLAGS
                3'b001: begin

                    expected_overflow =
                        (A[3] ^ B[3]) &
                        (expected[3] ^ A[3]);

                end

            endcase

            // COMPARE DUT WITH REFERENCE

            if ((result !== expected) ||
                (zero !== expected_zero) ||
                (carry !== expected_carry) ||
                (overflow !== expected_overflow) ||
                (negative !== expected_negative)) begin

                fail_count++;

                $display("\n========== ALU FAIL ==========");

                $display("Time     = %0t", $time);
                $display("A        = %b", A);
                $display("B        = %b", B);
                $display("Opcode   = %b", opcode);

                $display("Expected Result   = %b", expected);
                $display("Actual Result     = %b", result);

                $display("Expected Zero     = %b", expected_zero);
                $display("Actual Zero       = %b", zero);

                $display("Expected Carry    = %b", expected_carry);
                $display("Actual Carry      = %b", carry);

                $display("Expected Overflow = %b", expected_overflow);
                $display("Actual Overflow   = %b", overflow);

                $display("Expected Negative = %b", expected_negative);
                $display("Actual Negative   = %b", negative);

                $display("==============================\n");

            end
            else begin

                pass_count++;

            end

        end

    endtask

    //================================================
    // 8. ASSERTIONS
    //================================================

    property p_result_correct;

        @(posedge clk)
        result == ref_result(A, B, opcode);

    endproperty

    assert_result:
        assert property (p_result_correct)
        else $error("SVA FAILURE: ALU Result Mismatch");

    property p_zero_correct;

        @(posedge clk)
        zero == (result == 4'b0000);

    endproperty

    assert_zero:
        assert property (p_zero_correct)
        else $error("SVA FAILURE: Zero Flag Incorrect");

    property p_negative_correct;

        @(posedge clk)
        negative == result[3];

    endproperty

    assert_negative:
        assert property (p_negative_correct)
        else $error("SVA FAILURE: Negative Flag Incorrect");

    //================================================
    // 9. TEST SEQUENCE
    //================================================

    initial begin

        txn = new();

        A     = 0;
        B     = 0;
        opcode = 0;

        // DIRECTED TESTS

        $display("Starting Directed Tests");

        // ADD carry
        @(negedge clk);
        A = 4'b1111;
        B = 4'b0001;
        opcode = 3'b000;

        @(posedge clk);
        #1;
        check_result();

        // ADD signed overflow
        @(negedge clk);
        A = 4'b0111;
        B = 4'b0001;
        opcode = 3'b000;

        @(posedge clk);
        #1;
        check_result();

        // SUB signed overflow
        @(negedge clk);
        A = 4'b1000;
        B = 4'b0001;
        opcode = 3'b001;

        @(posedge clk);
        #1;
        check_result();

        // AND
        @(negedge clk);
        A = 4'b0101;
        B = 4'b0011;
        opcode = 3'b010;

        @(posedge clk);
        #1;
        check_result();

        // OR
        @(negedge clk);
        A = 4'b0101;
        B = 4'b0011;
        opcode = 3'b011;

        @(posedge clk);
        #1;
        check_result();

        // XOR
        @(negedge clk);
        A = 4'b0101;
        B = 4'b0011;
        opcode = 3'b100;

        @(posedge clk);
        #1;
        check_result();

        // NOT
        @(negedge clk);
        A = 4'b1010;
        B = 4'b0000;
        opcode = 3'b101;

        @(posedge clk);
        #1;
        check_result();

        // SHIFT LEFT
        @(negedge clk);
        A = 4'b1001;
        B = 4'b0000;
        opcode = 3'b110;

        @(posedge clk);
        #1;
        check_result();

        // SHIFT RIGHT
        @(negedge clk);
        A = 4'b1001;
        B = 4'b0000;
        opcode = 3'b111;

        @(posedge clk);
        #1;
        check_result();

        //============================================
        // CONSTRAINED RANDOM TESTS
        //============================================

        $display("Starting Random Tests");

        repeat (500) begin

            @(negedge clk);

            assert(txn.randomize())
            else $fatal("Randomization Failed");

            A      = txn.A;
            B      = txn.B;
            opcode = txn.opcode;

            @(posedge clk);
            #1;

            check_result();

        end

        //============================================
        // FINAL REPORT
        //============================================

        $display("\n================================");
        $display("ALU VERIFICATION COMPLETED");
        $display("PASS COUNT = %0d", pass_count);
        $display("FAIL COUNT = %0d", fail_count);
        $display("COVERAGE   = %0.2f%%",
                 coverage_inst.get_coverage());
        $display("================================");

        if (fail_count == 0)
            $display("FINAL STATUS: ALL TESTS PASSED");
        else
            $display("FINAL STATUS: VERIFICATION FAILED");

        $finish;

    end

endmodule
