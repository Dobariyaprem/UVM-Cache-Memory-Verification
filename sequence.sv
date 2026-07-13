`include "uvm_macros.svh"
import uvm_pkg::*;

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
