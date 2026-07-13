interface cache_if(input logic clk);

  // Reset
  logic rst;

  // Control Signals
  logic read;
  logic write;

  // Address and Data
  logic [31:0] addr;
  logic [31:0] wdata;
  logic [31:0] rdata;

  // Status
  logic hit;

endinterface