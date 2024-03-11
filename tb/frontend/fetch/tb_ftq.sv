module tb_ftq;
    import eisoc_config_pkg::*;
    import eisoc_types_pkg::*;
    import eisoc_frontend_pkg::*;
    import eisoc_predictor_pkg::*;
    import eisoc_fetch_pkg::*;
    logic clk = 0, rst = 0, av = 0, cont = 0, ar, lv = 0, addv = 0, addr, error;
    btb_lookup_req_t allocation = '0;
    btb_lookup_rsp_t lookup = '0;
    ftq_ref_t ref_out, first;
    logic [FTQ_ENTRIES - 1 : 0] owners = '0;
    ftq_release_t addition = '0;
    ftq_release_count_t rc = 0;
    ftq_release_batch_t releases;
    ftq_count_t free_count;
    always
        #5 clk <= !clk;
    eisoc_ftq u_dut(clk,
                    rst,
                    av,
                    cont,
                    ar,
                    allocation,
                    ref_out,
                    owners,
                    lv,
                    lookup,
                    addv,
                    addition,
                    addr,
                    rc,
                    releases,
                    error,
                    free_count);
    task automatic tick;
        @(posedge clk);
        #1;
        @(negedge clk);
    endtask
    initial begin
        if ($test$plusargs("TRACE")) begin
            $dumpfile("tb_ftq.fst");
            $dumpvars;
        end
        for (int i = 0; i < FTQ_RELEASE_PORTS; i++)
            releases[i] = '0;
        tick();
        rst = 1;
        if ($test$plusargs("EXHAUST_GENERATION")) begin
            force u_dut.entries_q[0].generation = 64'hffffffffffffffff;
            tick();
            $fatal(1, "missing generation exhaustion check");
        end
        for (int i = 0; i < FTQ_ENTRIES - 1; i++) begin
            av = 1;
            #1;
            assert (ar)
            else
                $fatal(1, "normal capacity");
            if (i == 0)
                first = ref_out;
            owners[ref_out.index] = 1;
            allocation.request_id = 64'(i);
            tick();
        end
        #1;
        assert (!ar && free_count == 1)
        else
            $fatal(1, "continuation reservation");
        cont = 1;
        #1;
        assert (ar)
        else
            $fatal(1, "continuation progress");
        owners[ref_out.index] = 1;
        tick();
        av = 0;
        #1;
        assert (!ar && free_count == 0)
        else
            $fatal;
        addition.ftq_ref = first;
        for (int i = 0; i < 2; i++) begin
            addition.instr_id = 64'd100 + 64'(i);
            addv = 1;
            #1;
            assert (addr)
            else
                $fatal;
            tick();
        end
        addv = 0;
        owners[first.index] = 0;
        tick();
        assert (free_count == 0)
        else
            $fatal(1, "live refs reclaimed");
        rc = 2;
        releases[0] = '{first, 64'd100};
        releases[1] = '{first, 64'd101};
        #1;
        assert (!error)
        else
            $fatal;
        tick();
        rc = 0;
        #1;
        assert (free_count == 1)
        else
            $fatal(1, "batch release");
        av = 1;
        #1;
        assert (ref_out.index == first.index && ref_out.generation == first.generation + 1)
        else
            $fatal;
        owners[ref_out.index] = 1;
        addition.ftq_ref = ref_out;
        tick();
        av = 0;
        addition.instr_id = 200;
        addv = 1;
        tick();
        addv = 0;
        rc = 1;
        releases[0] = '{first, 64'd200};
        #1;
        assert (error)
        else
            $fatal(1, "stale generation accepted");
        tick();
        rc = 2;
        releases[0] = addition;
        releases[1] = addition;
        #1;
        assert (error)
        else
            $fatal(1, "duplicate release accepted");
        tick();
        rc = 0;
        owners = '0;
        tick();
        tick();
        assert (int'(free_count) == FTQ_ENTRIES)
        else
            $fatal(1, "reclamation");
        $display("PASS FTQ reservation, generation, batch and duplicate releases");
        $finish;
    end
endmodule
