
class uart_driver extends uvm_driver #(uart_transaction);

    `uvm_component_utils(uart_driver)

    virtual uart_if vif;

    // Sends expected transactions to scoreboard
    uvm_analysis_port #(uart_transaction) expected_ap;

    function new(string name = "uart_driver",
                 uvm_component parent = null);

        super.new(name, parent);

        expected_ap = new("expected_ap", this);

    endfunction

    function void build_phase(uvm_phase phase);

        super.build_phase(phase);

        if (!uvm_config_db#(virtual uart_if)::get(
            this, "", "vif", vif
        ))
            `uvm_fatal("DRIVER", "Virtual interface not found")

    endfunction

    task run_phase(uvm_phase phase);

        uart_transaction expected;

        vif.tx_start = 1'b0;
        vif.tx_data  = 8'h00;

        wait(vif.rst == 1'b0);

        forever begin

            // Get transaction from sequencer
            seq_item_port.get_next_item(req);

            // Wait for a clock edge
            @(negedge vif.clk);

            // Apply input data
            vif.tx_data  = req.data;
            vif.tx_start = 1'b1;

            // Deassert start signal
            @(negedge vif.clk);

            vif.tx_start = 1'b0;

            // Wait until DUT accepts transaction
            wait(vif.tx_busy === 1'b1);

            // Create independent expected transaction
            expected = uart_transaction::type_id::create(
                "expected"
            );

            expected.data = req.data;

            // Send expected data to scoreboard
            expected_ap.write(expected);

            `uvm_info(
                "DRIVER",
                $sformatf("Transmitting data = %02h", req.data),
                UVM_MEDIUM
            )

            // Wait for transmission completion
            wait(vif.tx_done === 1'b1);

            @(negedge vif.clk);

            // Complete sequence item
            seq_item_port.item_done();

        end

    endtask

endclass
