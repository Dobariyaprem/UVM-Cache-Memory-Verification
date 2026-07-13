`include "uvm_macros.svh"
import uvm_pkg::*;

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
