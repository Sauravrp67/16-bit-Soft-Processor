module tb_predictor_training;
    import eisoc_types_pkg::*;
    import eisoc_isa_pkg::*;
    import eisoc_frontend_pkg::*;
    import eisoc_predictor_pkg::*;
    logic clk = 0, rst = 0, enable = 1, valid = 0, ready, out_valid, out_ready = 0, empty;
    predictor_train_t input_record = '0, output_record, model[$];
    int unsigned seed, random_state;
    int accepted = 0, applied = 0;
    always
        #5ns clk <= ~clk;
    eisoc_predictor_training u_dut(clk,
                                   rst,
                                   enable,
                                   valid,
                                   ready,
                                   input_record,
                                   out_valid,
                                   out_ready,
                                   output_record,
                                   empty);
    function automatic int
        unsigned rng();
        random_state ^= random_state << 13;
        random_state ^= random_state >> 17;
        random_state ^= random_state << 5;
        return random_state;
    endfunction
    task automatic step
        (input bit offer,
         input bit consume,
         input bit admission);
        @(negedge clk);
        valid = offer;
        out_ready = consume;
        enable = admission;
        input_record = '{
            instr_id: 64'(accepted),
            pc: 64'h80000000 + 64'(accepted) * 2,
            length: ILEN_16,
            cf_type: CF_CONDITIONAL,
            actual_taken: 1'b1,
            actual_target: 64'h80000200,
            ras_action: RAS_NONE
        };
        #1;
        assert (empty == (model.size() == 0) && out_valid == (model.size() != 0))
        else
            $fatal(1, "FIFO offer");
        if (out_valid)
            assert (output_record == model[0])
            else
                $fatal(1, "FIFO ordering");
        if (out_valid && out_ready) begin
            model.delete(0);
            applied++;
        end
        if (valid && ready) begin
            model.push_back(input_record);
            accepted++;
        end
        @(posedge clk);
        #1;
        assert (accepted == applied + model.size())
        else
            $fatal(1, "FIFO conservation");
    endtask
    initial begin
        if (!$value$plusargs("SEED=%d", seed))
            seed = 2026;
        random_state = seed;
        if ($test$plusargs("TRACE")) begin
            $dumpfile("training.fst");
            $dumpvars;
        end
        repeat (2) @(posedge clk)
            ;
        @(negedge clk);
        rst = 1;
        repeat (TRAINING_ENTRIES + 3)
            step(1, 0, 1);
        assert (!ready)
        else
            $fatal(1, "full backpressure");
        repeat (TRAINING_ENTRIES)
            step(1, 1, 1);
        for (int i = 0; i < 2000; i++)
            step(1'(rng()), 1'(rng()), 1'(rng()));
        repeat (TRAINING_ENTRIES + 1)
            step(0, 1, 1);
        assert (empty && accepted == applied)
        else
            $fatal(1, "drain");
        $display("PASS training queue conservation accepted=%0d seed=%0d", accepted, seed);
        $finish;
    end
endmodule
