class fifo_driver extends uvm_driver #(fifo_transaction);


`uvm_component_utils(fifo_driver)

virtual fifo_if vif;

function new(string name, uvm_component parent);
super.new(name, parent);
endfunction

function void build_phase(uvm_phase phase);
super.build_phase(phase);

if (!uvm_config_db#(virtual fifo_if)::get(
this, "", "vif", vif
))
`uvm_fatal("DRV", "Virtual interface not found")

endfunction
