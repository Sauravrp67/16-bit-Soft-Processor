module tb_decode_buffer;
    import eisoc_config_pkg::*;
    import eisoc_types_pkg::*;
    import eisoc_frontend_pkg::*;
    import eisoc_decode_pkg::*;
    logic clk = 0, rst = 0, recovery_valid = 0;
    prefix_count_t input_count, input_accept;
    decode_input_bundle_t input_bundle;
    decode_out_count_t output_count, output_accept;
    decoded_bundle_t output_bundle;
    recovery_t recovery;
    decode_correction_t correction;
    decode_cancel_count_t cancel_count;
    decode_cancel_bundle_t cancelled;
    decoded_instr_t model[$], record;
    int unsigned seed, random_state;
    int accepted_total, delivered_total, cancelled_total, cycles;
    longint unsigned next_id;
    always
        #5ns clk <= ~clk;
    eisoc_decode_buffer u_dut(clk,
                              rst,
                              input_count,
                              input_bundle,
                              input_accept,
                              output_count,
                              output_bundle,
                              output_accept,
                              recovery_valid,
                              recovery,
                              1'b0,
                              1'b0,
                              correction,
                              cancel_count,
                              cancelled);

    function automatic int
        unsigned rng();
        random_state ^= random_state << 13;
        random_state ^= random_state >> 17;
        random_state ^= random_state << 5;
        return random_state;
    endfunction
    task automatic step
        (input int inputs,
         input int outputs,
         input bit kill,
         input longint unsigned boundary,
         input bit inclusive);
        int expected_offer, expected_accept, killed;
        decoded_instr_t keep[$];
        keep.delete();
        @(negedge clk);
        input_count = prefix_count_t'(inputs);
        input_bundle = '0;
        for (int k = 0; k < inputs; k++) begin
            input_bundle[k] = '1;
            input_bundle[k].fetched.instr_id = next_id + 64'(k);
            input_bundle[k].fetched.raw = rng();
            input_bundle[k].fetched.ftq_ref.index = ftq_idx_t'(next_id + 64'(k));
            input_bundle[k].fetched.ftq_ref.generation = next_id + 64'(k);
        end
        recovery_valid = kill;
        recovery = '0;
        recovery.boundary_valid = 1;
        recovery.boundary = boundary;
        recovery.boundary_inclusive = inclusive;
        output_accept = '0;
        #1;
        expected_offer = kill ? 0 : (model.size() < RENAME_WIDTH ? model.size() : RENAME_WIDTH);
        assert (int'(output_count) == expected_offer)
        else
            $fatal(1, "buffer offer");
        for (int k = 0; k < expected_offer; k++)
            assert (output_bundle[k] == model[k])
            else
                $fatal(1, "buffer payload/order");
        output_accept = decode_out_count_t'(outputs < expected_offer ? outputs : expected_offer);
        #1;
        if (kill) begin
            killed = 0;
            foreach (model[k]) begin
                if (model[k].fetched.instr_id > boundary ||
                    (inclusive && model[k].fetched.instr_id == boundary)) begin
                    assert (cancelled[killed] == model[k].fetched)
                    else
                        $fatal(1, "release payload");
                    killed++;
                end else
                    keep.push_back(model[k]);
            end
            assert (int'(cancel_count) == killed && input_accept == 0)
            else
                $fatal(1, "release count");
            cancelled_total += killed;
            model = keep;
        end else begin
            assert (cancel_count == 0)
            else
                $fatal(1, "duplicate cancellation");
            for (int k = 0; k < int'(output_accept); k++) begin
                record = model.pop_front();
                assert (record == output_bundle[k])
                else
                    $fatal(1, "dequeue scoreboard");
                delivered_total++;
            end
            expected_accept = DECODE_BUFFER_ENTRIES - model.size();
            if (expected_accept > inputs)
                expected_accept = inputs;
            assert (int'(input_accept) == expected_accept)
            else
                $fatal(1, "capacity got %0d expected %0d model=%0d output_accept=%0d count_q=%0d",
                       input_accept, expected_accept, model.size(), output_accept, u_dut.count_q);
            for (int k = 0; k < expected_accept; k++)
                model.push_back(input_bundle[k]);
            accepted_total += expected_accept;
            next_id += 64'(expected_accept);
        end
        @(posedge clk);
        #1;
        cycles++;
        assert (accepted_total == delivered_total + cancelled_total + model.size())
        else
            $fatal(1, "conservation");
    endtask
    initial begin
        if (!$value$plusargs("SEED=%d", seed))
            seed = 2026;
        random_state = seed;
        next_id = 1;
        if ($test$plusargs("TRACE")) begin
            $dumpfile("decode_buffer.fst");
            $dumpvars;
        end
        input_count = 0;
        input_bundle = '0;
        output_accept = 0;
        recovery = '0;
        correction = '0;
        repeat (2) @(posedge clk)
            ;
        @(negedge clk);
        rst = 1;
        step(DECODE_WIDTH, 0, 0, 0, 0);
        step(DECODE_WIDTH, 0, 0, 0, 0);
        step(DECODE_WIDTH, 0, 0, 0, 0);
        step(DECODE_WIDTH, 1, 0, 0, 0);
        step(0, 0, 1, 64'd2, 0);
        for (int c = 0; c < 3000; c++)
            step(int'(rng() % (DECODE_WIDTH + 1)), int'(rng() % (RENAME_WIDTH + 1)),
                 rng() % 13 == 0, next_id > 4 ? next_id - 4 : 0, 1'(rng()));
        while (model.size() > 0)
            step(0, RENAME_WIDTH, 0, 0, 0);
        assert (accepted_total == delivered_total + cancelled_total)
        else
            $fatal;
        $display("PASS buffer cycles=%0d accepted=%0d delivered=%0d cancelled=%0d seed=%0d",
                 cycles, accepted_total, delivered_total, cancelled_total, seed);
        $finish;
    end
    initial begin
        #1ms;
        $fatal(1, "timeout");
    end
endmodule
