class fifo_monitor extends uvm_monitor;


`uvm_component_utils(fifo_monitor)

virtual fifo_if vif;

uvm_analysis_port #(fifo_transaction) analysis_port;

function new(string name, uvm_component parent);
super.new(name, parent);

analysis_port =
new("analysis_port", this);
endfunction

function void build_phase(uvm_phase phase);
super.build_phase(phase);

if (!uvm_config_db#(virtual fifo_if)::get(
this, "", "vif", vif
))
`uvm_fatal("MON", "Virtual interface not found")

endfunction

task run_phase(uvm_phase phase);

fork

// Monitor write transactions
forever begin

@(posedge vif.wr_clk);

if (vif.rst_n && vif.wr_en && !vif.full) begin

fifo_transaction tr;

tr = fifo_transaction::type_id::create("wr_tr");

tr.wr_en = 1;
tr.rd_en = 0;
tr.data  = vif.din;

analysis_port.write(tr);

`uvm_info("MON",
$sformatf("WRITE DATA = %h", tr.data),
UVM_MEDIUM)

end

end

// Monitor read transactions
forever begin

@(posedge vif.rd_clk);

if (vif.rst_n && vif.rd_en && !vif.empty) begin

fifo_transaction tr;

tr = fifo_transaction::type_id::create("rd_tr");

#1;

tr.wr_en = 0;
tr.rd_en = 1;
tr.data  = vif.dout;

analysis_port.write(tr);

`uvm_info("MON",
$sformatf("READ DATA = %h", tr.data),
UVM_MEDIUM)

end

end

join

endtask

endclass
