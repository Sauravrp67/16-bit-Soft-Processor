module tb_fetch_unit;
    import eisoc_config_pkg::*;
    import eisoc_types_pkg::*;
    import eisoc_isa_pkg::*;
    import eisoc_frontend_pkg::*;
    import eisoc_decode_pkg::*;
    import eisoc_predictor_pkg::*;
    import eisoc_fetch_pkg::*;
    logic clk = 0, rst = 0, single_live = 0;
    pc_t reset_pc = pc_t'(RESET_VECTOR), apc;
    pc_t image_base, expected_fault_pc;
    logic av, ar = 0, cv, cr = 0, rsv = 0, rsr, rejected;
    fetch_parcel_mask_t executable;
    fetch_block_req_t cache;
    fetch_block_rsp_t cache_rsp = '0;
    logic lv, lr, lov, lor, lc, pv, pr, pov, por, pcancel, blocked;
    btb_lookup_req_t lookup;
    btb_lookup_rsp_t lookup_rsp;
    prediction_req_t prediction;
    prediction_rsp_t prediction_rsp;
    prefix_count_t offered, accepted = 0;
    fetched_bundle_t bundle;
    logic rv = 0, predictor_only_recovery = 0;
    recovery_t recovery = '0;
    logic restart_valid, restart_ready;
    recovery_t restart;
    ftq_external_count_t release_count = 0;
    ftq_external_releases_t releases;
    logic release_error, sv = 0, sr, visibility = 0, sync_done, fv = 0, fr, fd;
    recovery_t sync_scope = '0;
    fetch_stop_reason_e stop_reason;
    logic wait_valid, pwait;
    instr_id_t wait_id, pwait_id;
    ftq_count_t free_ftq;
    logic xv = 0, xr;
    branch_resolution_t resolution = '0;
    logic unused_train_ready, unused_owner_ready, unused_correction_ready;
    logic unused_drained;
    eisoc_fetch_unit u_fetch(clk,
                             rst,
                             reset_pc,
                             single_live,
                             av,
                             ar,
                             apc,
                             executable,
                             cv,
                             cr,
                             cache,
                             rsv,
                             rsr,
                             cache_rsp,
                             rejected,
                             lv,
                             lr,
                             lookup,
                             lov,
                             lor,
                             lookup_rsp,
                             lc,
                             pv,
                             pr,
                             prediction,
                             pov,
                             por,
                             prediction_rsp,
                             pcancel,
                             blocked,
                             offered,
                             bundle,
                             accepted,
                             rv,
                             recovery,
                             restart_valid,
                             restart_ready,
                             restart,
                             release_count,
                             releases,
                             release_error,
                             sv,
                             sr,
                             sync_scope,
                             visibility,
                             fd,
                             sync_done,
                             stop_reason,
                             wait_valid,
                             wait_id,
                             free_ftq, unused_drained, pwait && pwait_id == restart.boundary);
    logic unused_restart_pending, unused_retire_barrier;
    instr_id_t unused_barrier_id;
    resolution_verdict_t unused_resolution_verdict;
    eisoc_branch_predictor u_predictor(clk,
                                       rst,
                                       lv,
                                       lr,
                                       lookup,
                                       lov,
                                       lor,
                                       lookup_rsp,
                                       lc,
                                       pv,
                                       pr,
                                       prediction,
                                       pov,
                                       por,
                                       prediction_rsp,
                                       pcancel,
                                       1'b0,
                                       unused_train_ready,
                                       predictor_train_t'('0),
                                       1'b0,
                                       unused_owner_ready,
                                       64'd0,
                                       rv || predictor_only_recovery,
                                       recovery,
                                       1'b0,
                                       unused_correction_ready,
                                       decode_correction_t'('0),
                                       xv,
                                       xr,
                                       resolution,
                                       restart_valid,
                                       restart_ready,
                                       restart,
                                       fv,
                                       fr,
                                       sync_scope,
                                       fd,
                                       blocked,
                                       pwait,
                                       pwait_id, unused_restart_pending, unused_retire_barrier, unused_barrier_id, unused_resolution_verdict);
    always
        #5 clk <= !clk;
    byte unsigned memory[4096];
    logic [103 : 0] expected[1024];
    fetched_instr_t last_delivered;
    typedef struct packed {
        fetch_block_rsp_t response;
        int delay_cycles;
    } pending_t;
    pending_t pending[$], next_pending, unused_removed;
    btb_lookup_req_t origins[$];
    ftq_release_t deferred_releases[$];
    bit withhold_releases = 0, reserved_continuation_seen;
    int seed, delivered, expected_count, image_bytes, cycle_count, hold_decode, hold_responses;
    int selected, file_handle, scanned;
    logic [31 : 0] random_state;
    pc_t denied_pc = 64'hffffffffffffffff, failed_pc = 64'hffffffffffffffff;
    bit check_fault = 0;
    pc_t expected_fault_addr;
    xlen_t expected_cause;
    instr_id_t previous_id, cancelled_candidate_id;
    bit retry_pending;
    bit previous_valid, check_sequence = 1, cancellation_tested = 0;
    string model_dir;
    int cache_accepts, responses, predictions_accepted, protection_queries;
    function automatic int
        unsigned rng;
        random_state ^= random_state << 13;
        random_state ^= random_state >> 17;
        random_state ^= random_state << 5;
        return random_state;
    endfunction
    always_comb begin
        executable = '1;
        for (int i = 0; i < FETCH_PARCELS; i++)
            if (block_base(apc) + 64'(2 * i) == denied_pc)
                executable[i] = 0;
    end
    task automatic put16
        (input int offset,
         input logic [15 : 0] bits);
        memory[offset] = bits[7 : 0];
        memory[offset + 1] = bits[15 : 8];
    endtask
    task automatic put32
        (input int offset,
         input raw_instr_t bits);
        put16(offset, bits[15 : 0]);
        put16(offset + 2, bits[31 : 16]);
    endtask
    task automatic reset_case
        (input pc_t pc);
        rst = 0;
        rv = 0;
        predictor_only_recovery = 0;
        xv = 0;
        sv = 0;
        fv = 0;
        visibility = 0;
        rsv = 0;
        accepted = 0;
        release_count = 0;
        ar = 0;
        cr = 0;
        pending.delete();
        origins.delete();
        deferred_releases.delete();
        withhold_releases = 0;
        reserved_continuation_seen = 0;
        reset_pc = pc;
        image_base = pc_t'(RESET_VECTOR);
        expected_fault_pc = pc;
        repeat (2) @(negedge clk)
            ;
        rst = 1;
        if ($test$plusargs("EXHAUST_REQUEST"))
            force u_fetch.next_request_q = 64'hffffffffffffffff;
        if ($test$plusargs("EXHAUST_STREAM"))
            force u_fetch.stream_q = 64'hffffffffffffffff;
        if ($test$plusargs("EXHAUST_INSTRUCTION"))
            force u_fetch.u_aligner.next_id_q = 64'hffffffffffffffff;

        delivered = 0;
        cycle_count = 0;
        previous_valid = 0;
        hold_decode = 0;
        hold_responses = 0;
        protection_queries = 0;
        cache_accepts = 0;
        responses = 0;
        predictions_accepted = 0;
        denied_pc = '1;
        failed_pc = '1;
        check_fault = 0;
        check_sequence = 1;
        cancellation_tested = 0;
        retry_pending = 0;
        for (int i = 0; i < FTQ_EXTERNAL_RELEASES; i++)
            releases[i] = '0;
        for (int i = 0; i < 4096; i += 2)
            put16(i, 16'h0001);
    endtask
    task automatic step;
        int address;
        bit provenance;
        cycle_count++;
        assert (cycle_count < 20000)
        else
            $fatal(1, "fetch progress timeout delivered=%0d", delivered);
        ar = rng() % 4 != 0;
        cr = rng() % 3 != 0;
        rsv = 0;
        selected = -1;
        foreach (pending[i]) begin
            if (pending[i].delay_cycles > 0)
                pending[i].delay_cycles--;
            if (pending[i].delay_cycles == 0 && hold_responses == 0 &&
                (selected < 0 || rng() % 2 == 0))
                selected = i;
        end
        if (hold_responses > 0)
            hold_responses--;
        if (selected >= 0) begin
            rsv = 1;
            cache_rsp = pending[selected].response;
        end
        accepted = 0;
        release_count = 0;
        #1;
        if (!rv && !sv && !restart_valid && hold_decode == 0)
            accepted = prefix_count_t'(rng() % (int'(offered) + 1));
        if (hold_decode > 0)
            hold_decode--;
        #1;
        for (int i = 0; i < DECODE_WIDTH; i++)
            if (i < int'(accepted)) begin
                assert (check_sequence && delivered < expected_count)
                else
                    $fatal(1, "unexpected instruction");
                assert ({bundle[i].pc, bundle[i].raw, 4'(bundle[i].length),
                         bundle[i].raw_byte_valid} == expected[delivered])
                else
                    $fatal(1, "instruction sequence index=%0d pc=%h expected=%h", delivered,
                           bundle[i].pc, expected[delivered]);
                if (previous_valid)
                    assert (bundle[i].instr_id > previous_id)
                    else
                        $fatal(1, "instruction identity reuse");
                previous_id = bundle[i].instr_id;
                previous_valid = 1;
                provenance = 0;
                foreach (origins[j])
                    if (origins[j].ftq_ref == bundle[i].ftq_ref &&
                        block_base(origins[j].pc) == block_base(bundle[i].pc))
                        provenance = 1;
                assert (provenance)
                else
                    $fatal(1, "origin metadata");
                if (check_fault && bundle[i].pc == expected_fault_pc)
                    assert (bundle[i].fault.valid &&
                            bundle[i].fault.fault_addr == expected_fault_addr &&
                            bundle[i].fault.cause == expected_cause)
                    else
                        $fatal(1, "fault evidence");
                else
                    assert (!bundle[i].fault.valid)
                    else
                        $fatal(1, "unexpected fault");
                deferred_releases.push_back(ftq_release_t'{bundle[i].ftq_ref, bundle[i].instr_id});
                last_delivered = bundle[i];
                delivered++;
            end
        release_count = 0;
        if (!withhold_releases) begin
            while (deferred_releases.size() > 0 && int'(release_count) < FTQ_EXTERNAL_RELEASES)
            begin
                releases[release_count] = deferred_releases.pop_front();
                release_count++;
            end
        end
        if (u_fetch.admit && u_fetch.continuation && free_ftq == 1)
            reserved_continuation_seen = 1;
        #1;
        assert (!release_error)
        else
            $fatal(1, "reference release rejected");
        if (pcancel) begin
            cancelled_candidate_id = prediction_rsp.instruction.instr_id;
            retry_pending = 1;
        end
        if (pv && pr && retry_pending) begin
            assert (prediction.instruction.instr_id == cancelled_candidate_id)
            else
                $fatal(1, "retry identity changed");
            retry_pending = 0;
        end
        if (lv && lr)
            origins.push_back(lookup);
        if (av && ar)
            protection_queries++;
        if (cv && cr) begin
            assert (cache_accepts < protection_queries)
            else
                $fatal(1, "request before authorization");
            next_pending = '0;
            next_pending.response.request_id = cache.request_id;
            next_pending.delay_cycles = int'(rng() % 20) + 1;
            for (int p = 0; p < FETCH_PARCELS; p++)
                if (cache.requested_parcels[p]) begin
                    assert (pc_t'(cache.block_addr) + 64'(2 * p) != denied_pc)
                    else
                        $fatal(1, "unauthorized cache parcel");
                    address = int'(pc_t'(cache.block_addr) - image_base) + 2 * p;
                    if (address < 0 || address + 1 >= 4096 ||
                        pc_t'(cache.block_addr) + 64'(2 * p) == failed_pc)
                        next_pending.response.access_fault[p] = 1;
                    else begin
                        next_pending.response.data_valid[p] = 1;
                        next_pending.response.data[16 * p +: 16] = {memory[address + 1],
                                                                    memory[address]};
                    end
                end
            pending.push_back(next_pending);
            cache_accepts++;
        end
        if (rsv && rsr) begin
            unused_removed = pending[selected];
            pending.delete(selected);
            responses++;
            assert (!rejected)
            else
                $fatal(1, "model response rejected");
        end
        if (pov && por) begin
            predictions_accepted++;
            assert (u_fetch.candidate_ready && u_fetch.buffer_ready)
            else
                $fatal(1, "non-atomic prediction");
        end
        @(posedge clk);
        #1;
        @(negedge clk);
    endtask
    task automatic run_expected;
        while (delivered < expected_count)
            step();
    endtask
    task automatic overflow_case
        (input bit cancel_fault);
        fetch_req_id_t next_request;
        instr_id_t boundary;
        reset_case(pc_t'(RESET_VECTOR));
        hold_decode = 10000;
        expected_count = FETCH_BUFFER_SLOTS;
        for (int i = 0; i < FETCH_BUFFER_SLOTS; i++)
            expected[i] = {reset_pc + 64'(2 * i), 32'd1, 4'd1, 4'd3};
        put16(512, 16'h001f);
        while (u_fetch.unused_occupancy != fetch_buffer_count_t'(FETCH_BUFFER_SLOTS))
            step();
        boundary = u_fetch.last_published_q;
        next_request = u_fetch.next_request_q;
        recovery =
            '{REC_BRANCH, REC_ARCHITECTURAL, 1'b1, boundary, 1'b0, 1'b1, 64'hfffffffffffffffe};
        if ($test$plusargs("UNPUBLISHED_BOUNDARY"))
            recovery.boundary = boundary + 1;
        rv = 1;
        step();
        rv = 0;
        while (!u_fetch.candidate_valid || u_fetch.candidate.instruction.pc != 64'hfffffffffffffffe)
            step();
        repeat (32) begin
            step();
            assert (u_fetch.pc_overflow && u_fetch.pc == 64'hfffffffffffffffe &&
                    u_fetch.next_request_q == next_request + 1 && !cv && !u_fetch.candidate_ready &&
                    stop_reason == FETCH_RUNNING && u_fetch.candidate.instruction.fault.valid)
            else
                $fatal(1, "wrapped admission while fault publication stalled");
        end
        if (!cancel_fault) begin
            expected[expected_count] = {64'hfffffffffffffffe, 32'd0, 4'd0, 4'd0};
            expected_count++;
            check_fault = 1;
            expected_fault_pc = 64'hfffffffffffffffe;
            expected_fault_addr = expected_fault_pc;
            expected_cause = 1;
            hold_decode = 0;
            run_expected();
            boundary = last_delivered.instr_id;
        end
        recovery = '{REC_BRANCH, REC_ARCHITECTURAL, 1'b1, boundary, 1'b0, 1'b1, reset_pc + 64'd512};
        rv = 1;
        step();
        rv = 0;
        assert (!u_fetch.pc_overflow && !u_fetch.candidate_valid)
        else
            $fatal(1, "overflow recovery did not clear admission stop/candidate");
        check_fault = 0;
        expected[expected_count] = {reset_pc + 64'd512, 32'h1f, 4'd3, 4'd3};
        expected_count++;
        hold_decode = 0;
        run_expected();
        $display("PASS final-block overflow and recovery cancel_fault=%0d", cancel_fault);
    endtask

    initial begin
        if (!$value$plusargs("SEED=%d", seed))
            seed = 2026;
        random_state = 32'(seed);
        if (!$value$plusargs("MODEL_DIR=%s", model_dir))
            $fatal(1, "MODEL_DIR missing");
        if ($test$plusargs("TRACE")) begin
            $dumpfile("fetch.fst");
            $dumpvars;
        end
        for (int mode = 0; mode < 2; mode++) begin
            reset_case(pc_t'(RESET_VECTOR));
            single_live = mode == 1;
            file_handle = $fopen({model_dir, "/counts.txt"}, "r");
            scanned = $fscanf(file_handle, "%d %d", image_bytes, expected_count);
            $fclose(file_handle);
            assert (scanned == 2)
            else
                $fatal;
            $readmemh({model_dir, "/image.hex"}, memory, 0, image_bytes - 1);
            $readmemh({model_dir, "/expected.hex"}, expected, 0, expected_count - 1);
            hold_decode = 250;
            while (delivered < expected_count) begin
                if (mode == 0 && pov && !por && !cancellation_tested) begin
                    predictor_only_recovery = 1;
                    recovery = '0;
                    recovery.scope = REC_FRONTEND_ONLY;
                    recovery.boundary_valid = 1;
                    recovery.boundary = prediction_rsp.instruction.instr_id + 1;
                    cancellation_tested = 1;
                end
                step();
                predictor_only_recovery = 0;
            end
            repeat (40)
                step();
            assert (stop_reason == FETCH_FAULT_WAIT && wait_valid &&
                    wait_id == last_delivered.instr_id && cache_accepts == responses &&
                    free_ftq == ftq_count_t'(FTQ_ENTRIES))
            else
                $fatal(1, "linear completion");
            if (mode == 0)
                assert (cancellation_tested)
                else
                    $fatal(1, "prediction cancellation not exercised");
            $display("PASS mixed stream, continuation and cancellation mode=%0d", mode);
        end
        single_live = 1;
        reset_case(pc_t'(RESET_VECTOR));
        withhold_releases = 1;
        expected_count = 0;
        for (int b = 0; b < FTQ_ENTRIES + 2; b++) begin
            if (b > 0)
                put16(b * FETCH_BYTES, 16'h0010);
            if (b == FTQ_ENTRIES + 1) begin
                put16(b * FETCH_BYTES + 2, 16'h001f);
                expected[expected_count] = {reset_pc + 64'(b * FETCH_BYTES) + 64'd2, 32'h1f, 4'd3,
                                            4'd3};
                expected_count++;
            end else begin
                for (int p = (b == 0 ? 0 : 1); p < FETCH_PARCELS - 1; p++) begin
                    expected[expected_count] = {reset_pc + 64'(b * FETCH_BYTES + 2 * p), 32'd1,
                                                4'd1, 4'd3};
                    expected_count++;
                end
                put16(b * FETCH_BYTES + FETCH_BYTES - 2, 16'h0093);
                expected[expected_count] = {reset_pc + (64'(b) + 64'd1) * 64'(FETCH_BYTES) - 64'd2,
                                            32'h00100093, 4'd2, 4'd15};
                expected_count++;
            end
        end
        while (!reserved_continuation_seen)
            step();
        assert (free_ftq == 0 && deferred_releases.size() > 0)
        else
            $fatal(1, "full FTQ continuation setup");
        begin
            int before_completion;
            before_completion = delivered;
            while (delivered == before_completion)
                step();
        end
        withhold_releases = 0;
        run_expected();
        repeat (30)
            step();
        assert (free_ftq == ftq_count_t'(FTQ_ENTRIES))
        else
            $fatal(1, "successive split reclamation");
        $display("PASS reserved continuation with withheld downstream references");
        single_live = 0;
        reset_case(pc_t'(RESET_VECTOR));
        expected_count = FETCH_BUFFER_SLOTS + 2;
        for (int i = 0; i < FETCH_BUFFER_SLOTS; i++)
            expected[i] = {pc_t'(RESET_VECTOR) + 64'(2 * i), 32'd1, 4'd1, 4'd3};
        put32(FETCH_BUFFER_BYTES, 32'h008000ef);
        put16(FETCH_BUFFER_BYTES + 8, 16'h001f);
        expected[FETCH_BUFFER_SLOTS] = {pc_t'(RESET_VECTOR) + 64'(FETCH_BUFFER_BYTES), 32'h008000ef,
                                        4'd2, 4'd15};
        expected[FETCH_BUFFER_SLOTS + 1] = {pc_t'(RESET_VECTOR) + 64'(FETCH_BUFFER_BYTES) + 64'd8,
                                            32'h1f, 4'd3, 4'd3};
        hold_decode = 10000;
        while (!(pov && prediction_rsp.prediction.ras_action == RAS_PUSH && !por))
            step();
        repeat (12) begin
            step();
            assert (u_predictor.unused_speculative.count == 0)
            else
                $fatal(1, "RAS changed before instruction acceptance");
        end
        hold_decode = 0;
        run_expected();
        assert (u_predictor.unused_speculative.count == 1)
        else
            $fatal(1, "RAS action not applied exactly once");
        $display("PASS full-buffer atomic call acceptance");
        for (int fault_kind = 0; fault_kind < 2; fault_kind++) begin
            reset_case(pc_t'(RESET_VECTOR) + pc_t'(CACHE_LINE_BYTES) - 64'd2);
            put32(CACHE_LINE_BYTES - 2, 32'h12340093);
            if (fault_kind == 0)
                denied_pc = pc_t'(RESET_VECTOR) + pc_t'(CACHE_LINE_BYTES);
            else
                failed_pc = pc_t'(RESET_VECTOR) + pc_t'(CACHE_LINE_BYTES);
            expected_count = 1;
            expected[0] = {reset_pc, 32'h0093, 4'd2, 4'd3};
            check_fault = 1;
            expected_fault_addr = reset_pc + 2;
            expected_cause = 1;
            run_expected();
            repeat (30)
                step();
            assert (stop_reason == FETCH_FAULT_WAIT)
            else
                $fatal;
        end
        overflow_case(0);
        overflow_case(1);
        reset_case((64'd1 << PADDR_WIDTH) - pc_t'(FETCH_BYTES));
        image_base = reset_pc;
        expected_count = FETCH_PARCELS + 1;
        for (int i = 0; i < FETCH_PARCELS; i++)
            expected[i] = {reset_pc + 64'(2 * i), 32'd1, 4'd1, 4'd3};
        expected[FETCH_PARCELS] = {(64'd1 << PADDR_WIDTH), 32'd0, 4'd0, 4'd0};
        check_fault = 1;
        expected_fault_pc = 64'd1 << PADDR_WIDTH;
        expected_fault_addr = expected_fault_pc;
        expected_cause = 1;
        run_expected();
        assert (cache_accepts == 1 && !u_fetch.pc_overflow)
        else
            $fatal(1, "physical address limit aliased or falsely overflowed");
        $display("PASS physical-limit crossing without truncation");
        for (int bad = 0; bad < 2; bad++) begin
            reset_case(bad == 0 ? (64'd1 << PADDR_WIDTH) : pc_t'(RESET_VECTOR) + 64'd1);
            expected_count = 1;
            expected[0] = {reset_pc, 32'd0, 4'd0, 4'd0};
            check_fault = 1;
            expected_fault_addr = reset_pc;
            expected_cause = bad == 0 ? 1 : 0;
            run_expected();
            assert (cache_accepts == 0)
            else
                $fatal(1, "invalid address reached cache");
        end
        reset_case(pc_t'(RESET_VECTOR) + pc_t'(FETCH_BYTES) - 64'd2);
        put32(FETCH_BYTES - 2, 32'h0080006f);
        put16(FETCH_BYTES + 6, 16'h001f);
        denied_pc = pc_t'(RESET_VECTOR) + pc_t'(FETCH_BYTES) + 64'd2;
        expected_count = 2;
        expected[0] = {reset_pc, 32'h0080006f, 4'd2, 4'd15};
        expected[1] = {reset_pc + 64'd8, 32'h1f, 4'd3, 4'd3};
        run_expected();
        $display("PASS split branch and unused denied suffix");
        reset_case(pc_t'(RESET_VECTOR));
        put32(0, 32'h00050067);
        put16(4, 16'h001f);
        expected_count = 1;
        expected[0] = {reset_pc, 32'h00050067, 4'd2, 4'd15};
        run_expected();
        assert (stop_reason == FETCH_INDIRECT_WAIT && pwait && pwait_id == last_delivered.instr_id)
        else
            $fatal(1, "indirect owner did not drain");
        resolution =
            '{last_delivered.instr_id, 1'b1, reset_pc + 64'd4, reset_pc + 64'd4, 1'b0, 1'b1,
              last_delivered};
        xv = 1;
        #1;
        assert (xr)
        else
            $fatal;
        step();
        xv = 0;
        expected_count = 2;
        expected[1] = {reset_pc + 64'd4, 32'h1f, 4'd3, 4'd3};
        run_expected();
        assert (!pwait)
        else
            $fatal(1, "explicit sequential restart");
        $display("PASS indirect wait drains and sequential-PC restart");
        reset_case(pc_t'(RESET_VECTOR) + pc_t'(FETCH_BYTES) - 64'd2);
        put32(FETCH_BYTES - 2, 32'h12340093);
        put16(512, 16'h001f);
        expected_count = 1;
        expected[0] = {pc_t'(RESET_VECTOR) + 64'd512, 32'h1f, 4'd3, 4'd3};
        hold_decode = 200;
        while (!u_fetch.carry.valid)
            step();
        rv = 1;
        recovery = '{
            REC_BRANCH, REC_ARCHITECTURAL, 1'b0, 64'd0, 1'b0, 1'b1, pc_t'(RESET_VECTOR) + 64'd512};
        step();
        rv = 0;
        hold_decode = 0;
        run_expected();
        $display("PASS carry recovery and stale transactions");
        reset_case(pc_t'(RESET_VECTOR));
        hold_decode = 1000;
        put16(512, 16'h001f);
        expected_count = 3;
        expected[0] = {reset_pc, 32'd1, 4'd1, 4'd3};
        expected[1] = {reset_pc + 64'd2, 32'd1, 4'd1, 4'd3};
        expected[2] = {reset_pc + 64'd512, 32'h1f, 4'd3, 4'd3};
        while (u_fetch.unused_occupancy < 4)
            step();
        rv = 1;
        recovery =
            '{REC_BRANCH, REC_ARCHITECTURAL, 1'b1, u_fetch.u_buffer.records_q[1].instr_id, 1'b0,
              1'b1,       reset_pc + 64'd512};
        step();
        rv = 0;
        hold_decode = 0;
        run_expected();
        $display("PASS recovery preserves previous-stream prefix");
        reset_case(pc_t'(RESET_VECTOR));
        expected_count = 0;
        hold_decode = 500;
        hold_responses = 100;
        while (cache_accepts < 2)
            step();
        sync_scope = '{REC_SYNCHRONIZATION,          REC_FRONTEND_ONLY, 1'b0, 64'd0, 1'b0, 1'b1,
                       pc_t'(RESET_VECTOR) + 64'd512};
        sv = 1;
        fv = 1;
        #1;
        assert (sr && fr)
        else
            $fatal;
        step();
        sv = 0;
        fv = 0;
        put16(512, 16'h001f);
        repeat (20) begin
            step();
            assert (!sync_done && stop_reason == FETCH_SYNC_WAIT)
            else
                $fatal(1, "premature visibility");
        end
        while (pending.size() != 0)
            step();
        visibility = 1;
        while (!sync_done)
            step();
        visibility = 0;
        expected_count = 1;
        expected[0] = {pc_t'(RESET_VECTOR) + 64'd512, 32'h1f, 4'd3, 4'd3};
        hold_decode = 0;
        run_expected();
        $display("PASS fetch-side FENCE.I visibility/drain model");
        assert (predictions_accepted >= 0 &&
                unused_removed.response.request_id < 64'hffffffffffffffff)
        else
            $fatal;
        $display("PASS fetch unit seed=%0d", seed);
        $finish;
    end
    initial begin
        #2000000;
        $fatal(1, "fetch unit timeout");
    end
endmodule
