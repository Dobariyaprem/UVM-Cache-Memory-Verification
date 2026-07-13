`include "uvm_macros.svh"
import uvm_pkg::*;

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
