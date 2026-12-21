// control decoder
module Control(
  input  [8:0] instr,    // full machine code
  output logic RegDst, Branch, RegJump, MemtoReg, MemWrite, ALUSrc, RegWrite,
  output logic [3:0] ALUOp,   // for up to 16 ALU operations
  output logic done
);

  always_comb begin
    // defaults
    RegDst   = 1'b0;
    Branch   = 1'b0;
    RegJump  = 1'b0;
    MemWrite = 1'b0;
    ALUSrc   = 1'b0;
    RegWrite = 1'b1;
    MemtoReg = 1'b0;
    done     = 1'b0;
    ALUOp    = instr[7:4];

    unique case (instr[7:4])
      4'b1111: begin
        // BZ rel4
        Branch   = 1'b1;
        RegWrite = 1'b0;
      end

      4'b1011: begin
        // JMP Rx
        Branch   = 1'b1;
        RegJump  = 1'b1;
        RegWrite = 1'b0;
        if (instr[3:0] == 4'b0000)
          done = 1'b1;   // JMP R0 -> done
      end

      default: begin
        if (instr[8]) begin
          // LDI ACC, imm8 (bit8=1)
          ALUSrc   = 1'b1;
          RegWrite = 1'b1;
          ALUOp    = 4'b0111;  // MOV/LDI
        end else begin
          case (instr[7:4])
            4'b0000: begin
              // LD
              MemtoReg = 1'b1;
              ALUOp    = 4'b0000;
            end

            4'b0001: begin
              // ST
              MemWrite = 1'b1;
              RegWrite = 1'b0;
              ALUOp    = 4'b0001;
            end

            default: begin
              ALUOp = instr[7:4];
            end
          endcase
        end
      end
      
    endcase
  end

endmodule
