class fsm_driver extends uvm_driver #(fsm_transaction);

    `uvm_component_utils(fsm_driver)

    virtual fsm_interface vif;

function new(
        string name = "fsm_driver",
        uvm_component parent = null
    );

        super.new(name, parent);

    endfunction

    function void build_phase(uvm_phase phase);

        super.build_phase(phase);

if (!uvm_config_db#(virtual fsm_interface)::get(
            this, "", "vif", vif
        ))

            `uvm_fatal("DRIVER", "Virtual interface not found")

    endfunction

    task run_phase(uvm_phase phase);

        fsm_transaction tr;

        `uvm_info("DRIVER", "Driver started", UVM_MEDIUM)

        forever begin

            seq_item_port.get_next_item(tr);

// Drive input on falling clock edge
            @(negedge vif.clk);

vif.rst = tr.rst;
            vif.din = tr.din;

`uvm_info(
                "DRIVER",
                $sformatf("Driving DIN=%0b RST=%0b", tr.din, tr.rst),
                UVM_MEDIUM
            )

            seq_item_port.item_done();

        end

    endtask

endclass
