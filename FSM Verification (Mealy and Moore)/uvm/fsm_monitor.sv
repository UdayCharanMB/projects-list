class fsm_monitor extends uvm_monitor;

    `uvm_component_utils(fsm_monitor)

    virtual fsm_interface vif;

    uvm_analysis_port #(fsm_transaction) ap;

function new(
        string name = "fsm_monitor",
        uvm_component parent = null
    );

        super.new(name, parent);

        ap = new("ap", this);

    endfunction

    function void build_phase(uvm_phase phase);

        super.build_phase(phase);

if (!uvm_config_db#(virtual fsm_interface)::get(
            this, "", "vif", vif
        ))

            `uvm_fatal("MONITOR", "Virtual interface not found")

    endfunction

    task run_phase(uvm_phase phase);

        fsm_transaction tr;

        `uvm_info("MONITOR", "Monitor started", UVM_MEDIUM)

        forever begin

// Wait for input to settle after driver activity
            @(negedge vif.clk);

            #1;

            tr = fsm_transaction::type_id::create("tr");

tr.rst = vif.rst;
            tr.din = vif.din;

// Mealy output is checked before the active edge
            tr.mealy_out = vif.mealy_out;

// Moore output is checked after state update
            @(posedge vif.clk);

            #1;

            tr.moore_out = vif.moore_out;

`uvm_info(
                "MONITOR",
                $sformatf(
                    "DIN=%0b RST=%0b MEALY=%0b MOORE=%0b",
                    tr.din,
                    tr.rst,
                    tr.mealy_out,
                    tr.moore_out
                ),
                UVM_MEDIUM
            )

            ap.write(tr);

        end

    endtask

endclass
