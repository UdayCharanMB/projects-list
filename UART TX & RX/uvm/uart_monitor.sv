class uart_monitor extends uvm_monitor;


`uvm_component_utils(uart_monitor)

virtual uart_if vif;

uvm_analysis_port #(uart_transaction) actual_ap;

function new(string name = "uart_monitor",
uvm_component parent = null);

super.new(name, parent);

actual_ap = new("actual_ap", this);

endfunction

function void build_phase(uvm_phase phase);

super.build_phase(phase);

if (!uvm_config_db#(virtual uart_if)::get(
this, "", "vif", vif
))
`uvm_fatal("MONITOR", "Virtual interface not found")

endfunction

task run_phase(uvm_phase phase);

uart_transaction actual;

forever begin

@(posedge vif.clk);

if (!vif.rst && vif.rx_valid === 1'b1) begin

actual = uart_transaction::type_id::create(
"actual"
);

actual.data = vif.rx_data;

`uvm_info(
"MONITOR",
$sformatf("Received data = %02h", actual.data),
UVM_MEDIUM
)

// Send observed transaction
actual_ap.write(actual);

end

if (!vif.rst && vif.frame_error === 1'b1) begin

`uvm_error(
"MONITOR",
"UART framing error detected"
)

end

end

endtask

endclass
