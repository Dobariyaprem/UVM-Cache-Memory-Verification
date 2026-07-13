`include "uvm_macros.svh"
import uvm_pkg::*;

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
