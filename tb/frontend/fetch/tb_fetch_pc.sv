module tb_fetch_pc;
    import eisoc_config_pkg::*;
    import eisoc_types_pkg::*;
    logic clk = 0, rst = 0, redirect = 0, admit = 0, stop = 0;
    pc_t pc, base, next_block, target = 0;
    logic overflow;
    logic [$clog2(FETCH_BYTES) - 1 : 0] offset;
    always
        #5 clk <= !clk;
    eisoc_fetch_pc u_dut(clk,
                         rst,
                         64'h80000006,
                         redirect,
                         target,
                         admit,
                         stop,
                         pc,
                         base,
                         next_block,
                         offset,
                         overflow);
    initial begin
        if ($test$plusargs("TRACE")) begin
            $dumpfile("tb_fetch_pc.fst");
            $dumpvars;
        end
        @(negedge clk);
        rst = 1;
        assert (pc == 64'h80000006 && offset == 6 && base == 64'h80000000)
        else
            $fatal(1, "reset geometry");
        assert (next_block == base + pc_t'(FETCH_BYTES))
        else
            $fatal;
        repeat (3) @(negedge clk)
            ;
        assert (pc == 64'h80000006)
        else
            $fatal(1, "stalled PC");
        admit = 1;
        @(negedge clk);
        assert (pc == 64'h80000000 + pc_t'(FETCH_BYTES))
        else
            $fatal(1, "admission");
        stop = 1;
        repeat (3) @(negedge clk)
            ;
        assert (pc == 64'h80000000 + pc_t'(FETCH_BYTES))
        else
            $fatal(1, "stop");
        target = 64'h80000102;
        redirect = 1;
        @(negedge clk);
        assert (pc == target)
        else
            $fatal(1, "redirect priority");
        stop = 0;
        admit = 0;
        target = 64'hfffffffffffffffe;
        @(negedge clk);
        redirect = 0;
        #1;
        assert (!overflow && pc == target && next_block == base && base != 0)
        else
            $fatal(1, "final block overflow detection");
        admit = 1;
        @(negedge clk);
        admit = 0;
        repeat (4) begin
            @(negedge clk);
            assert (overflow && pc == target)
            else
                $fatal(1, "overflow retention");
        end
        redirect = 1;
        target = (64'd1 << PADDR_WIDTH) - 64'd2;
        @(negedge clk);
        redirect = 0;
        assert (!overflow && pc == target && next_block == (64'd1 << PADDR_WIDTH))
        else
            $fatal(1, "physical limit must retain architectural upper bits");
        admit = 1;
        @(negedge clk);
        admit = 0;
        assert (!overflow && pc == (64'd1 << PADDR_WIDTH))
        else
            $fatal(1, "physical limit advancement");
        $display("PASS fetch PC and sequential overflow");
        $finish;
    end
endmodule
