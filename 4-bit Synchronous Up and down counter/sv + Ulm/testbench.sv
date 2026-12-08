`include "uvm_macros.svh"

package counter_pkg;
  import uvm_pkg::*;

  // ================= TRANSACTION =================
  class counter_txn extends uvm_sequence_item;
    `uvm_object_utils(counter_txn)
    
    // Inputs
    rand logic        rst_n;
    rand logic        load;
    rand logic        up_down;
    rand logic        enable;
    rand logic [3:0]  data_in;
    
    // Outputs (Observed from DUT)
    logic [3:0] count; 
    logic       tc; 
    logic       z;
    
    constraint c_ctrl {
      rst_n dist {1:=90, 0:=10}; 
      load dist {0:=70, 1:=30};
      enable dist {0:=30, 1:=70}; 
      up_down dist {0:=50, 1:=50};
    }
    
    function new(string name="counter_txn"); 
      super.new(name); 
    endfunction
  endclass

  // ================= SEQUENCE =================
  class counter_base_seq extends uvm_sequence #(counter_txn);
    `uvm_object_utils(counter_base_seq)
    function new(string name=""); super.new(name); endfunction
    
    task body();
      counter_txn txn;
      
      // 1. Reset Phase
      txn = counter_txn::type_id::create("txn");
      start_item(txn); 
      assert(txn.randomize() with { rst_n==0; enable==0; load==0; }); 
      finish_item(txn);
      
      // 2. Release Reset
      txn = counter_txn::type_id::create("txn");
      start_item(txn); 
      assert(txn.randomize() with { rst_n==1; enable==0; load==0; }); 
      finish_item(txn);
      
      // 3. Stimulus Phase
      repeat(20) begin
        txn = counter_txn::type_id::create("txn");
        start_item(txn); 
        assert(txn.randomize() with { rst_n==1; }); 
        finish_item(txn);
      end
      
      // 4. Drain Phase
      txn = counter_txn::type_id::create("txn");
      start_item(txn); 
      assert(txn.randomize() with { rst_n==1; enable==0; load==0; }); 
      finish_item(txn);
    endtask
  endclass

  // ================= DRIVER =================
  class counter_driver extends uvm_driver #(counter_txn);
    `uvm_component_utils(counter_driver)
    virtual counter_if vif;
    
    function new(string name, uvm_component parent); 
      super.new(name, parent); 
    endfunction
    
    function void build_phase(uvm_phase phase);
      super.build_phase(phase);
      if (!uvm_config_db#(virtual counter_if)::get(this, "", "vif", vif))
        `uvm_fatal("NOVIF", "Virtual interface not found")
    endfunction
    
    task run_phase(uvm_phase phase);
      counter_txn txn;
      
      // Initialize signals to safe defaults
      vif.rst_n   <= 1;
      vif.load    <= 0;
      vif.up_down <= 0;
      vif.enable  <= 0;
      vif.data_in <= 0;
      
      forever begin
        seq_item_port.get_next_item(txn);
        
        // Drive at negedge so inputs are stable for the DUT's posedge sampling
        @(negedge vif.clk);
        vif.rst_n   <= txn.rst_n;
        vif.load    <= txn.load;
        vif.up_down <= txn.up_down;
        vif.enable  <= txn.enable;
        vif.data_in <= txn.data_in;
        
        seq_item_port.item_done();
      end
    endtask
  endclass

  // ================= MONITOR (FIXED RACE CONDITION) =================
  class counter_monitor extends uvm_monitor;
    `uvm_component_utils(counter_monitor)
    virtual counter_if vif;
    uvm_analysis_port #(counter_txn) ap;
    
    function new(string name, uvm_component parent);
      super.new(name, parent); 
      ap = new("ap", this);
    endfunction
    
    function void build_phase(uvm_phase phase);
      super.build_phase(phase);
      if (!uvm_config_db#(virtual counter_if)::get(this, "", "vif", vif))
        `uvm_fatal("NOVIF", "Virtual interface not found")
    endfunction
    
    task run_phase(uvm_phase phase);
      counter_txn txn;
      logic        i_rst, i_load, i_ud, i_en; 
      logic [3:0]  i_din;
      
      forever begin
        // 1. Wait for posedge. At this exact moment, the Driver's NBA updates 
        // from the previous negedge have ALREADY completed. 
        // These are the exact inputs the DUT is sampling right now.
        @(posedge vif.clk);
        i_rst  = vif.rst_n; 
        i_load = vif.load; 
        i_ud   = vif.up_down;
        i_en   = vif.enable; 
        i_din  = vif.data_in;
        
        // 2. Wait for the DUT to compute and update its outputs (NBA region of posedge)
        #1; 
        
        // 3. Capture the resulting outputs
        txn = counter_txn::type_id::create("txn");
        txn.rst_n   = i_rst; 
        txn.load    = i_load; 
        txn.up_down = i_ud;
        txn.enable  = i_en; 
        txn.data_in = i_din;
        
        txn.count   = vif.count; 
        txn.tc      = vif.tc; 
        txn.z       = vif.z;
        
        ap.write(txn);
      end
    endtask
  endclass

  // ================= SCOREBOARD =================
  class counter_scoreboard extends uvm_scoreboard;
    `uvm_component_utils(counter_scoreboard)
    uvm_analysis_imp #(counter_txn, counter_scoreboard) ap;
    
    logic [3:0] ref_count; 
    int pass_cnt, fail_cnt;
    
    function new(string name, uvm_component parent);
      super.new(name, parent); 
      ap = new("ap", this); 
      ref_count = 0; 
      pass_cnt = 0; 
      fail_cnt = 0;
    endfunction
    
    function void write(counter_txn txn);
      logic [3:0] exp_cnt; 
      logic exp_tc, exp_z;
      
      // --- Reference Model Logic ---
      if (!txn.rst_n) begin
        ref_count = 0;
      end
      else if (txn.load) begin
        ref_count = txn.data_in;
      end
      else if (txn.enable) begin
        if (txn.up_down) begin
          ref_count = ref_count + 1;
        end else begin
          ref_count = ref_count - 1;
        end
      end
      // Else: Hold state (ref_count remains unchanged)
      
      exp_cnt = ref_count;
      
      // Calculate Expected Flags
      exp_tc  = (txn.up_down && ref_count == 4'hF) || (!txn.up_down && ref_count == 0);
      exp_z   = (ref_count == 0);
      
      // --- Comparison ---
      if (txn.count == exp_cnt && txn.tc == exp_tc && txn.z == exp_z) begin
        `uvm_info("SB_PASS", $sformatf("PASS | Exp:%0d tc=%0b z=%0b | Got:%0d tc=%0b z=%0b",
          exp_cnt, exp_tc, exp_z, txn.count, txn.tc, txn.z), UVM_MEDIUM); 
        pass_cnt++;
      end else begin
        `uvm_error("SB_FAIL", $sformatf("FAIL | Exp:%0d tc=%0b z=%0b | Got:%0d tc=%0b z=%0b",
          exp_cnt, exp_tc, exp_z, txn.count, txn.tc, txn.z)); 
        fail_cnt++;
      end
    endfunction
    
    function void report_phase(uvm_phase phase);
      `uvm_info("SB_REPORT", $sformatf("=== SCOREBOARD === Total:%0d PASS:%0d FAIL:%0d",
        pass_cnt + fail_cnt, pass_cnt, fail_cnt), UVM_NONE);
    endfunction
  endclass

  // ================= AGENT =================
  class counter_agent extends uvm_agent;
    `uvm_component_utils(counter_agent)
    counter_driver drv; 
    counter_monitor mon; 
    uvm_sequencer #(counter_txn) seqr;
    
    function new(string name, uvm_component parent); 
      super.new(name, parent); 
    endfunction
    
    function void build_phase(uvm_phase phase);
      super.build_phase(phase);
      mon = counter_monitor::type_id::create("mon", this);
      if (get_is_active() == UVM_ACTIVE) begin
        drv = counter_driver::type_id::create("drv", this);
        seqr = uvm_sequencer#(counter_txn)::type_id::create("seqr", this);
      end
    endfunction
    
    function void connect_phase(uvm_phase phase);
      if (get_is_active() == UVM_ACTIVE) 
        drv.seq_item_port.connect(seqr.seq_item_export);
    endfunction
  endclass

  // ================= ENV =================
  class counter_env extends uvm_env;
    `uvm_component_utils(counter_env)
    counter_agent agt; 
    counter_scoreboard sb;
    
    function new(string name, uvm_component parent); 
      super.new(name, parent); 
    endfunction
    
    function void build_phase(uvm_phase phase);
      super.build_phase(phase);
      agt = counter_agent::type_id::create("agt", this);
      sb  = counter_scoreboard::type_id::create("sb", this);
    endfunction
    
    function void connect_phase(uvm_phase phase); 
      agt.mon.ap.connect(sb.ap); 
    endfunction
  endclass

  // ================= TEST =================
  class counter_base_test extends uvm_test;
    `uvm_component_utils(counter_base_test)
    counter_env env;
    
    function new(string name, uvm_component parent); 
      super.new(name, parent); 
    endfunction
    
    function void build_phase(uvm_phase phase);
      super.build_phase(phase); 
      env = counter_env::type_id::create("env", this);
    endfunction
    
    task run_phase(uvm_phase phase);
      counter_base_seq seq;
      phase.raise_objection(this);
      seq = counter_base_seq::type_id::create("seq");
      seq.start(env.agt.seqr);
      #100; 
      phase.drop_objection(this);
    endtask
  endclass
endpackage

// ================= INTERFACE =================
interface counter_if (input logic clk);
  logic        rst_n, load, up_down, enable;
  logic [3:0]  data_in, count;
  logic        tc, z;
  
  clocking cb @(posedge clk);
    default input #1 output #1;
    output rst_n, load, up_down, enable, data_in;
    input  count, tc, z;
  endclocking
  
  modport DUT (input  clk, rst_n, load, up_down, enable, data_in,
               output count, tc, z);
endinterface

// ================= TOP =================
module tb_top;
  import uvm_pkg::*;
  import counter_pkg::*;
  
  bit clk = 1; 
  always #5 clk = ~clk;
  
  counter_if cif(clk);
  
  sync_updown_counter #(.N(4)) dut (
    .clk(cif.clk), 
    .rst_n(cif.rst_n), 
    .load(cif.load),
    .up_down(cif.up_down), 
    .enable(cif.enable), 
    .data_in(cif.data_in),
    .count(cif.count), 
    .tc(cif.tc), 
    .z(cif.z)
  );
  
  initial begin
    uvm_config_db#(virtual counter_if)::set(null, "*", "vif", cif);
    run_test("counter_base_test");
  end
endmodule
