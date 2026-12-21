// program counter
// supports both relative and absolute jumps

module PC #(parameter D=12)(
  input  reset,                 // synchronous reset
         clk,
         start,                 
         exec_en,
         reljump_en,            // rel jump enable
         absjump_en,            // abs jump enable
  input  [D-1:0] target,        // how where to jump
  input  [7:0]   reg_offset,
  output logic [D-1:0] prog_ctr
);

  always_ff @(posedge clk or posedge reset) begin
    if (reset)
      prog_ctr <= '0;
    else if (exec_en) begin
      if (absjump_en)
        prog_ctr <= { {(D-8){1'b0}}, reg_offset };
      else if (reljump_en)
        prog_ctr <= prog_ctr + target;
      else
        prog_ctr <= prog_ctr + 1'b1;
    end
  end

endmodule
