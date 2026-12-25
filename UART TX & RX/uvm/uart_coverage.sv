
class uart_coverage extends uvm_subscriber #(uart_transaction);

    `uvm_component_utils(uart_coverage)

    bit [7:0] data_sample;

    covergroup uart_cg;

        DATA_PATTERN: coverpoint data_sample {

            bins all_zero = {8'h00};

            bins all_one = {8'hFF};

            bins alternating_1 = {8'h55};

            bins alternating_2 = {8'hAA};

            bins other_data = default;

        }

    endgroup

    function new(string name = "uart_coverage",
                 uvm_component parent = null);

        super.new(name, parent);

        uart_cg = new();

    endfunction

    function void write(uart_transaction t);

        data_sample = t.data;

        uart_cg.sample();

        `uvm_info(
            "COVERAGE",
            $sformatf(
                "Coverage sampled for data = %02h",
                data_sample
            ),
            UVM_LOW
        )

    endfunction

    function void report_phase(uvm_phase phase);

        super.report_phase(phase);

        `uvm_info(
            "COVERAGE",
            $sformatf(
                "Functional coverage = %0.2f%%",
                uart_cg.get_coverage()
            ),
            UVM_NONE
        )

    endfunction

endclass
