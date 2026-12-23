
class fsm_scoreboard extends uvm_scoreboard;

    `uvm_component_utils(fsm_scoreboard)

    uvm_analysis_imp #(fsm_transaction, fsm_scoreboard) analysis_export;

    bit [3:0] history;

    bit expected;

    int total_checks;
    int error_count;
    int detection_count;

    // Functional coverage
    covergroup fsm_cov;

        option.per_instance = 1;

        input_cp: coverpoint expected {
            bins no_detection = {0};
            bins detection = {1};
        }

    endgroup

    function new(
        string name = "fsm_scoreboard",
        uvm_component parent = null
    );

        super.new(name, parent);

        analysis_export = new("analysis_export", this);

        history = 0;

        total_checks = 0;
        error_count = 0;
        detection_count = 0;

        fsm_cov = new();

    endfunction

    // Called automatically when monitor writes a transaction
    function void write(fsm_transaction tr);

        total_checks++;

        // Reset handling
        if (tr.rst) begin

            history = 0;
            expected = 0;

        end
        else begin

            // Independent sliding-window reference model
            expected =
                ({history[2:0], tr.din} == 4'b1011);

            history = {history[2:0], tr.din};

        end

        // Mealy output check
        // Skip during reset because reset is synchronous
        // and the pre-clock output may reflect the old state.
        if (!tr.rst) begin

            if (tr.mealy_out !== expected) begin

                error_count++;

                `uvm_error(
                    "MEALY",
                    $sformatf(
                        "Expected=%0b Actual=%0b DIN=%0b",
                        expected,
                        tr.mealy_out,
                        tr.din
                    )
                )

            end

        end

        // Moore output check
        if (tr.moore_out !== expected) begin

            error_count++;

            `uvm_error(
                "MOORE",
                $sformatf(
                    "Expected=%0b Actual=%0b DIN=%0b",
                    expected,
                    tr.moore_out,
                    tr.din
                )
            )

        end

        if (expected)
            detection_count++;

        // Sample coverage
        fsm_cov.sample();

    endfunction

    function void report_phase(uvm_phase phase);

        super.report_phase(phase);

        `uvm_info(
            "SCOREBOARD",
            "========== VERIFICATION REPORT ==========",
            UVM_NONE
        )

        `uvm_info(
            "SCOREBOARD",
            $sformatf("Total checks: %0d", total_checks),
            UVM_NONE
        )

        `uvm_info(
            "SCOREBOARD",
            $sformatf("Detections: %0d", detection_count),
            UVM_NONE
        )

        `uvm_info(
            "SCOREBOARD",
            $sformatf("Errors: %0d", error_count),
            UVM_NONE
        )

        `uvm_info(
            "SCOREBOARD",
            $sformatf(
                "Functional coverage: %0.2f%%",
                fsm_cov.get_inst_coverage()
            ),
            UVM_NONE
        )

        if (error_count == 0)
            `uvm_info("RESULT", "FSM VERIFICATION PASS", UVM_NONE)
        else
            `uvm_error("RESULT", "FSM VERIFICATION FAIL")

    endfunction

endclass
