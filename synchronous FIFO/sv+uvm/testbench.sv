`timescale 1ns/1ps

//============================================================
// 1. FIFO INTERFACE
//============================================================

interface fifo_intf(input logic clk);
  logic rst_n;
  logic wr_en;
  logic rd_en;
  logic [7:0] din;
  logic [7:0] dout;
  logic full;
  logic empty;
endinterface


//============================================================
// 2. FIFO DUT - DESIGN UNDER TEST
//============================================================

module fifo_dut #(
  parameter DATA_WIDTH = 8,
  parameter FIFO_DEPTH = 16,
  parameter ADDR_WIDTH = $clog2(FIFO_DEPTH)
)(
  input logic clk,
  input logic rst_n,
  input logic wr_en,
  input logic rd_en,
  input logic [DATA_WIDTH-1:0] din,

  output logic [DATA_WIDTH-1:0] dout,
  output logic full,
  output logic empty
);

  logic [DATA_WIDTH-1:0] mem [0:FIFO_DEPTH-1];

  logic [ADDR_WIDTH-1:0] wr_ptr;
  logic [ADDR_WIDTH-1:0] rd_ptr;

  logic [$clog2(FIFO_DEPTH+1)-1:0] count;

  logic wr_accept;
  logic rd_accept;

  assign full  = (count == FIFO_DEPTH);
  assign empty = (count == 0);

  assign wr_accept = wr_en && !full;
  assign rd_accept = rd_en && !empty;

  always_ff @(posedge clk) begin
    if (!rst_n) begin
      wr_ptr <= '0;
      rd_ptr <= '0;
      count  <= '0;
      dout   <= '0;
    end
    else begin
      if (wr_accept) begin
        mem[wr_ptr] <= din;
        wr_ptr <= wr_ptr + 1'b1;
      end

      if (rd_accept) begin
        dout <= mem[rd_ptr];
        rd_ptr <= rd_ptr + 1'b1;
      end

      case ({wr_accept, rd_accept})
        2'b10: count <= count + 1'b1;
        2'b01: count <= count - 1'b1;
        default: count <= count;
      endcase
    end
  end

  //==========================================================
  // 3. RTL ASSERTIONS
  //==========================================================

  property p_full;
    @(posedge clk)
    disable iff (!rst_n)
    full |-> (count == FIFO_DEPTH);
  endproperty

  assert property(p_full)
    else $error("FIFO FULL assertion failed");


  property p_empty;
    @(posedge clk)
    disable iff (!rst_n)
    empty |-> (count == 0);
  endproperty

  assert property(p_empty)
    else $error("FIFO EMPTY assertion failed");


  property p_count_limit;
    @(posedge clk)
    disable iff (!rst_n)
    (count <= FIFO_DEPTH);
  endproperty

  assert property(p_count_limit)
    else $error("FIFO COUNT LIMIT violated");


  property p_no_write_full;
    @(posedge clk)
    disable iff (!rst_n)
    full |-> !wr_accept;
  endproperty

  assert property(p_no_write_full)
    else $error("Write accepted while FIFO full");


  property p_no_read_empty;
    @(posedge clk)
    disable iff (!rst_n)
    empty |-> !rd_accept;
  endproperty

  assert property(p_no_read_empty)
    else $error("Read accepted while FIFO empty");

endmodule


//============================================================
// 4. UVM PACKAGE
//============================================================

package fifo_pkg;

  import uvm_pkg::*;
  `include "uvm_macros.svh"

  localparam int DATA_WIDTH = 8;
  localparam int FIFO_DEPTH = 16;


  //==========================================================
  // 5. TRANSACTION CLASS
  //==========================================================

  class fifo_transaction extends uvm_sequence_item;

    rand bit wr_en;
    rand bit rd_en;
    rand bit [DATA_WIDTH-1:0] din;

    bit [DATA_WIDTH-1:0] dout;
    bit full;
    bit empty;
    bit wr_accept;
    bit rd_accept;
    bit reset_seen;

    `uvm_object_utils_begin(fifo_transaction)
      `uvm_field_int(wr_en, UVM_ALL_ON)
      `uvm_field_int(rd_en, UVM_ALL_ON)
      `uvm_field_int(din, UVM_ALL_ON)
      `uvm_field_int(dout, UVM_ALL_ON)
      `uvm_field_int(full, UVM_ALL_ON)
      `uvm_field_int(empty, UVM_ALL_ON)
      `uvm_field_int(wr_accept, UVM_ALL_ON)
      `uvm_field_int(rd_accept, UVM_ALL_ON)
      `uvm_field_int(reset_seen, UVM_ALL_ON)
    `uvm_object_utils_end

    function new(string name = "fifo_transaction");
      super.new(name);
    endfunction

  endclass


  //==========================================================
  // 6. SEQUENCE
  //==========================================================

  class fifo_sequence extends uvm_sequence #(fifo_transaction);

    `uvm_object_utils(fifo_sequence)

    function new(string name = "fifo_sequence");
      super.new(name);
    endfunction

    task send_item(bit w, bit r, bit [7:0] data);
      fifo_transaction tr;
      tr = fifo_transaction::type_id::create("tr");
      start_item(tr);
      tr.wr_en = w;
      tr.rd_en = r;
      tr.din   = data;
      finish_item(tr);
    endtask

    task body();
      fifo_transaction tr;

      `uvm_info("SEQUENCE", "FIFO sequence started", UVM_LOW)

      // PHASE 1: Fill FIFO
      `uvm_info("SEQUENCE", "FILL FIFO", UVM_MEDIUM)
      for (int i = 0; i < FIFO_DEPTH; i++)
        send_item(1, 0, i);

      // PHASE 2: Overflow attempts
      `uvm_info("SEQUENCE", "OVERFLOW TEST", UVM_MEDIUM)
      repeat (4)
        send_item(1, 0, 8'hAA);

      // PHASE 3: Drain FIFO
      `uvm_info("SEQUENCE", "DRAIN FIFO", UVM_MEDIUM)
      for (int i = 0; i < FIFO_DEPTH; i++)
        send_item(0, 1, 0);

      // PHASE 4: Underflow attempts
      `uvm_info("SEQUENCE", "UNDERFLOW TEST", UVM_MEDIUM)
      repeat (4)
        send_item(0, 1, 0);

      // PHASE 5: Simultaneous read/write
      `uvm_info("SEQUENCE", "SIMULTANEOUS TEST", UVM_MEDIUM)
      repeat (20)
        send_item(1, 1, $urandom_range(0,255));

      // PHASE 6: Constrained-random testing
      `uvm_info("SEQUENCE", "RANDOM TESTING", UVM_MEDIUM)
      repeat (500) begin
        tr = fifo_transaction::type_id::create("random_tr");
        start_item(tr);
        if (!tr.randomize()) begin
          `uvm_error("RANDOM", "Transaction randomization failed")
        end
        finish_item(tr);
      end

      // PHASE 7: Final drain
      repeat (FIFO_DEPTH)
        send_item(0, 1, 0);

      `uvm_info("SEQUENCE", "FIFO sequence completed", UVM_LOW)
    endtask

  endclass


  //==========================================================
  // 7. SEQUENCER
  //==========================================================

  class fifo_sequencer extends uvm_sequencer #(fifo_transaction);
    `uvm_component_utils(fifo_sequencer)
    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction
  endclass


  //==========================================================
  // 8. DRIVER
  //==========================================================

  class fifo_driver extends uvm_driver #(fifo_transaction);
    `uvm_component_utils(fifo_driver)
    virtual fifo_intf vif;

    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
      super.build_phase(phase);
      if (!uvm_config_db #(virtual fifo_intf)::get(this, "", "vif", vif))
        `uvm_fatal("DRIVER", "Virtual interface not found")
    endfunction

    task run_phase(uvm_phase phase);
      fifo_transaction tr;

      vif.wr_en = 0;
      vif.rd_en = 0;
      vif.din   = 0;

      wait(vif.rst_n === 1'b1);

      forever begin
        seq_item_port.get_next_item(tr);
        @(negedge vif.clk);
        vif.wr_en <= tr.wr_en;
        vif.rd_en <= tr.rd_en;
        vif.din   <= tr.din;
        @(posedge vif.clk);
        seq_item_port.item_done();
      end
    endtask
  endclass


  //==========================================================
  // 9. MONITOR
  //==========================================================

  class fifo_monitor extends uvm_monitor;
    `uvm_component_utils(fifo_monitor)
    virtual fifo_intf vif;
    uvm_analysis_port #(fifo_transaction) analysis_port;

    function new(string name, uvm_component parent);
      super.new(name, parent);
      analysis_port = new("analysis_port", this);
    endfunction

    function void build_phase(uvm_phase phase);
      super.build_phase(phase);
      if (!uvm_config_db #(virtual fifo_intf)::get(this, "", "vif", vif))
        `uvm_fatal("MONITOR", "Virtual interface not found")
    endfunction

    task run_phase(uvm_phase phase);
      fifo_transaction tr;

      forever begin
        @(posedge vif.clk);
        tr = fifo_transaction::type_id::create("mon_tr");
        tr.reset_seen = !vif.rst_n;

        if (tr.reset_seen) begin
          tr.wr_en = 0;
          tr.rd_en = 0;
          tr.wr_accept = 0;
          tr.rd_accept = 0;
        end
        else begin
          tr.wr_en = vif.wr_en;
          tr.rd_en = vif.rd_en;
          tr.din   = vif.din;
          tr.full  = vif.full;
          tr.empty = vif.empty;
          tr.wr_accept = vif.wr_en && !vif.full;
          tr.rd_accept = vif.rd_en && !vif.empty;
        end

        #1step; // Allow registered DUT output to update
        tr.dout = vif.dout;

        analysis_port.write(tr);
      end
    endtask
  endclass


  //==========================================================
  // 10. SCOREBOARD
  //==========================================================

  class fifo_scoreboard extends uvm_scoreboard;
    `uvm_component_utils(fifo_scoreboard)

    uvm_analysis_imp #(fifo_transaction, fifo_scoreboard) analysis_export;
    bit [DATA_WIDTH-1:0] expected_queue[$];

    int unsigned total_writes;
    int unsigned total_reads;
    int unsigned total_errors;

    function new(string name, uvm_component parent);
      super.new(name, parent);
      analysis_export = new("analysis_export", this);
    endfunction

    function void build_phase(uvm_phase phase);
      super.build_phase(phase);
      total_writes = 0;
      total_reads  = 0;
      total_errors = 0;
    endfunction

    function void write(fifo_transaction tr);
      bit [DATA_WIDTH-1:0] expected_data;

      if (tr.reset_seen) begin
        expected_queue.delete();
        `uvm_info("SCOREBOARD", "Reference model reset", UVM_MEDIUM)
      end
      else begin
        if (tr.full !== (expected_queue.size() == FIFO_DEPTH)) begin
          `uvm_error("SCOREBOARD", "FULL flag mismatch")
          total_errors++;
        end

        if (tr.empty !== (expected_queue.size() == 0)) begin
          `uvm_error("SCOREBOARD", "EMPTY flag mismatch")
          total_errors++;
        end

        if (tr.rd_accept) begin
          if (expected_queue.size() == 0) begin
            `uvm_error("SCOREBOARD", "Unexpected FIFO read")
            total_errors++;
          end
          else begin
            expected_data = expected_queue.pop_front();
            total_reads++;
            if (tr.dout !== expected_data) begin
              `uvm_error("SCOREBOARD", $sformatf("DATA MISMATCH Expected=%0h Actual=%0h", expected_data, tr.dout))
              total_errors++;
            end
            else begin
              `uvm_info("SCOREBOARD", $sformatf("READ PASS Data=%0h", tr.dout), UVM_HIGH)
            end
          end
        end

        if (tr.wr_accept) begin
          if (expected_queue.size() >= FIFO_DEPTH) begin
            `uvm_error("SCOREBOARD", "Unexpected FIFO write")
            total_errors++;
          end
          else begin
            expected_queue.push_back(tr.din);
            total_writes++;
            `uvm_info("SCOREBOARD", $sformatf("WRITE Data=%0h", tr.din), UVM_HIGH)
          end
        end
      end
    endfunction

    function void report_phase(uvm_phase phase);
      super.report_phase(phase);
      `uvm_info("SCOREBOARD", "====================================", UVM_LOW)
      `uvm_info("SCOREBOARD", $sformatf("TOTAL WRITES : %0d", total_writes), UVM_LOW)
      `uvm_info("SCOREBOARD", $sformatf("TOTAL READS  : %0d", total_reads), UVM_LOW)
      `uvm_info("SCOREBOARD", $sformatf("TOTAL ERRORS : %0d", total_errors), UVM_LOW)
      `uvm_info("SCOREBOARD", $sformatf("REMAINING DATA: %0d", expected_queue.size()), UVM_LOW)
      
      if (total_errors == 0)
        `uvm_info("SCOREBOARD", "FIFO VERIFICATION PASSED", UVM_LOW)
      else
        `uvm_error("SCOREBOARD", "FIFO VERIFICATION FAILED")
    endfunction
  endclass


  //==========================================================
  // 11. FUNCTIONAL COVERAGE
  //==========================================================

  class fifo_coverage extends uvm_subscriber #(fifo_transaction);
    `uvm_component_utils(fifo_coverage)

    bit cov_wr;
    bit cov_rd;
    bit cov_full;
    bit cov_empty;
    bit cov_simultaneous;

    covergroup fifo_cg;
      option.per_instance = 1;

      cp_wr: coverpoint cov_wr {
        bins write_off = {0};
        bins write_on  = {1};
      }
      cp_rd: coverpoint cov_rd {
        bins read_off = {0};
        bins read_on  = {1};
      }
      cp_full: coverpoint cov_full {
        bins not_full = {0};
        bins full_state = {1};
      }
      cp_empty: coverpoint cov_empty {
        bins not_empty = {0};
        bins empty_state = {1};
      }
      cp_simultaneous: coverpoint cov_simultaneous {
        bins no_simultaneous = {0};
        bins simultaneous = {1};
      }

      operation_cross: cross cp_wr, cp_rd;
      status_cross: cross cp_full, cp_empty;
    endgroup

    function new(string name, uvm_component parent);
      super.new(name, parent);
      fifo_cg = new();
    endfunction

    function void write(fifo_transaction tr);
      if (tr.reset_seen) return;

      cov_wr = tr.wr_en;
      cov_rd = tr.rd_en;
      cov_full = tr.full;
      cov_empty = tr.empty;
      cov_simultaneous = tr.wr_en && tr.rd_en;

      fifo_cg.sample();
    endfunction

    function void report_phase(uvm_phase phase);
      super.report_phase(phase);
      `uvm_info("COVERAGE", $sformatf("FIFO FUNCTIONAL COVERAGE = %0.2f%%", fifo_cg.get_coverage()), UVM_LOW)
    endfunction
  endclass


  //==========================================================
  // 12. AGENT
  //==========================================================

  class fifo_agent extends uvm_agent;
    `uvm_component_utils(fifo_agent)

    fifo_sequencer sequencer;
    fifo_driver driver;
    fifo_monitor monitor;

    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
      super.build_phase(phase);
      sequencer = fifo_sequencer::type_id::create("sequencer", this);
      driver = fifo_driver::type_id::create("driver", this);
      monitor = fifo_monitor::type_id::create("monitor", this);
    endfunction

    function void connect_phase(uvm_phase phase);
      super.connect_phase(phase);
      driver.seq_item_port.connect(sequencer.seq_item_export);
    endfunction
  endclass


  //==========================================================
  // 13. ENVIRONMENT
  //==========================================================

  class fifo_env extends uvm_env;
    `uvm_component_utils(fifo_env)

    fifo_agent agent;
    fifo_scoreboard scoreboard;
    fifo_coverage coverage;

    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
      super.build_phase(phase);
      agent = fifo_agent::type_id::create("agent", this);
      scoreboard = fifo_scoreboard::type_id::create("scoreboard", this);
      coverage = fifo_coverage::type_id::create("coverage", this);
    endfunction

    function void connect_phase(uvm_phase phase);
      super.connect_phase(phase);
      agent.monitor.analysis_port.connect(scoreboard.analysis_export);
      agent.monitor.analysis_port.connect(coverage.analysis_export);
    endfunction
  endclass


  //==========================================================
  // 14. UVM TEST
  //==========================================================

  class fifo_test extends uvm_test;
    `uvm_component_utils(fifo_test)

    fifo_env env;

    function new(string name, uvm_component parent);
      super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
      super.build_phase(phase);
      env = fifo_env::type_id::create("env", this);
    endfunction

    task run_phase(uvm_phase phase);
      fifo_sequence seq;

      phase.raise_objection(this);
      seq = fifo_sequence::type_id::create("seq");
      `uvm_info("TEST", "Starting FIFO UVM Test", UVM_LOW)
      seq.start(env.agent.sequencer);
      `uvm_info("TEST", "FIFO UVM Test Completed", UVM_LOW)
      phase.drop_objection(this);
    endtask
  endclass

endpackage


//============================================================
// 15. TOP MODULE
//============================================================

module tb_top;

  import uvm_pkg::*;
  import fifo_pkg::*;

  bit clk = 0;
  always #5 clk = ~clk;

  fifo_intf intf(clk);

  // DUT instantiation
  fifo_dut #(
    .DATA_WIDTH(8),
    .FIFO_DEPTH(16)
  ) dut (
    .clk(clk),
    .rst_n(intf.rst_n),
    .wr_en(intf.wr_en),
    .rd_en(intf.rd_en),
    .din(intf.din),
    .dout(intf.dout),
    .full(intf.full),
    .empty(intf.empty)
  );

  // Reset generation
  initial begin
    intf.rst_n = 0;
    intf.wr_en = 0;
    intf.rd_en = 0;
    intf.din   = 0;

    repeat (4) @(posedge clk);
    @(negedge clk);
    intf.rst_n = 1;
  end

  // UVM configuration and test start
  initial begin
    uvm_config_db #(virtual fifo_intf)::set(null, "*", "vif", intf);
    run_test("fifo_test");
  end

  // Simulation timeout
  initial begin
    #20000;
    $fatal(1, "Simulation timeout");
  end

endmodule
