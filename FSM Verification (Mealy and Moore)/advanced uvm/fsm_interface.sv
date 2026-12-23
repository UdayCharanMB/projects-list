interface mealy_interface(input logic clk);


logic rst;
logic din;
logic mealy_out;

clocking drv_cb @(negedge clk);
output rst;
output din;
endclocking

clocking mon_cb @(negedge clk);
input rst;
input din;
input mealy_out;
endclocking

endinterface

interface moore_interface(input logic clk);

logic rst;
logic din;
logic moore_out;

clocking drv_cb @(negedge clk);
output rst;
output din;
endclocking

clocking mon_cb @(negedge clk);
input rst;
input din;
input moore_out;
endclocking

endinterface
