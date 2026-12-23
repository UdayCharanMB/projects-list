class fsm_driver;

    virtual fsm_interface vif;

    mailbox #(fsm_transaction) gen2drv;

    function new(
        virtual fsm_interface vif,
        mailbox #(fsm_transaction) gen2drv
    );

        this.vif = vif;
        this.gen2drv = gen2drv;

    endfunction

    task run();

        fsm_transaction tr;

        $display("[DRIVER] Started");

        forever begin

            gen2drv.get(tr);

            // End-of-test marker
            if (tr.transaction_id == -1) begin

                @(negedge vif.clk);

                vif.done = 1;

                break;

            end

            @(negedge vif.clk);

            vif.rst = tr.rst;
            vif.din = tr.din;

            $display(
                "[DRIVER] ID=%0d RST=%0b DIN=%0b",
                tr.transaction_id,
                tr.rst,
                tr.din
            );

        end

        $display("[DRIVER] Completed");

    endtask

endclass
