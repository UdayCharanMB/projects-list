class fsm_monitor;

    virtual fsm_interface vif;

    mailbox #(fsm_transaction) mon2scb;

    function new(
        virtual fsm_interface vif,
        mailbox #(fsm_transaction) mon2scb
    );

        this.vif = vif;
        this.mon2scb = mon2scb;

    endfunction

    task run();

        fsm_transaction tr;

        $display("[MONITOR] Started");

        forever begin

            @(negedge vif.clk);

            #1;

            if (vif.done) begin

                tr = new();

                tr.transaction_id = -1;

                mon2scb.put(tr);

                break;

            end

            tr = new();

            tr.rst = vif.rst;
            tr.din = vif.din;

            // Capture Mealy combinational output
            tr.mealy_out = vif.mealy_out;

            // Capture Moore output after state update
            @(posedge vif.clk);

            #1;

            tr.moore_out = vif.moore_out;

            mon2scb.put(tr);

        end

        $display("[MONITOR] Completed");

    endtask

endclass
