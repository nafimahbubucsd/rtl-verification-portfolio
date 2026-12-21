module ACS		                        // add-compare-select
(
   input       path_0_valid,
   input       path_1_valid,
   input [1:0] path_0_bmc,	            // branch metric computation
   input [1:0] path_1_bmc,				
   input [7:0] path_0_pmc,				// path metric computation
    input [7:0] path_1_pmc,

   output logic        selection,
   output logic        valid_o,
   output logic [7:0]  path_cost);  

   wire  [7:0] path_cost_0;			   // branch metric + path metric
   wire  [7:0] path_cost_1;

   assign path_cost_0 = path_0_pmc + path_0_bmc;
  
    assign path_cost_1 = path_1_pmc + path_1_bmc;

   always_comb begin
      valid_o = path_0_valid | path_1_valid;
      if (!path_0_valid && !path_1_valid) begin
         selection = 0;
         path_cost = 0;
      end
     
      else if (!path_0_valid) begin
         selection = 1;
         path_cost = path_cost_1;
        
      end
      else if (!path_1_valid) begin
         selection = 0;
         path_cost = path_cost_0;
        
      end
      else begin
         selection = (path_cost_0 > path_cost_1) ? 1 : 0;
        
         path_cost = selection ? path_cost_1 : path_cost_0;
      end
     
   end

/* Fill in the guts per ACS instructions
*/

endmodule
