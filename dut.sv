module cache_memory(

    input clk,              // Clock signal
    input rst,              // Active-high reset

    input read,             // Read enable
    input write,            // Write enable

    input [31:0] addr,      // 32-bit address from CPU
    input [31:0] wdata,     // Data to be written into cache

    output reg [31:0] rdata,// Data read from cache
    output reg hit          // Indicates cache hit (1) or miss (0)

);

//////////////////////////////////////////////////////////////
// Cache Memory Organization
//////////////////////////////////////////////////////////////

// Valid bit for each cache line
reg valid [0:15];

// Stores 26-bit tag for each cache line
reg [25:0] tag_mem [0:15];

// Stores 32-bit data for each cache line
reg [31:0] data_mem [0:15];

//////////////////////////////////////////////////////////////
// Address Breakdown
// Address = {Tag[31:6], Index[5:2], Offset[1:0]}
//////////////////////////////////////////////////////////////

wire [3:0] index;       // Selects one of the 16 cache lines
wire [25:0] tag;        // Tag portion of the address

assign index = addr[5:2];
assign tag   = addr[31:6];

integer i;

//////////////////////////////////////////////////////////////
// Cache Controller
//////////////////////////////////////////////////////////////

always @(posedge clk or posedge rst)
begin

    //////////////////////////////////////////////////////////
    // Reset Logic
    //////////////////////////////////////////////////////////
    if(rst)
    begin

        // Clear every cache line
        for(i=0;i<16;i=i+1)
        begin
            valid[i]    <= 0;
            tag_mem[i]  <= 0;
            data_mem[i] <= 0;
        end

        rdata <= 0;
        hit   <= 0;

    end

    //////////////////////////////////////////////////////////
    // Normal Cache Operation
    //////////////////////////////////////////////////////////
    else
    begin

        // Default value
        hit <= 0;

        //////////////////////////////////////////////////////
        // READ Operation
        //////////////////////////////////////////////////////
        if(read)
        begin

            // Cache Hit:
            // Valid bit is set and stored tag matches input tag
            if(valid[index] && tag_mem[index] == tag)
            begin

                hit   <= 1;
                rdata <= data_mem[index];

            end

            // Cache Miss
            else
            begin

                hit <= 0;

                //////////////////////////////////////////////////
                // Dummy Memory Fill
                // (In a real cache, data would be fetched from
                // main memory. Here we simply store DEADBEEF.)
                //////////////////////////////////////////////////

                data_mem[index] <= 32'hDEADBEEF;

                // Update cache line
                tag_mem[index] <= tag;
                valid[index]   <= 1;

                // Return fetched data
                rdata <= 32'hDEADBEEF;

            end

        end

        //////////////////////////////////////////////////////
        // WRITE Operation
        //////////////////////////////////////////////////////
        else if(write)
        begin

            // Write Hit
            if(valid[index] && tag_mem[index] == tag)
            begin

                hit <= 1;

            end

            // Write Miss
            else
            begin

                hit <= 0;

                // Allocate new cache line
                valid[index]  <= 1;
                tag_mem[index] <= tag;

            end

            // Store incoming data into cache
            data_mem[index] <= wdata;

        end

    end

end

endmodule