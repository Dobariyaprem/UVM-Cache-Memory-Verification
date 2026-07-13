`include "uvm_macros.svh"
import uvm_pkg::*;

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
