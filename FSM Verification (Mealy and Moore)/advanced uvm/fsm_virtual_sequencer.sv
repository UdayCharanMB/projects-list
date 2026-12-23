class fsm_virtual_sequencer extends uvm_sequencer;


`uvm_component_utils(fsm_virtual_sequencer)

fsm_sequencer mealy_seqr;

fsm_sequencer moore_seqr;

function new(
string name = "fsm_virtual_sequencer",
uvm_component parent = null
);

super.new(name, parent);

endfunction

endclass
