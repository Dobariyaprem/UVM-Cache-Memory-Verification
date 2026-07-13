`timescale 1ns/1ps
`include "interface.sv"
`include "dut.sv"
`include "uvm_macros.svh"
import uvm_pkg::*;

class transaction extends uvm_sequence_item;

  ////////////// Inputs //////////////////

  rand bit        read;
  rand bit        write;
  rand bit [31:0] addr;
  rand bit [31:0] wdata;

  ////////////// Outputs /////////////////

       bit [31:0] rdata;
       bit        hit;

  ////////////////////////////////////////

  // Read and Write cannot be high together
  constraint rw_c {
    !(read && write);
  }

  ////////////////////////////////////////

  function new(string name = "transaction");
    super.new(name);
  endfunction

  ////////////////////////////////////////

  `uvm_object_utils_begin(transaction)

    `uvm_field_int(read , UVM_DEFAULT)
    `uvm_field_int(write, UVM_DEFAULT)

    `uvm_field_int(addr , UVM_HEX)
    `uvm_field_int(wdata, UVM_HEX)

    `uvm_field_int(rdata, UVM_HEX)
    `uvm_field_int(hit  , UVM_DEFAULT)

  `uvm_object_utils_end

endclass

  ////////////////////////////////////////

class generator extends uvm_sequence #(transaction);

  `uvm_object_utils(generator)

  transaction tr;

  // Constructor
  function new(string name = "generator");
    super.new(name);
  endfunction

  // Main task
  virtual task body();

    repeat(20)
    begin

      // Create transaction object
      tr = transaction::type_id::create("tr");

      // Request permission from sequencer
      start_item(tr);

      // Generate random transaction
      assert(tr.randomize());

      // Send transaction to driver
      finish_item(tr);

      // Display generated transaction
      `uvm_info("GEN",
      $sformatf("READ = %0b WRITE = %0b ADDR = %h WDATA = %h",
                 tr.read, tr.write, tr.addr, tr.wdata),
                 UVM_NONE);

    end

  endtask

endclass

  ////////////////////////////////////////

