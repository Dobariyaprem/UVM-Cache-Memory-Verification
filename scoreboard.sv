`include "uvm_macros.svh"
import uvm_pkg::*;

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
