// 8-bit wide, 256-word (byte) deep memory array
module data_mem (
  input[7:0] dat_in,
  input      clk, reset,
  input      wr_en,	          // write enable
  input[7:0] addr,		      // address pointer
  output logic[7:0] dat_out);

  logic[7:0] mem_core[256];       // 2-dim array  8 wide  256 deep

// reads are combinational; no enable or clock required
  assign dat_out = mem_core[addr];

// writes are sequential (clocked) -- occur on stores or pushes 
  always_ff @(posedge clk)
    if(reset) begin
      for (int i=0; i<256; i++) mem_core[i] <= 8'h00;
    end else if(wr_en)				  // wr_en usually = 0; = 1 		
      mem_core[addr] <= dat_in; 

endmodule
