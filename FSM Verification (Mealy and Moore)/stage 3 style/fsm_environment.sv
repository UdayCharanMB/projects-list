class fsm_environment;

    virtual fsm_interface vif;

    mailbox #(fsm_transaction) gen2drv;
    mailbox #(fsm_transaction) mon2scb;

    fsm_generator  gen;
    fsm_driver     drv;
    fsm_monitor    mon;
    fsm_scoreboard scb;

    function new(virtual fsm_interface vif);

        this.vif = vif;

        gen2drv = new();
        mon2scb = new();

        gen = new(gen2drv);

        drv = new(vif, gen2drv);

        mon = new(vif, mon2scb);

        scb = new(mon2scb);

    endfunction

    task run();

        $display("\n================================");
        $display("FSM VERIFICATION ENVIRONMENT");
        $display("================================\n");

        fork

            gen.run();

            drv.run();

            mon.run();

            scb.run();

        join

        $display("\nENVIRONMENT EXECUTION COMPLETED");

    endtask

endclass
