module tb_fetch_buffer;
    import eisoc_config_pkg::*;
    import eisoc_types_pkg::*;
    import eisoc_isa_pkg::*;
    import eisoc_frontend_pkg::*;
    import eisoc_fetch_pkg::*;
    logic clk = 0, rst = 0, ev = 0, er, rv = 0;
    fetched_instr_t instruction = '0;
    fetched_bundle_t bundle;
    prefix_count_t offered, accepted = 0;
    recovery_t recovery = '0;
    fetch_buffer_count_t cancelled, occupancy;
    fetch_buffer_byte_count_t credits;
    fetch_cancel_batch_t releases;
    fetched_instr_t model[$], unused_item;
    int seed, bytes_used, keep_count, cancelled_expected;
    logic [31 : 0] random_state;
    instr_id_t next_id = 0;
    always
        #5 clk <= !clk;
    eisoc_fetch_buffer u_dut(clk,
                             rst,
                             ev,
                             er,
                             instruction,
                             offered,
                             bundle,
                             accepted,
                             rv,
                             recovery,
                             cancelled,
                             releases,
                             occupancy,
                             credits);
    function automatic int
        unsigned rng;
        random_state ^= random_state << 13;
        random_state ^= random_state >> 17;
        random_state ^= random_state << 5;
        return random_state;
    endfunction
    task automatic step;
        #1;
        bytes_used = 0;
        foreach (model[i])
            bytes_used += model[i].length == ILEN_32 && !model[i].fault.valid ? 4 : 2;
        assert (int'(occupancy) == model.size() && int'(credits) == bytes_used)
        else
            $fatal(1, "buffer occupancy");
        if (rv) begin
            assert (offered == 0 && !er)
            else
                $fatal;
            keep_count = 0;
            cancelled_expected = 0;
            foreach (model[i]) begin
                if (model[i].instr_id > recovery.boundary) begin
                    assert (releases[cancelled_expected] ==
                            ftq_release_t'{model[i].ftq_ref, model[i].instr_id})
                    else
                        $fatal(1, "cancel identity");
                    cancelled_expected++;
                end else begin
                    model[keep_count] = model[i];
                    keep_count++;
                end
            end
            while (model.size() > keep_count)
                unused_item = model.pop_back();
            assert (int'(cancelled) == cancelled_expected)
            else
                $fatal;
        end else begin
            assert (int'(offered) == (model.size() < DECODE_WIDTH ? model.size() : DECODE_WIDTH))
            else
                $fatal;
            for (int i = 0; i < int'(offered); i++)
                assert (bundle[i] == model[i])
                else
                    $fatal(1, "payload ordering");
            repeat (int'(accepted))
                unused_item = model.pop_front();
            if (ev && er) begin
                model.push_back(instruction);
                next_id++;
            end
        end
        @(posedge clk);
        #1;
        @(negedge clk);
    endtask
    initial begin
        if ($test$plusargs("TRACE")) begin
            $dumpfile("tb_fetch_buffer.fst");
            $dumpvars;
        end
        if (!$value$plusargs("SEED=%d", seed))
            seed = 2026;
        random_state = 32'(seed);
        @(negedge clk);
        rst = 1;
        for (int n = 0; n < FETCH_BUFFER_SLOTS + 2; n++) begin
            ev = 1;
            instruction.instr_id = next_id;
            instruction.length = ILEN_16;
            instruction.raw_byte_valid = 3;
            step();
        end
        assert (!er && int'(occupancy) == FETCH_BUFFER_SLOTS)
        else
            $fatal(1, "compressed capacity");
        for (int cycle = 0; cycle < 2000; cycle++) begin
            rv = rng() % 19 == 0;
            recovery.boundary_valid = 1;
            recovery.boundary = next_id > 4 ? next_id - 4 : 0;
            accepted =
                rv ? prefix_count_t'(0)
                   : prefix_count_t'(rng() % (int'(occupancy) < DECODE_WIDTH ? int'(occupancy) + 1
                                                                             : DECODE_WIDTH + 1));
            ev = rng() % 3 != 0;
            instruction = '0;
            instruction.instr_id = next_id;
            instruction.pc = 64'h80000000 + next_id * 2;
            instruction.length = rng() % 2 == 0 ? ILEN_16 : ILEN_32;
            instruction.raw_byte_valid = instruction.length == ILEN_16 ? 4'b0011 : 4'b1111;
            if (rng() % 13 == 0) begin
                instruction.fault.valid = 1;
                instruction.raw_byte_valid = 0;
            end
            step();
        end
        rv = 0;
        ev = 0;
        while (model.size() > 0) begin
            accepted = prefix_count_t'(model.size() < DECODE_WIDTH ? model.size() : DECODE_WIDTH);
            step();
        end
        assert (unused_item.instr_id < next_id)
        else
            $fatal;
        $display("PASS fetch buffer scoreboard 2000 cycles seed=%0d", seed);
        $finish;
    end
endmodule