class driver extends uvm_driver #(transaction);

  `uvm_component_utils(driver)

  // Virtual Interface
  virtual cache_if vif;

  // Constructor
  function new(string name = "driver", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  // Build Phase
  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    if(!uvm_config_db #(virtual cache_if)::get(this, "", "vif", vif))
      `uvm_fatal("DRV", "Unable to access Virtual Interface");
  endfunction

  // Run Phase
  virtual task run_phase(uvm_phase phase);

    forever begin

      // Receive transaction from sequencer
      seq_item_port.get_next_item(req);

      // Drive inputs to DUT
      @(posedge vif.clk);

      vif.read  <= req.read;
      vif.write <= req.write;
      vif.addr  <= req.addr;
      vif.wdata <= req.wdata;

      // Wait for DUT to process
      @(posedge vif.clk);

      // Transaction completed
      seq_item_port.item_done();

      // Display driven transaction
      `uvm_info("DRIVER",
      $sformatf("READ=%0b WRITE=%0b ADDR=%h WDATA=%h",
                 req.read,
                 req.write,
                 req.addr,
                 req.wdata),
                 UVM_NONE);

    end

  endtask

endclass

  ////////////////////////////////////////

class monitor extends uvm_monitor;

  `uvm_component_utils(monitor)

  // Virtual Interface
  virtual cache_if vif;

  // Transaction Handle
  transaction tr;

  // Analysis Port
  uvm_analysis_port #(transaction) send;

  // Constructor
  function new(string name = "monitor", uvm_component parent = null);
    super.new(name, parent);

    send = new("send", this);
  endfunction

  // Build Phase
  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    // Create Transaction
    tr = transaction::type_id::create("tr");

    // Get Virtual Interface
    if(!uvm_config_db #(virtual cache_if)::get(this, "", "vif", vif))
      `uvm_fatal("MON", "Unable to access Virtual Interface");

  endfunction

  // Run Phase
  virtual task run_phase(uvm_phase phase);

    forever begin

      @(posedge vif.clk);

      // Capture DUT Signals
      tr.read  = vif.read;
      tr.write = vif.write;
      tr.addr  = vif.addr;
      tr.wdata = vif.wdata;

      tr.rdata = vif.rdata;
      tr.hit   = vif.hit;

      // Send transaction to Scoreboard
      send.write(tr);

      // Display Transaction
      `uvm_info("MONITOR",
      $sformatf("READ=%0b WRITE=%0b ADDR=%h WDATA=%h RDATA=%h HIT=%0b",
                 tr.read,
                 tr.write,
                 tr.addr,
                 tr.wdata,
                 tr.rdata,
                 tr.hit),
                 UVM_NONE);

    end

  endtask

endclass


  ////////////////////////////////////////

class scoreboard extends uvm_scoreboard;

  `uvm_component_utils(scoreboard)

  // Analysis Implementation Port
  uvm_analysis_imp #(transaction, scoreboard) recv;

  // Reference Model
  bit        valid[16];
  bit [25:0] tag_mem[16];
  bit [31:0] data_mem[16];

  bit [3:0]  index;
  bit [25:0] tag;

  // Constructor
  function new(string name = "scoreboard", uvm_component parent = null);
    super.new(name, parent);

    recv = new("recv", this);
  endfunction

  // Reset Reference Model
  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    foreach(valid[i]) begin
      valid[i]    = 0;
      tag_mem[i]  = 0;
      data_mem[i] = 0;
    end

  endfunction

  // Called automatically by Monitor
  virtual function void write(transaction tr);

    index = tr.addr[5:2];
    tag   = tr.addr[31:6];

    //-----------------------------------------
    // READ Operation
    //-----------------------------------------

    if(tr.read)
    begin

      if(valid[index] && tag_mem[index] == tag)
      begin

        if(tr.hit && tr.rdata == data_mem[index])
          `uvm_info("SCO", "READ HIT : PASS", UVM_NONE)
        else
          `uvm_error("SCO", "READ HIT : FAIL")

      end

      else
      begin

        if(!tr.hit)
          `uvm_info("SCO", "READ MISS : PASS", UVM_NONE)
        else
          `uvm_error("SCO", "READ MISS : FAIL")

        // Update Reference Cache
        valid[index]   = 1;
        tag_mem[index] = tag;
        data_mem[index]= 32'hDEADBEEF;

      end

    end

    //-----------------------------------------
    // WRITE Operation
    //-----------------------------------------

    else if(tr.write)
    begin

      if(valid[index] && tag_mem[index] == tag)
      begin

        if(tr.hit)
          `uvm_info("SCO", "WRITE HIT : PASS", UVM_NONE)
        else
          `uvm_error("SCO", "WRITE HIT : FAIL")

      end

      else
      begin

        if(!tr.hit)
          `uvm_info("SCO", "WRITE MISS : PASS", UVM_NONE)
        else
          `uvm_error("SCO", "WRITE MISS : FAIL")

        valid[index]   = 1;
        tag_mem[index] = tag;

      end

      // Update Data
      data_mem[index] = tr.wdata;

    end

  endfunction

endclass

  ////////////////////////////////////////

class agent extends uvm_agent;

  `uvm_component_utils(agent)

  // Component Handles
  driver drv;
  monitor mon;
  uvm_sequencer #(transaction) seqr;

  // Constructor
  function new(string name = "agent", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  // Build Phase
  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    // Create Components
    drv  = driver::type_id::create("drv", this);
    mon  = monitor::type_id::create("mon", this);
    seqr = uvm_sequencer #(transaction)::type_id::create("seqr", this);

  endfunction

  // Connect Phase
  virtual function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);

    // Connect Driver to Sequencer
    drv.seq_item_port.connect(seqr.seq_item_export);

  endfunction

endclass

  ////////////////////////////////////////

class env extends uvm_env;

  `uvm_component_utils(env)

  // Component Handles
  agent agt;
  scoreboard sco;

  // Constructor
  function new(string name = "env", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  // Build Phase
  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    // Create Agent
    agt = agent::type_id::create("agt", this);

    // Create Scoreboard
    sco = scoreboard::type_id::create("sco", this);

  endfunction

  // Connect Phase
  virtual function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);

    // Connect Monitor to Scoreboard
    agt.mon.send.connect(sco.recv);

  endfunction

endclass

  ////////////////////////////////////////

class test extends uvm_test;

  `uvm_component_utils(test)

  // Handles
  env e;
  generator gen;

  // Constructor
  function new(string name = "test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  // Build Phase
  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    // Create Environment
    e = env::type_id::create("e", this);

    // Create Generator (Sequence)
    gen = generator::type_id::create("gen");

  endfunction

  // Run Phase
  virtual task run_phase(uvm_phase phase);

    phase.raise_objection(this);

    // Start the sequence on the sequencer
    gen.start(e.agt.seqr);

    phase.drop_objection(this);

  endtask

endclass

  ////////////////////////////////////////

module tb_top;

  ////////////////////////////
  // Clock Generation
  ////////////////////////////

  bit clk = 0;

  always #5 clk = ~clk;

  ////////////////////////////
  // Interface Instance
  ////////////////////////////

  cache_if vif(clk);

  ////////////////////////////
  // DUT Instance
  ////////////////////////////

  cache_memory dut(

      .clk   (clk),
      .rst   (vif.rst),

      .read  (vif.read),
      .write (vif.write),

      .addr  (vif.addr),
      .wdata (vif.wdata),

      .rdata (vif.rdata),
      .hit   (vif.hit)

  );

  ////////////////////////////
  // Start UVM Test
  ////////////////////////////

  initial begin

    // Pass Interface to UVM Environment
    uvm_config_db #(virtual cache_if)::set(null, "*", "vif", vif);

    // Run Test
    run_test("test");

  end

endmodule