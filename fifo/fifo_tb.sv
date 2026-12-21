// layered tb
// verifify plan
// understand dut
// asserion and coverage
//flag for invalid on off for write and read function

class transaction;
    rand logic [31:0] data_in;
    logic [31:0] data_out;
    logic w_en;
    logic r_en;
    logic full;
    logic empty;
    
    function void print();
      $display(" TRANS data_in: %h, data_out: %h, w_en: %b, r_en: %b, full: %b, empty: %b",
                  data_in, data_out, w_en, r_en, full, empty);
    endfunction
endclass

class generator;
    transaction tr;
    mailbox #(transaction) mbx;
    integer fd;
    logic [31:0] all_data[64];
    event done;

    function new(mailbox #(transaction) mbx);
        this.mbx = mbx;
      
        fd = $fopen("input_values_for_fifo.txt", "r");
      if (fd == 0) begin
            $display("[GEN] Could not open input file.");
            $finish;
        end
      for (int i = 0; i < 8; i++) begin
          if ($feof(fd)) begin
                $display("[GEN] Input file does not contain 64 values.");
                $finish;
            end
          
          void'($fscanf(fd, "%h", all_data[i]));
        end
      $fclose(fd);
    endfunction

  
    task run();
        int data_index = 0;
        
      $display("[GEN] Taking Value From Input File");
      for (int burst = 0; burst < 1; burst++) begin
            
            $display("[GEN] Starting Burst %0d/7", burst);
            
        for (int i = 0; i < 8; i++) begin
                tr = new();
                tr.w_en = 1; tr.r_en = 0;
                tr.data_in = all_data[data_index++];
                mbx.put(tr);
            end
        for (int i = 0; i < 8; i++) begin
                tr = new();
                tr.w_en = 0; tr.r_en = 1;
                mbx.put(tr);
            end
//             for (int i = 0; i < 4; i++) begin
//                 tr = new();
//                 tr.w_en = 1; tr.r_en = 0;
//                 tr.data_in = all_data[data_index++];
//                 mbx.put(tr);
//             end
//             for (int i = 0; i < 4; i++) begin
//                 tr = new();
//                 tr.w_en = 0; tr.r_en = 1;
//                 mbx.put(tr);
//             end
        end
        
        
        $display("[GEN] Starting Coverage Driven Tests");
        

        $display("[GEN-COV] Filling FIFO to capacity ");
      for (int i = 0; i < 8; i++) begin
            tr = new();
            tr.w_en = 1; tr.r_en = 0;
            tr.data_in = 32'hDEADBEEF + i;
            mbx.put(tr);
        end
        
      $display("[GEN-COV] Trying to write to FULL FIFO");
        tr = new();
        tr.w_en = 1; tr.r_en = 0;
        tr.data_in = 32'hFFFFFFFF;
      
        mbx.put(tr);

        $display("[GEN-COV] Testing concurrent read and write");
        tr = new();
        tr.w_en = 1; tr.r_en = 1;
        tr.data_in = 32'hABABABAB;
        mbx.put(tr);

        $display("[GEN-COV] Emptying FIFO ");
      for (int i = 0; i < 8; i++) begin
          
            tr = new();
            tr.w_en = 0; tr.r_en = 1;
            mbx.put(tr);
        end
        
      $display("[GEN-COV] Trying to read from empty FIFO");
        tr = new();
        tr.w_en = 0; tr.r_en = 1;
        mbx.put(tr);

        -> done;
      $display("[GEN] Signalling done event.");
    endtask
endclass

interface fifo_if(input clk);
    logic rst_n;
    logic w_en;
    logic r_en;
    logic [31:0] data_in;
    logic [31:0] data_out;
    logic full;
    logic empty;
  

   assert property (@(posedge clk) disable iff (!rst_n)
        full && w_en |-> !w_en)
        else $display("Assertion failed: Write attempted when FIFO is full at %0t", $time);


    assert property (@(posedge clk) disable iff (!rst_n)
        empty && r_en |-> !r_en)
        else $display("Assertion failed: Read attempted when FIFO is empty at %0t", $time);


      assert property (@(posedge clk) disable iff (!rst_n)
        !(full && empty))
        else $display("Assertion failed: FIFO is both full and empty at %0t", $time);


    assert property (@(posedge clk)
        !rst_n |=> (full == 0 && empty == 1))
      else $display("Assertion failed: Reset did not clear full and empty flags at %0t", $time);
      
endinterface

class driver;
    virtual fifo_if fif;
    mailbox #(transaction) mbx;

    function new(virtual fifo_if fif, mailbox #(transaction) mbx);
        this.fif = fif;
        this.mbx = mbx;
    endfunction

    task reset();
        $display("[DRV] Resetting DUT");
        fif.rst_n <= 1'b0;
        fif.w_en <= 1'b0;
        fif.r_en <= 1'b0;
        fif.data_in <= '0;
        repeat(5) @(posedge fif.clk);
        fif.rst_n <= 1'b1;
        $display("[DRV] Reset complete.");
      
    endtask

    task run();
        forever begin
            transaction tr;
            mbx.get(tr);
            @(posedge fif.clk);
            
            if (tr.w_en && !tr.r_en) begin
                if (fif.full) begin
                    $display("[DRV] Driving write to FULL FIFO.");
                end else begin
                    $display("[DRV] Driving WRITE data: %h", tr.data_in);
                end
              
                fif.data_in <= tr.data_in;
                fif.w_en <= 1'b1;
            end else if (!tr.w_en && tr.r_en) begin
                if (fif.empty) begin
                    $display("[DRV] Driving read from EMPTY FIFO.");
                end else begin
                    $display("[DRV] Driving READ enable.");
                end
              
                fif.r_en <= 1'b1;
            end else if (tr.w_en && tr.r_en) begin
              $display("[DRV] Driving con current read and write. Data: %h", tr.data_in);
                 fif.data_in <= tr.data_in;
                 fif.w_en <= 1'b1;
                 fif.r_en <= 1'b1;
            end
            
            @(posedge fif.clk);
            
            fif.w_en <= 1'b0; 
            fif.r_en <= 1'b0;
        end
    endtask
endclass

class monitor;
    virtual fifo_if fif;
    mailbox #(transaction) mbx;

    covergroup cg @(posedge fif.clk);
        option.per_instance = 1;
        
        cp_full:  coverpoint fif.full   { bins is_full = {1}; bins not_full = {0}; }
      
        cp_empty: coverpoint fif.empty  { bins is_empty = {1}; bins not_empty = {0}; }
        cp_wen:   coverpoint fif.w_en   { bins write_en = {1}; bins write_dis = {0}; }
        cp_ren:   coverpoint fif.r_en   { bins read_en = {1}; bins read_dis = {0}; }

        full_scenarios: cross cp_full, cp_wen {
            ignore_bins write_is_off = binsof(cp_wen.write_dis);
        }
        empty_scenarios: cross cp_empty, cp_ren {
            ignore_bins read_is_off = binsof(cp_ren.read_dis);
        }
        concurrent_rw: cross cp_wen, cp_ren;
    endgroup

  
    function new(virtual fifo_if fif, mailbox #(transaction) mbx);
        this.fif = fif;
        this.mbx = mbx;
        this.cg = new();
    endfunction

    task run();
        transaction tr;
        forever begin
            @(posedge fif.clk);
            tr = new();
            tr.w_en = fif.w_en;
            tr.r_en = fif.r_en;
            tr.data_in = fif.data_in;
            tr.data_out = fif.data_out;
            tr.full = fif.full;
            tr.empty = fif.empty;
            
            mbx.put(tr);

            $display("[MON] Status @ %0tps | w_en:%b r_en:%b full:%b empty:%b | Din:%h Dout:%h",
                     $time, fif.w_en, fif.r_en, fif.full, fif.empty, fif.data_in, fif.data_out);
        end
    endtask
endclass

class scoreboard;
    mailbox #(transaction) mbx;
    logic [31:0] expected_q[$];
    logic [31:0] pending_reads_q[$];
    int success_count = 0;
    int error_count = 0;
    
    function new(mailbox #(transaction) mbx);
        this.mbx = mbx;
    endfunction

    task run();
        transaction tr;
        forever begin
            mbx.get(tr);
            
            if (pending_reads_q.size() > 0) begin
                logic [31:0] expected_data = pending_reads_q.pop_front();
                if (expected_data == tr.data_out) begin
                  
                    $display("[SCO] ** MATCH ** -> Expected: %h, Got: %h", expected_data, tr.data_out);
                    success_count++;
                end else begin
                  
                    $display("[SCO] !! MISMATCH !! -> Expected: %h, Got: %h", expected_data, tr.data_out);
                    error_count++;
                end
            end

            if (tr.w_en && !tr.full) begin
              
                expected_q.push_back(tr.data_in);
              
//                 $display("[SCO] Queued expected data for WRITE: %h. ExpectedQ size: %0d", tr.data_in, expected_q.size());
            end

            if (tr.r_en && !tr.empty) begin
                if (expected_q.size() > 0) begin
                  
                    logic [31:0] data_to_check = expected_q.pop_front();
                    pending_reads_q.push_back(data_to_check);
                  
//                   $display("[SCO] Read initiated. Expecting %h next cycle. ExpectedQ size: %0d, PendingQ size: %0d", data_to_check, expected_q.size(), pending_reads_q.size());
                end else begin
                  
                  $display("[SCO] Scoreboard's expected queue is empty");
                    error_count++;
                end
            end
        end
      
    endtask

    function void report_summary();
        
        $display("-------------- SCOREBOARD SUMMARY --------------");
        if (error_count == 0 && success_count == 71) begin
            $display("-------------  TEST PASSED  -------------");
        end else begin
          
            $display("-------------   TEST FAILED   -------------");
        end
      $display("Total Matches   : %0d (out of 71)", success_count);
        $display("Total Mismatches: %0d", error_count);
        
    endfunction
endclass

class environment;
    generator gen;
    driver drv;
    monitor mon;
    scoreboard sco;
  
    mailbox #(transaction) gd_mbx;
    mailbox #(transaction) ms_mbx;
  
    virtual fifo_if fif;
  
    function new(virtual fifo_if fif);
        this.fif = fif;
        
        gd_mbx = new();
        ms_mbx = new();
        
        gen = new(gd_mbx);
        drv = new(this.fif, gd_mbx);
        mon = new(this.fif, ms_mbx);
        sco = new(ms_mbx);
        
    endfunction
  
    task test();
        fork
            gen.run();
            drv.run();
            mon.run();
            sco.run();
        join_none
    endtask
  
    task post_test();
        wait(gen.done.triggered);
        
        forever begin
            @(posedge fif.clk);
            if (gd_mbx.num() == 0 && ms_mbx.num() == 0 && sco.expected_q.size() == 0 && sco.pending_reads_q.size() == 0)
              
                break;
        end
        
        repeat(10) @(posedge fif.clk);
        
        
        $display("[COV] FIFO Functional Coverage Score: %.2f %%", mon.cg.get_inst_coverage());
        

        sco.report_summary();
        $display(" SIMULATION FINISHED");
        $finish;
    endtask
  
endclass

module tb;
    bit clk;
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end
  
    fifo_if fif(clk);
  
  synchronous_fifo #(.DEPTH(8), .DATA_WIDTH(32)) dut ( .clk(fif.clk), .rst_n(fif.rst_n), .w_en(fif.w_en), .r_en(fif.r_en), .data_in(fif.data_in), .data_out(fif.data_out), .full(fif.full), .empty(fif.empty));
  
    initial begin
        environment env;
        env = new(fif);
        env.drv.reset();

        @(posedge clk);
      
        assert (fif.empty == 1 && fif.full == 0)
          else $display("FIFO not empty after reset");
      
        env.test();
        env.post_test();
      
    end
  
    initial begin
    $dumpfile("dump.vcd"); $dumpvars;
    end
endmodule












