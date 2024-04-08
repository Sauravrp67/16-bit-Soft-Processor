module tb_decode_unit;
    import eisoc_config_pkg::*;
    import eisoc_types_pkg::*;
    import eisoc_isa_pkg::*;
    import eisoc_frontend_pkg::*;
    import eisoc_decode_pkg::*;
    logic clk = 0, rst = 0, recovery_valid = 0, correction_valid, correction_ready;
    prefix_count_t input_count, input_accept;
    fetched_bundle_t input_bundle;
    decode_out_count_t output_count, output_accept;
    decoded_bundle_t output_bundle;
    recovery_t recovery;
    decode_correction_t correction;
    decode_cancel_count_t cancel_count;
    decode_cancel_bundle_t cancelled;
    decode_input_bundle_t lane_expected;
    logic [DECODE_WIDTH - 1 : 0] lane_correction;
    decode_correction_t [DECODE_WIDTH - 1 : 0] lane_request;
    decoded_instr_t model[$], record;
    decode_correction_t expected_request;
    bit pending;
    int unsigned seed, random_state;
    int accepted_total, delivered_total, cancelled_total, cycles, corrections, correction_cancels;
    longint unsigned next_id;
    always
        #5ns clk <= ~clk;
    eisoc_decode_unit u_dut(clk,
                            rst,
                            input_count,
                            input_bundle,
                            input_accept,
                            output_count,
                            output_bundle,
                            output_accept,
                            recovery_valid,
                            recovery,
                            correction_valid,
                            correction,
                            correction_ready,
                            cancel_count,
                            cancelled);
    for (genvar k = 0; k < DECODE_WIDTH; k++) begin : gen_reference

        // Composition oracle: lanes are independently tested against software vectors.
        eisoc_decode_lane u_lane(input_bundle[k],
                                 lane_expected[k],
                                 lane_correction[k],
                                 lane_request[k]);
    end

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
         input bit ready,
         input bit inject);
        int expected_offer, expected_accept, killed, first;
        decoded_instr_t keep[$];
        keep.delete();
        @(negedge clk);
        input_count = prefix_count_t'(inputs);
        input_bundle = '0;
        for (int k = 0; k < inputs; k++) begin
            input_bundle[k].instr_id = next_id + 64'(k);
            input_bundle[k].stream_id = 64'(cycles) % 64'd3;
            input_bundle[k].pc = 64'h80000000 + 4 * (next_id + 64'(k));
            input_bundle[k].ftq_ref.index = ftq_idx_t'(next_id + 64'(k));
            input_bundle[k].ftq_ref.generation = next_id + 64'(k);
            input_bundle[k].length = ILEN_32;
            input_bundle[k].raw_byte_valid = 4'hf;
            case ((next_id + 64'(k)) % 8)
                0:
                    input_bundle[k].raw = 32'h003100b3;
                1:
                    input_bundle[k].raw = 32'h203100c3;
                2:
                    input_bundle[k].raw = 32'h02010057;
                3:
                    input_bundle[k].raw = 32'h300020f3;
                4:
                    input_bundle[k].raw = 32'hffffffff;
                5:
                    input_bundle[k].raw = 32'h00003007;
                6:
                    input_bundle[k].raw = 32'h000080e7;
                7:
                    input_bundle[k].raw = 32'h00208063;
            endcase
            if (inject && k == inputs - 1) begin
                input_bundle[k].prediction.valid = 1;
                input_bundle[k].prediction.cf_type = CF_INDIRECT_JUMP;
                input_bundle[k].prediction.ras_action = RAS_POP;
                input_bundle[k].prediction.indirect_wait = 1;
            end
        end
        recovery_valid = kill;
        recovery = '0;
        recovery.boundary_valid = 1;
        recovery.boundary = boundary;
        correction_ready = ready;
        output_accept = '0;
        #1;
        assert (correction_valid == (pending && !kill))
        else
            $fatal(1, "correction validity");
        if (correction_valid)
            assert (correction == expected_request)
            else
                $fatal(1, "correction retention");
        expected_offer = 0;
        if (!kill)
            foreach (model[k])
                if (k < RENAME_WIDTH &&
                    (!pending || model[k].fetched.instr_id < expected_request.instr_id))
                    expected_offer++;
        assert (int'(output_count) == expected_offer)
        else
            $fatal(1, "prefix barrier");
        for (int k = 0; k < expected_offer; k++)
            assert (output_bundle[k] == model[k])
            else
                $fatal(1, "full output record");
        output_accept = decode_out_count_t'(outputs < expected_offer ? outputs : expected_offer);
        #1;
        if (kill) begin
            killed = 0;
            foreach (model[k]) begin
                if (model[k].fetched.instr_id > boundary) begin
                    assert (cancelled[killed] == model[k].fetched)
                    else
                        $fatal(1, "release identity");
                    killed++;
                end else
                    keep.push_back(model[k]);
            end
            assert (int'(cancel_count) == killed && input_accept == 0)
            else
                $fatal(1, "recovery count");
            cancelled_total += killed;
            model = keep;
            if (pending && expected_request.instr_id > boundary) begin
                pending = 0;
                correction_cancels++;
            end
        end else begin
            assert (cancel_count == 0)
            else
                $fatal(1, "duplicate release");
            for (int k = 0; k < int'(output_accept); k++) begin
                record = model.pop_front();
                assert (record == output_bundle[k])
                else
                    $fatal(1, "dequeue scoreboard");
                delivered_total++;
            end
            expected_accept = 0;
            if (pending) begin
                if (ready) begin
                    foreach (model[k])
                        if (model[k].fetched.instr_id == expected_request.instr_id) begin
                            model[k].fetched.prediction = '0;
                            model[k].fetched.prediction.valid = 1;
                            model[k].fetched.prediction.cf_type = expected_request.authoritative_cf;
                            model[k].fetched.prediction.ras_action =
                                expected_request.authoritative_ras;
                            model[k].fetched.prediction.resolution_required =
                                expected_request.require_backend_resolution;
                            model[k].fetched.prediction.indirect_wait =
                                expected_request.require_backend_resolution &&
                                expected_request.authoritative_cf == CF_INDIRECT_JUMP;
                        end
                    pending = 0;
                    corrections++;
                end
            end else begin
                first = inputs;
                for (int k = DECODE_WIDTH - 1; k >= 0; k--)
                    if (k < inputs && lane_correction[k])
                        first = k;
                expected_accept = DECODE_BUFFER_ENTRIES - model.size();
                if (expected_accept > inputs)
                    expected_accept = inputs;
                if (expected_accept > first + 1)
                    expected_accept = first + 1;
                for (int k = 0; k < expected_accept; k++)
                    model.push_back(lane_expected[k]);
                if (first < expected_accept) begin
                    pending = 1;
                    expected_request = lane_request[first];
                end
            end
            assert (int'(input_accept) == expected_accept)
            else
                $fatal(1, "input admission");
            accepted_total += expected_accept;
            next_id += 64'(expected_accept);
        end
        @(posedge clk);
        #1;
        cycles++;
        assert (accepted_total == delivered_total + cancelled_total + model.size())
        else
            $fatal(1, "ownership conservation");
    endtask
    task automatic corrected_sequential
        (input logic [31 : 0] raw,
         input control_flow_e cf);
        bit frontend_wait, restart_sent;
        pc_t resolved_pc;
        @(negedge clk);
        input_count = 1;
        input_bundle = '0;
        input_bundle[0].raw = raw;
        input_bundle[0].length = ILEN_32;
        input_bundle[0].raw_byte_valid = 4'hf;
        input_bundle[0].instr_id = 64'd99;
        input_bundle[0].pc = 64'h80000000;
        correction_ready = 0;
        output_accept = 0;
        #1;
        assert (input_accept == 1)
        else
            $fatal(1, "directed correction admission");
        @(posedge clk);
        #1;
        @(negedge clk);
        input_count = 0;
        repeat (2) begin
            #1;
            assert (correction_valid && correction.authoritative_cf == cf &&
                    correction.require_backend_resolution && output_count == 0)
            else
                $fatal(1, "correction owner must wait for scoped repair");
            @(negedge clk);
        end
        correction_ready = 1;
        frontend_wait = 1;
        @(posedge clk);
        #1;
        assert (!correction_valid && output_count == 1 &&
                output_bundle[0].fetched.prediction.resolution_required &&
                !output_bundle[0].fetched.prediction.direction_valid &&
                !output_bundle[0].fetched.prediction.target_valid &&
                !output_bundle[0].fetched.prediction.indirect_wait)
        else
            $fatal(1, "general resolution obligation lost");

        // Backend model: a sequential result still consumes the explicit restart obligation.
        resolved_pc = output_bundle[0].fetched.pc + 64'd4;
        restart_sent = 0;
        if (output_bundle[0].fetched.prediction.resolution_required) begin
            restart_sent = 1;
            frontend_wait = 0;
        end
        assert (restart_sent && !frontend_wait && resolved_pc == 64'h80000004)
        else
            $fatal(1, "sequential resolution left frontend waiting");
        @(negedge clk);
        output_accept = 1;
        @(posedge clk);
        #1;
        @(negedge clk);
        output_accept = 0;
        correction_ready = 0;
        assert (output_count == 0 && !correction_valid)
        else
            $fatal(1, "duplicate correction");
    endtask

    initial begin
        if (!$value$plusargs("SEED=%d", seed))
            seed = 2026;
        random_state = seed;
        next_id = 1;
        if ($test$plusargs("TRACE")) begin
            $dumpfile("decode_unit.fst");
            $dumpvars;
        end
        input_count = 0;
        input_bundle = '0;
        output_accept = 0;
        recovery = '0;
        correction_ready = 0;
        pending = 0;
        expected_request = '0;
        repeat (2) @(posedge clk)
            ;
        @(negedge clk);
        rst = 1;
        corrected_sequential(32'h00208263, CF_CONDITIONAL);
        corrected_sequential(32'h0040006f, CF_DIRECT_JUMP);
        $display("PASS corrected conditional/direct sequential restart model");
        @(negedge clk);
        rst = 0;
        @(posedge clk);
        #1;
        @(negedge clk);
        rst = 1;
        step(DECODE_WIDTH, 0, 0, 0, 0, 1);
        repeat (4)
            step(DECODE_WIDTH, RENAME_WIDTH, 0, 0, 0, 1);
        step(DECODE_WIDTH, RENAME_WIDTH, 0, 0, 1, 0);
        step(DECODE_WIDTH, RENAME_WIDTH, 0, 0, 1, 1);
        step(0, 0, 1, 0, 1, 0);
        for (int c = 0; c < 3000; c++)
            step(int'(rng() % (DECODE_WIDTH + 1)), int'(rng() % (RENAME_WIDTH + 1)),
                 rng() % 19 == 0, next_id > 3 ? next_id - 3 : 0, rng() % 3 == 0, rng() % 3 == 0);
        while (model.size() > 0 || pending)
            step(0, RENAME_WIDTH, 0, 0, 1, 0);
        assert (corrections > 0 && correction_cancels > 0)
        else
            $fatal(1, "correction coverage");
        $display({"PASS unit cycles=%0d accepted=%0d delivered=%0d cancelled=%0d corrections=%0d ",
                  "correction_cancels=%0d seed=%0d"},
                 cycles, accepted_total, delivered_total, cancelled_total, corrections,
                 correction_cancels, seed);
        $finish;
    end
    initial begin
        #1ms;
        $fatal(1, "timeout");
    end
endmodule
