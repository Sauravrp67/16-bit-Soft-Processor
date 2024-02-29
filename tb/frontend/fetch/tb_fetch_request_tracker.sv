module tb_fetch_request_tracker;
    import eisoc_config_pkg::*;
    import eisoc_types_pkg::*;
    import eisoc_frontend_pkg::*;
    import eisoc_predictor_pkg::*;
    import eisoc_fetch_pkg::*;
    logic clk = 0, rst = 0, cancel = 0, av = 0, empty, present, lv, lr = 1, rv = 0, lc = 0, rr;
    logic accessv, accessr = 1, cv, cr = 1, rsv = 0, rsr, rejected, bv, done = 0;
    logic [FTQ_ENTRIES - 1 : 0] owners;
    ftq_count_t count;
    btb_lookup_req_t admission = '0, lookup;
    btb_lookup_rsp_t response = '0;
    pc_t apc;
    fetch_block_req_t cache;
    fetch_block_rsp_t cache_rsp = '0;
    fetch_ordered_block_t block_record;
    always
        #5 clk <= !clk;
    eisoc_fetch_request_tracker u_dut(clk,
                                      rst,
                                      cancel,
                                      av,
                                      admission,
                                      owners,
                                      empty,
                                      64'h80000000,
                                      64'd1,
                                      present,
                                      count,
                                      lv,
                                      lr,
                                      lookup,
                                      rv,
                                      lc,
                                      rr,
                                      response,
                                      accessv,
                                      accessr,
                                      apc,
                                      '1,
                                      cv,
                                      cr,
                                      cache,
                                      rsv,
                                      rsr,
                                      cache_rsp,
                                      rejected,
                                      bv,
                                      block_record,
                                      done);
    task automatic tick;
        @(posedge clk);
        #1;
        @(negedge clk);
    endtask
    task automatic admit
        (input int slot,
         input int id);
        admission =
            '{64'h80000000 + 64'(slot * FETCH_BYTES), 64'(id), 64'd1, '{ftq_idx_t'(slot), 64'd1}};
        av = 1;
        tick();
        av = 0;
    endtask
    task automatic complete
        (input int id);
        cache_rsp = '{64'(id), fetch_data_t'(id), '1, '0};
        rsv = 1;
        #1;
        assert (rsr && !rejected)
        else
            $fatal(1, "response association");
        tick();
        rsv = 0;
    endtask
    always_ff @(posedge clk) begin
        if (!rst)
            rv <= 0;
        else begin
            rv <= lv && lr;
            if (lv && lr)
                response <= '{lookup, '0};
        end
    end
    initial begin
        if ($test$plusargs("TRACE")) begin
            $dumpfile("tb_fetch_request_tracker.fst");
            $dumpvars;
        end
        tick();
        rst = 1;
        admit(0, 10);
        admit(1, 11);
        admit(2, 12);
        repeat (20)
            tick();
        assert (!bv && !empty && present && count == 3 && owners == FTQ_ENTRIES'(7))
        else
            $fatal;
        complete(12);
        complete(11);
        assert (!bv)
        else
            $fatal(1, "out of order publication");
        complete(10);
        #1;
        for (int i = 10; i < 13; i++) begin
            assert (bv && block_record.origin.request_id == 64'(i) &&
                    block_record.response.data == fetch_data_t'(i))
            else
                $fatal(1, "ordered consumption");
            assert (block_record.lookup.request == block_record.origin &&
                    block_record.lookup.candidate == '0 && !block_record.misaligned &&
                    block_record.response.data_valid == '1 &&
                    block_record.response.access_fault == 0 &&
                    block_record.response.request_id == block_record.origin.request_id)
            else
                $fatal(1, "retained block metadata");
            done = 1;
            tick();
            done = 0;
            #1;
        end
        assert (empty)
        else
            $fatal;
        cache_rsp.request_id = 10;
        rsv = 1;
        #1;
        assert (rejected)
        else
            $fatal(1, "duplicate response");
        tick();
        rsv = 0;
        admit(0, 20);
        repeat (10)
            tick();
        cancel = 1;
        cache_rsp.request_id = 20;
        rsv = 1;
        tick();
        cancel = 0;
        rsv = 0;
        #1;
        assert (empty && !bv)
        else
            $fatal(1, "recovery response race");
        admit(0, 21);
        repeat (10)
            tick();
        cancel = 1;
        tick();
        cancel = 0;
        assert (!empty)
        else
            $fatal(1, "stale transaction forgotten");
        complete(21);
        #1;
        assert (empty && !bv)
        else
            $fatal(1, "stale bytes published");
        cr = 0;
        admit(0, 22);
        while (!cv)
            tick();
        cache_rsp = '{64'd22, fetch_data_t'(22), '1, '0};
        rsv = 1;
        cr = 1;
        #1;
        assert (!rejected)
        else
            $fatal(1, "same-edge terminal response rejected");
        tick();
        rsv = 0;
        #1;
        assert (bv)
        else
            $fatal(1, "same-edge response lost");
        done = 1;
        tick();
        done = 0;
        #1;
        assert (empty)
        else
            $fatal;
        assert (rr && accessv == 0 && apc == 0 && cv == 0 && cache == '0)
        else
            $fatal;
        $display("PASS request ordering, stale drain and recovery races");
        $finish;
    end
    initial begin
        #20000;
        $fatal(1, "tracker timeout");
    end
endmodule
