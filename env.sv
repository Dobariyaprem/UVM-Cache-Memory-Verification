`include "uvm_macros.svh"
import uvm_pkg::*;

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
