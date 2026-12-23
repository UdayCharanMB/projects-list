
class fsm_virtual_sequence extends uvm_sequence;

    `uvm_object_utils(fsm_virtual_sequence)

    `uvm_declare_p_sequencer(fsm_virtual_sequencer)

    function new(string name = "fsm_virtual_sequence");

        super.new(name);

    endfunction

    task body();

        fsm_directed_sequence mealy_seq;

        fsm_directed_sequence moore_seq;

        mealy_seq =
            fsm_directed_sequence::type_id::create(
                "mealy_seq"
            );

        moore_seq =
            fsm_directed_sequence::type_id::create(
                "moore_seq"
            );

        `uvm_info(
            "VIRTUAL_SEQ",
            "Starting both FSM sequences",
            UVM_MEDIUM
        )

        fork

            mealy_seq.start(p_sequencer.mealy_seqr);

            moore_seq.start(p_sequencer.moore_seqr);

        join

        `uvm_info(
            "VIRTUAL_SEQ",
            "Both FSM sequences completed",
            UVM_MEDIUM
        )

    endtask

endclass
