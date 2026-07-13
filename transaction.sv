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
