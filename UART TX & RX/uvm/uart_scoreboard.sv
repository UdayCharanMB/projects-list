
class uart_scoreboard extends uvm_scoreboard;

    `uvm_component_utils(uart_scoreboard)

    uvm_analysis_imp_exp #(
        uart_transaction,
        uart_scoreboard
    ) expected_imp;

    uvm_analysis_imp_act #(
        uart_transaction,
        uart_scoreboard
    ) actual_imp;

    bit [7:0] expected_queue[$];

    bit [7:0] actual_queue[$];

    integer pass_count = 0;
    integer fail_count = 0;

    function new(string name = "uart_scoreboard",
                 uvm_component parent = null);

        super.new(name, parent);

        expected_imp = new("expected_imp", this);

        actual_imp = new("actual_imp", this);

    endfunction

    function void write_exp(uart_transaction tr);

        expected_queue.push_back(tr.data);

        `uvm_info(
            "SCOREBOARD",
            $sformatf("Expected data = %02h", tr.data),
            UVM_MEDIUM
        )

        compare_data();

    endfunction

    function void write_act(uart_transaction tr);

        actual_queue.push_back(tr.data);

        `uvm_info(
            "SCOREBOARD",
            $sformatf("Actual data = %02h", tr.data),
            UVM_MEDIUM
        )

        compare_data();

    endfunction

    function void compare_data();

        bit [7:0] expected_data;
        bit [7:0] actual_data;

        while (
            expected_queue.size() > 0 &&
            actual_queue.size() > 0
        ) begin

            expected_data = expected_queue.pop_front();

            actual_data = actual_queue.pop_front();

            if (expected_data === actual_data) begin

                pass_count++;

                `uvm_info(
                    "SCOREBOARD",
                    $sformatf(
                        "PASS: Expected=%02h Actual=%02h",
                        expected_data,
                        actual_data
                    ),
                    UVM_LOW
                )

            end
            else begin

                fail_count++;

                `uvm_error(
                    "SCOREBOARD",
                    $sformatf(
                        "FAIL: Expected=%02h Actual=%02h",
                        expected_data,
                        actual_data
                    )
                )

            end

        end

    endfunction

    function void report_phase(uvm_phase phase);

        super.report_phase(phase);

        `uvm_info(
            "SUMMARY",
            $sformatf("PASS COUNT = %0d", pass_count),
            UVM_NONE
        )

        `uvm_info(
            "SUMMARY",
            $sformatf("FAIL COUNT = %0d", fail_count),
            UVM_NONE
        )

        if (
            expected_queue.size() != 0 ||
            actual_queue.size() != 0
        )
            `uvm_error(
                "SUMMARY",
                "Unmatched transactions remain in scoreboard"
            )

    endfunction

endclass
