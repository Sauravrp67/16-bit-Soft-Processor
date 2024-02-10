`default_nettype none

module tb_elastic_reg;
    import eisoc_types_pkg::*;
    import eisoc_isa_pkg::*;
    import eisoc_frontend_pkg::*;
    timeunit 1ns;
    timeprecision 1ps;

    logic clk = 1'b0;
    logic rst_n = 1'b0;
    logic flush = 1'b0;
    logic in_valid = 1'b0;
    logic in_ready;
    fetched_instr_t in_payload = '0;
    logic out_valid;
    logic out_ready = 1'b0;
    fetched_instr_t out_payload;
    fetched_instr_t expected_queue[$]; // Software scoreboard; not hardware.
    fetched_instr_t removed;
    fetched_instr_t pending_payload;
    bit accepted, pending;
    bit random_reset, random_flush, random_ready;
    int unsigned sent = 0, received = 0, cancelled = 0, cycles = 0;
    int unsigned replacements = 0, stalled = 0, occupied_flushes = 0;
    int unsigned random_cycles = 4000;
    int unsigned next_sequence = 10;
    logic [31 : 0] random_state = 32'h137a_b291;

    eisoc_elastic_reg #(.PAYLOAD_T(fetched_instr_t))
        u_elastic_reg(.clk_i(clk),
                      .rst_ni(rst_n),
                      .flush_i(flush),
                      .in_valid_i(in_valid),
                      .in_ready_o(in_ready),
                      .in_payload_i(in_payload),
                      .out_valid_o(out_valid),
                      .out_ready_i(out_ready),
                      .out_payload_o(out_payload));

    // Testbench-only timing. Production RTL contains no delay or clock generator.
    always
        #5ns clk <= ~clk;

    function automatic logic [31 : 0] next_random
        (input logic [31 : 0] state);
        logic [31 : 0] value;
        value = state ^ (state << 13);
        value = value ^ (value >> 17);
        return value ^ (value << 5);
    endfunction

    function automatic fetched_instr_t make_payload
        (input int unsigned sequence_id);
        fetched_instr_t value;
        value = '0;
        value.instr_id = instr_id_t'(sequence_id);
        value.stream_id = stream_id_t'(sequence_id) ^ 64'ha5a5_5a5a;
        value.pc = 64'h8000_0000 + (64'(sequence_id) << 1);
        value.raw = sequence_id ^ 32'haf39_8172;
        value.raw_byte_valid = 4'b1111;
        value.length = ILEN_32;
        value.ftq_ref.index = ftq_idx_t'(sequence_id);
        value.ftq_ref.generation = generation_t'(sequence_id) + 64'd1;
        value.prediction.valid = 1'b1;
        value.prediction.cf_type = CF_INDIRECT_JUMP;
        value.prediction.direction_valid = 1'b1;
        value.prediction.predicted_taken = 1'b1;
        value.prediction.target_valid = 1'b1;
        value.prediction.predicted_target = value.pc ^ 64'h1234_0000;
        value.prediction.target_source = TARGET_RAS;
        value.prediction.ras_action = RAS_POP;
        return value;
    endfunction

    // Reference model uses a software FIFO of complete payloads. Compute expected

    // transactions from the model, then check both DUT outputs and post-edge state.
    task automatic step
        (input bit reset_n,
         input bit flush_now,
         input bit offer,
         input fetched_instr_t payload,
         input bit ready,
         output bit input_accepted);
        bit expected_ready, expected_valid;
        @(negedge clk);
        rst_n = reset_n;
        flush = flush_now;
        in_valid = offer;
        in_payload = payload;
        out_ready = ready;
        #1ns;
        expected_ready = reset_n && !flush_now && (expected_queue.size() == 0 || ready);
        expected_valid = reset_n && !flush_now && expected_queue.size() != 0;
        assert (in_ready == expected_ready && out_valid == expected_valid)
        else
            $fatal(1, "handshake mismatch cycle %0d", cycles);
        if (expected_valid)
            assert (out_payload === expected_queue[0])
            else
                $fatal(1, "data mismatch cycle %0d", cycles);
        if (expected_valid && !ready)
            stalled++;
        input_accepted = offer && expected_ready;
        if (!reset_n || flush_now) begin
            if (flush_now && expected_queue.size() != 0)
                occupied_flushes++;
            cancelled += int'(expected_queue.size());
            expected_queue.delete();
        end else begin
            if (expected_valid && ready) begin
                removed = expected_queue.pop_front();
                assert (removed === out_payload)
                else
                    $fatal(1, "scoreboard dequeue mismatch");
                received++;
                if (input_accepted)
                    replacements++;
            end
            if (input_accepted) begin
                expected_queue.push_back(payload);
                sent++;
            end
        end
        @(posedge clk);
        #1ns;
        cycles++;
        assert (expected_queue.size() <= 1 &&
                sent == received + cancelled + int'(expected_queue.size()))
        else
            $fatal(1, "occupancy/conservation failure");
        assert (out_valid == (reset_n && !flush_now && expected_queue.size() != 0))
        else
            $fatal(1, "post-edge validity mismatch");
        if (out_valid)
            assert (out_payload === expected_queue[0])
            else
                $fatal(1, "post-edge payload mismatch");
    endtask

    initial begin
        if ($value$plusargs("SEED=%d", random_state)) begin
        end
        if ($value$plusargs("CYCLES=%d", random_cycles)) begin
        end
        assert (random_state != 0 && random_cycles >= 100)
        else
            $fatal(1, "invalid random test parameters");
        if ($test$plusargs("TRACE")) begin
            $dumpfile("elastic.fst");
            $dumpvars(0, tb_elastic_reg);
        end
        step(0, 0, 1, make_payload(0), 1, accepted); // Reset suppresses transfer.
        assert (!accepted)
        else
            $fatal(1, "reset accepted input");
        step(1, 0, 1, make_payload(1), 0, accepted); // Empty enqueue despite stalled sink.
        assert (accepted)
        else
            $fatal(1, "empty register refused input");
        repeat (4) begin
            step(1, 0, 1, make_payload(2), 0, accepted);
            assert (!accepted)
            else
                $fatal(1, "full register not backpressured");
        end
        step(1, 0, 1, make_payload(2), 1, accepted); // Simultaneous replacement.
        assert (accepted)
        else
            $fatal(1, "replacement failed");
        step(1, 0, 0, '0, 1, accepted); // Drain without replacement.
        step(1, 0, 0, '0, 1, accepted); // Empty remains empty.
        step(1, 0, 1, make_payload(3), 0, accepted);
        step(1, 1, 1, make_payload(4), 1, accepted); // Flush coincident with both requests.
        assert (!accepted && !out_valid)
        else
            $fatal(1, "flush did not suppress transfer");
        step(1, 0, 0, '0, 1, accepted);
        step(1, 0, 1, make_payload(5), 0, accepted);
        step(0, 1, 1, make_payload(6), 1, accepted); // Reset dominates flush.
        step(1, 0, 0, '0, 1, accepted);
        $display("PASS elastic directed reset/enqueue/stall/drain/replace/flush tests");

        pending = 0;
        pending_payload = '0;
        for (int unsigned i = 0; i < random_cycles; i++) begin
            random_state = next_random(random_state);
            random_reset = random_state[7 : 0] != 8'h00;
            random_flush = random_state[12 : 8] == 5'h00;
            random_ready = random_state[13];
            if (!pending && random_state[14]) begin
                pending = 1;
                pending_payload = make_payload(next_sequence);
                next_sequence++;
            end
            step(random_reset, random_flush, pending, pending_payload, random_ready, accepted);

            // Upstream cancellation is allowed only with reset/flush. Otherwise hold

            // the same offer throughout backpressure, including full-record metadata.
            if (accepted || !random_reset || random_flush)
                pending = 0;
        end
        if (pending)
            step(1, 0, 1, pending_payload, 1, accepted);
        step(1, 0, 0, '0, 1, accepted);
        assert (expected_queue.size() == 0 && sent == received + cancelled && replacements > 0 &&
                stalled > 0 && occupied_flushes > 0)
        else
            $fatal(1, "coverage/conservation end");
        $display({"PASS tb_elastic_reg: cycles=%0d accepted=%0d delivered=%0d cancelled=%0d ",
                  "replacements=%0d stalls=%0d flushes=%0d"},
                 cycles, sent, received, cancelled, replacements, stalled, occupied_flushes);
        $finish;
    end
    initial begin
        #1ms;
        $fatal(1, "elastic test timeout");
    end
endmodule
`default_nettype wire
