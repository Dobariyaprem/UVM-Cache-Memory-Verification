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
