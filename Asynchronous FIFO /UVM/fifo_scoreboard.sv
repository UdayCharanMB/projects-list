class fifo_scoreboard extends uvm_scoreboard;


`uvm_component_utils(fifo_scoreboard)

uvm_analysis_imp #(fifo_transaction,
fifo_scoreboard) analysis_export;

logic [7:0] expected_queue[$];

integer pass_count;
integer fail_count;

function new(string name, uvm_component parent);
super.new(name, parent);

analysis_export =
new("analysis_export", this);

pass_count = 0;
fail_count = 0;
endfunction

function void write(fifo_transaction tr);

logic [7:0] expected_data;

// Write transaction
if (tr.wr_en) begin

expected_queue.push_back(tr.data);

`uvm_info("SCB",
$sformatf("EXPECTED DATA STORED: %h", tr.data),
UVM_MEDIUM)

end

// Read transaction
else if (tr.rd_en) begin

if (expected_queue.size() == 0) begin

fail_count++;

`uvm_error("SCB",
"Unexpected read: expected queue is empty")

end
else begin

expected_data = expected_queue.pop_front();

if (tr.data === expected_data) begin

pass_count++;

`uvm_info("SCB",
$sformatf(
"PASS: Expected=%h Actual=%h",
expected_data, tr.data
),
UVM_MEDIUM)

end
else begin

fail_count++;

`uvm_error("SCB",
$sformatf(
"FAIL: Expected=%h Actual=%h",
expected_data, tr.data
))

end

end

end

endfunction

function void report_phase(uvm_phase phase);

super.report_phase(phase);

`uvm_info("SCB",
$sformatf("PASS COUNT = %0d", pass_count),
UVM_NONE)

`uvm_info("SCB",
$sformatf("FAIL COUNT = %0d", fail_count),
UVM_NONE)

if (fail_count != 0)
`uvm_error("SCB", "FIFO VERIFICATION FAILED")

if (expected_queue.size() != 0)
`uvm_error("SCB", "Expected queue not empty")

endfunction

endclass
