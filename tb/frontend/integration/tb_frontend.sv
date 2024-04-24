module tb_frontend
    #(parameter bit BENCHMARK = 0);
    import eisoc_config_pkg::*;
    import eisoc_types_pkg::*;
    import eisoc_isa_pkg::*;
    import eisoc_frontend_pkg::*;
    import eisoc_opcode_pkg::*;
    import eisoc_decode_pkg::*;
    import eisoc_predictor_pkg::*;
    import eisoc_fetch_pkg::*;
    import eisoc_frontend_integration_pkg::*;

    localparam pc_t BASE = pc_t'(RESET_VECTOR);
    localparam int IMAGE_BYTES = 8192;
    localparam int BACKEND_CAPACITY = BACKEND_RELEASE_CAPACITY;
    logic clk = 0, rst = 0, single_live;
    pc_t reset_pc, access_pc;
    logic access_valid, access_ready, cache_valid, cache_ready, response_valid, response_ready;
    fetch_parcel_mask_t executable;
    fetch_block_req_t cache_req;
    fetch_block_rsp_t response;
    decode_out_count_t rename_count, rename_capacity, rename_transfer;
    decoded_bundle_t rename_bundle;
    logic resolution_valid, resolution_ready, recovery_valid, recovery_ready;
    branch_resolution_t resolution;
    recovery_t recovery, restart, fence_scope;
    logic restart_valid, restart_ready;
    retire_count_t retire_offer, retire_accept;
    retire_bundle_t retire_bundle;
    backend_release_count_t backend_cancel_count;
    backend_release_batch_t backend_cancel;
    logic fence_valid, fence_ready, fence_done, cache_sync_valid, cache_sync_ready, cache_sync_done;
    frontend_status_t status;
    resolution_verdict_t unused_resolution_verdict;
    logic unused_restart_pending;

    eisoc_frontend u_dut(.resolution_verdict_o(unused_resolution_verdict), .restart_pending_o(unused_restart_pending), .clk_i(clk),
                         .rst_ni(rst),
                         .reset_pc_i(reset_pc),
                         .single_live_i(single_live),
                         .access_valid_o(access_valid),
                         .access_ready_i(access_ready),
                         .access_pc_o(access_pc),
                         .executable_i(executable),
                         .cache_valid_o(cache_valid),
                         .cache_ready_i(cache_ready),
                         .cache_o(cache_req),
                         .response_valid_i(response_valid),
                         .response_ready_o(response_ready),
                         .response_i(response),
                         .rename_count_o(rename_count),
                         .rename_bundle_o(rename_bundle),
                         .rename_capacity_i(rename_capacity),
                         .rename_transfer_count_o(rename_transfer),
                         .resolution_valid_i(resolution_valid),
                         .resolution_ready_o(resolution_ready),
                         .resolution_i(resolution),
                         .recovery_valid_i(recovery_valid),
                         .recovery_ready_o(recovery_ready),
                         .recovery_i(recovery),
                         .restart_valid_o(restart_valid),
                         .restart_ready_i(restart_ready),
                         .restart_o(restart),
                         .retire_offer_count_i(retire_offer),
                         .retire_bundle_i(retire_bundle),
                         .retire_accept_count_o(retire_accept),
                         .backend_cancel_count_i(backend_cancel_count),
                         .backend_cancel_i(backend_cancel),
                         .fence_valid_i(fence_valid),
                         .fence_ready_o(fence_ready),
                         .fence_i(fence_scope),
                         .fence_done_o(fence_done),
                         .cache_sync_valid_o(cache_sync_valid),
                         .cache_sync_ready_i(cache_sync_ready),
                         .cache_sync_done_i(cache_sync_done),
                         .status_o(status));

    always
        #5 clk <= !clk;

    typedef struct packed {
        fetch_block_rsp_t payload;
        int due;
    } cache_job_t;

    typedef struct packed {
        decoded_instr_t record;
        int resolve_at;
        bit resolved;
        bit taken;
        pc_t next_pc;
    } backend_job_t;

    typedef enum { IN_FETCH, IN_DECODE, IN_BACKEND, RETIRED, CANCELLED } owner_e;

    typedef struct packed {
        int cycles, published, delivered, retired, cancelled, bytes_returned;
        int ftq_stall, fetch_stall, decode_stall, prediction_wait;
        int branches, misses, btb_lookups, btb_hits, indirects, indirect_misses;
        int ras_predictions, ras_hits, recovery_cycles, replay_cycles;
        int ftq_sum, ftq_max, outstanding_sum, outstanding_max;
        int recoveries, reordered, same_edge_response, peak_decode, peak_fetch, peak_backend;
        int peak_actions, peak_training, branch_redirects;
        int restart_latency_sum, restart_latency_count, restart_latency_max;
    } metrics_t;

    byte unsigned image[IMAGE_BYTES];
    cache_job_t pending[$];
    backend_job_t backend[$];
    ftq_release_t delayed_release[$];
    owner_e owners[instr_id_t];
    fetched_instr_t original[instr_id_t];
    pc_t origin_pc[fetch_req_id_t];
    ftq_ref_t origin_ref[fetch_req_id_t];
    ftq_ref_t ingress_ref[instr_id_t];
    decoded_instr_t last_delivered, unused_last_retired;
    pc_t expected_pc, denied_pc, failed_pc;
    metrics_t stats;
    int cycle, workload, conditional_no, visibility_delay, recovery_started, backend_limit;
    int multi_owner_limited, retirement_training_limited;
    int sync_requests, sync_completions, restart_count, correction_count;
    int seed, cache_delay, branch_delay, modification_offset;
    int hold_rename, hold_retire, hold_response, hold_restart, hold_resolve;
    int offered_peak, simultaneous_cancel_peak, cancellation_sources_peak;
    bit random_service, auto_resolve, auto_retire, check_retired_path, override_window;
    bit fence_accepted, fence_completed, saw_stale, saw_full, saw_carry, saw_reused;
    bit stale_release_expected;
    prediction_t injected_prediction;
    prediction_rsp_t injected_response;
    logic [31 : 0] rng_state;
    string model_path;
    int model_file, model_rows, model_pc, model_length;
    raw_instr_t model_raw;
    logic [3 : 0] model_valid;

    function automatic int
        unsigned random_word();
        rng_state ^= rng_state << 13;
        rng_state ^= rng_state >> 17;
        rng_state ^= rng_state << 5;
        return rng_state;
    endfunction

    function automatic raw_instr_t insn_at
        (input pc_t pc,
         input int length);
        raw_instr_t value;
        int offset;
        value = '0;
        offset = int'(pc - BASE);
        for (int i = 0; i < length; i++)
            if (offset + i >= 0 && offset + i < IMAGE_BYTES)
                value[8 * i +: 8] = image[offset + i];
        return value;
    endfunction

    function automatic raw_instr_t jal
        (input logic [4 : 0] rd,
         input logic [20 : 1] displacement);
        return{displacement[20],
               displacement[10 : 1],
               displacement[11],
               displacement[19 : 12],
               rd,
               7'h6f};
    endfunction

    task automatic put16
        (input int offset,
         input logic [15 : 0] raw);
        image[offset] = raw[7 : 0];
        image[offset + 1] = raw[15 : 8];
    endtask

    task automatic put32
        (input int offset,
         input raw_instr_t raw);
        put16(offset, raw[15 : 0]);
        put16(offset + 2, raw[31 : 16]);
    endtask

    function automatic bit killed
        (input recovery_t unused_scope,
         input instr_id_t id,
         input bit frontend);
        if (!frontend && unused_scope.scope == REC_FRONTEND_ONLY)
            return 0;
        if (!unused_scope.boundary_valid)
            return 1;
        return unused_scope.boundary_inclusive ? id >= unused_scope.boundary
                                               : id > unused_scope.boundary;
    endfunction

    task automatic clear_case
        (input pc_t start_pc);
        rst = 0;
        reset_pc = start_pc;
        single_live = 0;
        access_ready = 0;
        cache_ready = 0;
        response_valid = 0;
        response = '0;
        rename_capacity = '0;
        resolution_valid = 0;
        resolution = '0;
        recovery_valid = 0;
        recovery = '0;
        restart_ready = 0;
        retire_offer = '0;
        retire_bundle = '0;
        backend_cancel_count = '0;
        for (int i = 0; i < BACKEND_RELEASE_CAPACITY; i++)
            backend_cancel[i] = '0;
        fence_valid = 0;
        fence_scope = '0;
        cache_sync_ready = 0;
        cache_sync_done = 0;
        pending.delete();
        backend.delete();
        delayed_release.delete();
        owners.delete();
        original.delete();
        ingress_ref.delete();
        origin_pc.delete();
        origin_ref.delete();
        repeat (2) @(negedge clk)
            ;
        rst = 1;
        expected_pc = start_pc;
        denied_pc = '1;
        failed_pc = '1;
        cycle = 0;
        workload = 0;
        conditional_no = 0;
        visibility_delay = -1;
        recovery_started = -1;
        backend_limit = BACKEND_CAPACITY;
        multi_owner_limited = 0;
        retirement_training_limited = 0;
        sync_requests = 0;
        sync_completions = 0;
        restart_count = 0;
        correction_count = 0;
        cache_delay = 3;
        branch_delay = 6;
        modification_offset = -1;
        hold_rename = 0;
        hold_retire = 0;
        hold_response = 0;
        hold_restart = 0;
        hold_resolve = 0;
        offered_peak = 0;
        simultaneous_cancel_peak = 0;
        cancellation_sources_peak = 0;
        random_service = 1;
        auto_retire = 1;
        auto_resolve = 1;
        check_retired_path = 1;
        stale_release_expected = 0;
        override_window = 0;
        fence_accepted = 0;
        fence_completed = 0;
        saw_stale = 0;
        saw_full = 0;
        saw_carry = 0;
        saw_reused = 0;
        stats = '0;
        unused_last_retired = '0;
        last_delivered = '0;
        for (int i = 0; i < IMAGE_BYTES; i += 2)
            put16(i, 16'h0001);
    endtask

    task automatic check_ras;
        ras_state_t spec, committed;
        ras_action_record_t action;
        pc_t stack[$];
        int addr, cursor;
        instr_id_t previous_id;
        stack.delete();
        spec = u_dut.u_predictor.unused_speculative;
        committed = u_dut.u_predictor.unused_committed;
        for (int i = int'(committed.count); i > 0; i--) begin
            addr = (int'(committed.next_push) + RAS_ENTRIES - i) % RAS_ENTRIES;
            stack.push_back(committed.addresses[addr]);
        end
        cursor = int'(committed.next_push);
        previous_id = 0;
        for (int i = 0; i < int'(u_dut.u_predictor.unused_log_count); i++) begin
            action = u_dut.u_predictor.u_ras_recovery.log_q[i];
            assert (owners.exists(action.instr_id) != 0 &&
                    (i == 0 || action.instr_id > previous_id))
            else
                $fatal(1, "invalid RAS action order");
            previous_id = action.instr_id;
            assert (action.stream_id == original[action.instr_id].stream_id)
            else
                $fatal(1, "RAS action stream provenance");
            assert (action.frontend_owned ? owners[action.instr_id] inside {IN_FETCH, IN_DECODE}
                                          : owners[action.instr_id] == IN_BACKEND)
            else
                $fatal(1, "RAS ownership mismatch");
            case (action.action)
                RAS_POP, RAS_POP_PUSH:
                    if (stack.size() != 0) begin
                        stack.delete(stack.size() - 1);
                        cursor = (cursor + RAS_ENTRIES - 1) % RAS_ENTRIES;
                    end
                default:
                    ;
            endcase
            case (action.action)
                RAS_PUSH, RAS_POP_PUSH: begin
                    if (stack.size() == RAS_ENTRIES)
                        stack.delete(0);
                    stack.push_back(action.return_address);
                    cursor = (cursor + 1) % RAS_ENTRIES;
                end
                default:
                    ;
            endcase
        end
        assert (int'(spec.count) == stack.size() && int'(spec.next_push) == cursor)
        else
            $fatal(1,
                   {"RAS replay state workload=%0d cycle=%0d depth=%0d expected=%0d pointer=%0d ",
                    "expected=%0d"},
                   workload, cycle, spec.count, stack.size(), spec.next_push, cursor);
        assert ((stack.size() != 0) == u_dut.u_predictor.ras_top_valid)
        else
            $fatal(1, "RAS top presence");
        if (stack.size() != 0)
            assert (stack[stack.size() - 1] == u_dut.u_predictor.ras_top)
            else
                $fatal(1, "RAS top address");
        foreach (stack[i]) begin
            addr = (int'(spec.next_push) + RAS_ENTRIES - stack.size() + i) % RAS_ENTRIES;
            assert (spec.addresses[addr] == stack[i])
            else
                $fatal(1, "RAS replay contents");
        end
    endtask

    task automatic check_ownership;
        int live, ftq_live, fetched_live, decoded_live, backend_live, released, squashed;
        int checked[instr_id_t];
        ftq_entry_t unused_entry;
        instr_id_t id;
        live = 0;
        fetched_live = 0;
        decoded_live = 0;
        backend_live = 0;
        released = 0;
        squashed = 0;
        ftq_live = 0;
        checked.delete();
        foreach (owners[i]) begin
            case (owners[i])
                IN_FETCH:
                    fetched_live++;
                IN_DECODE:
                    decoded_live++;
                IN_BACKEND:
                    backend_live++;
                RETIRED:
                    released++;
                CANCELLED:
                    squashed++;
                default:
                    $fatal(1, "invalid owner state");
            endcase
        end
        live = fetched_live + decoded_live + backend_live;
        assert (stats.published == live + released + squashed &&
                fetched_live == int'(u_dut.u_fetch.unused_occupancy) &&
                decoded_live == int'(u_dut.u_decode.u_buffer.count_q) &&
                backend_live == backend.size() && released == stats.retired &&
                squashed == stats.cancelled)
        else
            $fatal(1, "frontend instruction conservation");
        for (int i = 0; i < FTQ_ENTRIES; i++) begin
            unused_entry = u_dut.u_fetch.u_ftq.entries_q[i];
            for (int j = 0; j < FTQ_OWNER_SLOTS; j++) begin
                if (unused_entry.owners_valid[j]) begin
                    id = unused_entry.owners[j];
                    assert (unused_entry.allocated && owners.exists(id) != 0 &&
                            owners[id] inside {IN_FETCH, IN_DECODE, IN_BACKEND} &&
                            ingress_ref[id].index == ftq_idx_t'(i) &&
                            ingress_ref[id].generation == unused_entry.generation &&
                            checked.exists(id) == 0 &&
                            block_base(original[id].pc) == block_base(unused_entry.origin.pc))
                    else
                        $fatal(1,
                               {"frontend FTQ conservation id=%0d state=%0d ref=%h slot=%0d ",
                                "gen=%0d seen=%0d"},
                               id, owners[id], ingress_ref[id], i, unused_entry.generation,
                               checked.exists(id));
                    checked[id] = 1;
                    ftq_live++;
                end
            end
        end
        assert (ftq_live == live)
        else
            $fatal(1, "frontend FTQ conservation");
        assert (pending.size() ==
                int'(u_dut.u_fetch.u_tracker.accepted_q - u_dut.u_fetch.u_tracker.completed_q))
        else
            $fatal(1, "external transaction conservation");
        if (!u_dut.u_predictor.busy && !u_dut.u_predictor.ras_recovery_valid &&
            !u_dut.u_predictor.ras_correction_valid)
            check_ras();
    endtask

    event step_begin, step_end;

    task automatic step;
        -> step_begin;
        @step_end;
    endtask

    initial
        forever begin
            @step_begin;
            advance();
            -> step_end;
        end

    task automatic advance;
        int selected, resolve_index, slots, offset, outstanding, allocated;
        int reserve, old_cancelled, notify_count, retire_branches, restart_latency;
        int release_sources, accepted_training_lane;
        bit did_recover, external_event, cache_request_fire, did_fence, did_complete;
        bit taken, redirect_needed;
        pc_t target, next_pc;
        recovery_t applied;
        cache_job_t cache_job;
        backend_job_t job;
        fetched_instr_t fetched;
        prediction_t prediction;

        cycle++;
        assert (cycle <= 30000)
        else
            $fatal(1, "integrated progress watchdog workload=%0d pc=%h delivered=%0d retired=%0d",
                   workload, u_dut.u_fetch.pc, stats.delivered, stats.retired);

        access_ready = !random_service || random_word() % 5 != 0;
        cache_ready = !random_service || random_word() % 4 != 0;
        restart_ready = hold_restart == 0 && (!random_service || random_word() % 5 != 0);
        rename_capacity =
            hold_rename > 0
                ? '0
                : decode_out_count_t'(random_service ? random_word() % (RENAME_WIDTH + 1)
                                                     : RENAME_WIDTH);
        if (int'(rename_capacity) > backend_limit - backend.size())
            rename_capacity = decode_out_count_t'(backend_limit - backend.size());

        selected = -1;
        foreach (pending[i])
            if (pending[i].due <= cycle && hold_response == 0)
                selected = i;
        response_valid = selected >= 0;
        response = response_valid ? pending[selected].payload : fetch_block_rsp_t'('0);
        cache_sync_ready = !random_service || random_word() % 3 != 0;
        cache_sync_done = visibility_delay == cycle;
        if (cache_sync_done && modification_offset >= 0)
            put32(modification_offset, 32'h00700313);

        resolution = '0;
        resolve_index = -1;
        taken = 0;
        target = '0;
        next_pc = '0;
        if (auto_resolve && hold_resolve == 0)
            foreach (backend[i])
                if (resolve_index == -1 && !backend[i].resolved) begin
                    if (backend[i].resolve_at <= cycle)
                        resolve_index = i;
                    break;
                end
        resolution_valid = resolve_index >= 0;
        if (resolution_valid) begin
            fetched = backend[resolve_index].record.fetched;
            prediction = fetched.prediction;
            taken = prediction.cf_type != CF_CONDITIONAL ||
                    (workload == 6 ? (conditional_no % 2 == 0)
                                   : (workload == 3 ? conditional_no % 8 != 7 : 1'b0));
            if (workload == 9 && prediction.cf_type == CF_CONDITIONAL)
                taken = backend[resolve_index].taken;
            target = fetched.pc + pc_t'(backend[resolve_index].record.immediate);
            if (prediction.cf_type == CF_INDIRECT_JUMP) begin
                case (workload)
                    4:
                        target = BASE + 4;
                    9:
                        target = BASE + 12;
                    10:
                        target = fetched.raw[19 : 15] == 5'd5 ? BASE + 12 : BASE + 4;
                    default:
                        target = BASE;
                endcase
            end
            next_pc = taken ? target : fetched.pc + pc_t'(instr_length_bytes(fetched.length));
            resolution = '{fetched.instr_id, taken, target, next_pc, 1'b0, 1'b1, fetched};
        end

        retire_offer = '0;
        retire_bundle = '0;
        slots = random_service ? int'(random_word() % (COMMIT_WIDTH + 1)) : COMMIT_WIDTH;
        if (model_file != 0 && slots > 1)
            slots = 1;
        if (auto_retire && hold_retire == 0)
            for (int i = 0; i < slots && i < backend.size(); i++) begin
                job = backend[i];
                fetched = job.record.fetched;
                if (job.record.disposition == DISP_EXCEPTION ||
                    (!job.resolved && !override_window) ||
                    (job.record.opcode == OP_FENCE_I && !fence_completed))
                    break;
                retire_bundle[i].reference = '{fetched.ftq_ref, fetched.instr_id};
                retire_bundle[i].training_required = fetched.prediction.cf_type != CF_NONE;
                retire_bundle[i].training = '{fetched.instr_id,
                                              fetched.pc,
                                              fetched.length,
                                              fetched.prediction.cf_type,
                                              job.taken,
                                              job.next_pc,
                                              fetched.prediction.ras_action};
                retire_offer++;
            end

        #1;
        external_event = recovery_valid && recovery_ready;
        did_recover =
            external_event || (restart_valid && restart_ready) || (fence_valid && fence_ready);
        applied =
            external_event ? recovery : (restart_valid && restart_ready ? restart : fence_scope);
        backend_cancel_count = '0;
        if (did_recover)
            foreach (backend[i])
                if (killed(applied, backend[i].record.fetched.instr_id, 0)) begin
                    fetched = backend[i].record.fetched;
                    backend_cancel[backend_cancel_count] = '{fetched.ftq_ref, fetched.instr_id};
                    backend_cancel_count++;
                end
        foreach (delayed_release[i]) begin
            backend_cancel[backend_cancel_count] = delayed_release[i];
            backend_cancel_count++;
        end

        #1;
        assert (status.release_error == stale_release_expected && !status.response_rejected)
        else
            $fatal(1, "frontend ownership or response protocol error");
        if (status.correction_active && rename_transfer != 0)
            assert (rename_bundle[int'(rename_transfer) - 1].fetched.instr_id <
                    u_dut.correction_instr)
            else
                $fatal(1, "correcting instruction escaped before repair");
        if (status.correction_active)
            assert (u_dut.fetch_accept == 0)
            else
                $fatal(1, "younger instruction escaped correction barrier");

        stats.cycles++;
        notify_count = 0;
        retire_branches = 0;
        for (int i = 0; i < int'(rename_count); i++)
            if (rename_bundle[i].fetched.prediction.ras_action != RAS_NONE ||
                rename_bundle[i].fetched.prediction.resolution_required)
                notify_count++;
        if (notify_count > 1 && int'(rename_capacity) >= int'(rename_count) &&
            rename_transfer < rename_count)
            multi_owner_limited++;
        for (int i = 0; i < int'(retire_offer); i++)
            if (retire_bundle[i].training_required)
                retire_branches++;
        if (retire_branches > 1 && retire_accept < retire_offer && u_dut.train_valid)
            retirement_training_limited++;

        if (did_recover && applied.redirect_valid)
            recovery_started = cycle;
        if (u_dut.u_fetch.admit && recovery_started >= 0) begin
            restart_latency = cycle - recovery_started;
            stats.restart_latency_sum += restart_latency;
            stats.restart_latency_count++;
            if (restart_latency > stats.restart_latency_max)
                stats.restart_latency_max = restart_latency;
            recovery_started = -1;
        end
        cache_request_fire = cache_valid && cache_ready;
        if (response_valid && response_ready) begin
            stats.bytes_returned += 2 * $countones(response.data_valid);
            if (selected != 0)
                stats.reordered++;
            if (u_dut.u_fetch.cancel_work) begin
                stats.same_edge_response++;
                saw_stale = 1;
            end
            pending.delete(selected);
        end
        if (cache_request_fire) begin
            assert (cache_req.requested_parcels != 0)
            else
                $fatal(1, "empty cache access");
            cache_job = '0;
            cache_job.payload.request_id = cache_req.request_id;
            cache_job.due = cycle + cache_delay + (random_service ? int'(random_word() % 17) : 0);
            for (int i = 0; i < FETCH_PARCELS; i++)
                if (cache_req.requested_parcels[i]) begin
                    target = pc_t'(cache_req.block_addr) + pc_t'(2 * i);
                    assert (target != denied_pc && target >= BASE &&
                            target + 1 < BASE + pc_t'(IMAGE_BYTES))
                    else
                        $fatal(1, "unauthorized cache access");
                    offset = int'(target - BASE);
                    if (target == failed_pc)
                        cache_job.payload.access_fault[i] = 1;
                    else begin
                        cache_job.payload.data[16 * i +: 16] = {image[offset + 1], image[offset]};
                        cache_job.payload.data_valid[i] = 1;
                    end
                end
            pending.push_back(cache_job);
        end
        outstanding = pending.size();
        allocated = FTQ_ENTRIES - int'(status.free_ftq);
        stats.outstanding_sum += outstanding;
        stats.ftq_sum += allocated;
        if (outstanding > stats.outstanding_max)
            stats.outstanding_max = outstanding;
        if (allocated > stats.ftq_max)
            stats.ftq_max = allocated;
        if (int'(u_dut.u_decode.u_buffer.count_q) > stats.peak_decode)
            stats.peak_decode = int'(u_dut.u_decode.u_buffer.count_q);
        if (int'(u_dut.u_fetch.unused_occupancy) > stats.peak_fetch)
            stats.peak_fetch = int'(u_dut.u_fetch.unused_occupancy);
        if (backend.size() > stats.peak_backend)
            stats.peak_backend = backend.size();
        if (int'(u_dut.u_predictor.unused_log_count) > stats.peak_actions)
            stats.peak_actions = int'(u_dut.u_predictor.unused_log_count);
        if (int'(u_dut.u_predictor.u_training.count_q) > stats.peak_training)
            stats.peak_training = int'(u_dut.u_predictor.u_training.count_q);
        if (int'(rename_count) > offered_peak)
            offered_peak = int'(rename_count);
        if (!u_dut.u_fetch.alloc_ready && status.stop_reason == FETCH_RUNNING &&
            !u_dut.predictor_blocked && !u_dut.u_fetch.cancel_work && !u_dut.u_fetch.pc_overflow &&
            (!single_live || u_dut.u_fetch.live_blocks == 0))
            stats.ftq_stall++;
        if (u_dut.u_fetch.enqueue && !u_dut.u_fetch.buffer_ready)
            stats.fetch_stall++;
        if (u_dut.fetch_count > u_dut.fetch_accept && !u_dut.decode_recovery_valid)
            stats.decode_stall++;
        if (u_dut.u_fetch.candidate_valid && !u_dut.u_fetch.bypass && !u_dut.prediction_rsp_valid)
            stats.prediction_wait++;
        if (u_dut.lookup_rsp_valid && u_dut.lookup_rsp_ready) begin
            stats.btb_lookups++;
            if (u_dut.lookup_rsp.candidate.hit)
                stats.btb_hits++;
        end
        if (u_dut.u_predictor.busy)
            stats.recovery_cycles++;
        if (u_dut.u_predictor.u_ras_recovery.phase_q == 2'd3)
            stats.replay_cycles++;
        saw_full |= allocated == FTQ_ENTRIES;
        saw_carry |= u_dut.u_fetch.carry.valid;
        if (u_dut.u_fetch.admit) begin
            origin_pc[u_dut.u_fetch.admission.request_id] = u_dut.u_fetch.admission.pc;
            origin_ref[u_dut.u_fetch.admission.request_id] = u_dut.u_fetch.admission.ftq_ref;
            saw_reused |= u_dut.u_fetch.admission.ftq_ref.generation > 1;
        end
        if (u_dut.correction_valid && u_dut.correction_ready)
            correction_count++;
        if (u_dut.u_fetch.candidate_ready) begin
            fetched = u_dut.u_fetch.published;
            reserve = int'(fetched.length == ILEN_32 ? 4 : 2);
            assert (owners.exists(fetched.instr_id) == 0 &&
                    origin_ref[u_dut.u_fetch.candidate.origin_request_id] == fetched.ftq_ref &&
                    block_base(origin_pc[u_dut.u_fetch.candidate.origin_request_id]) ==
                        block_base(fetched.pc))
            else
                $fatal(1, "publication identity or provenance");
            if (!fetched.fault.valid)
                assert (fetched.raw == insn_at(fetched.pc, reserve))
                else
                    $fatal(1, "published encoding differs from executable image");
            original[fetched.instr_id] = fetched;
            ingress_ref[fetched.instr_id] = fetched.ftq_ref;
            owners[fetched.instr_id] = IN_FETCH;
            stats.published++;
            if (fetched.prediction.indirect_wait)
                assert (fetched.prediction.resolution_required && !fetched.prediction.target_valid)
                else
                    $fatal(1, "indirect wait prediction metadata");
            if (fetched.prediction.cf_type == CF_INDIRECT_JUMP) begin
                stats.indirects++;
                if (!fetched.prediction.target_valid)
                    stats.indirect_misses++;
            end
        end
        for (int i = 0; i < int'(u_dut.fetch_accept); i++) begin
            fetched = u_dut.fetched[i];
            assert (owners[fetched.instr_id] == IN_FETCH && original[fetched.instr_id] == fetched)
            else
                $fatal(1, "fetch-to-decode ownership");
            owners[fetched.instr_id] = IN_DECODE;
        end
        for (int i = 0; i < int'(rename_transfer); i++) begin
            last_delivered = rename_bundle[i];
            fetched = last_delivered.fetched;
            assert (owners[fetched.instr_id] == IN_DECODE &&
                    original[fetched.instr_id].pc == fetched.pc &&
                    original[fetched.instr_id].raw == fetched.raw &&
                    ingress_ref[fetched.instr_id] == fetched.ftq_ref)
            else
                $fatal(1, "decode-to-backend identity or payload");
            owners[fetched.instr_id] = IN_BACKEND;
            job = '0;
            job.record = last_delivered;
            job.next_pc = fetched.pc + pc_t'(instr_length_bytes(fetched.length));
            job.resolved = fetched.prediction.cf_type == CF_NONE;
            if (workload == 9 && fetched.prediction.cf_type == CF_CONDITIONAL)
                job.taken = 1'(random_word());
            job.resolve_at = cycle + branch_delay + (random_service ? int'(random_word() % 12) : 0);
            backend.push_back(job);
            stats.delivered++;
        end

        if (resolution_valid && resolution_ready) begin
            prediction = resolution.instruction.prediction;
            redirect_needed = prediction.resolution_required || !prediction.valid ||
                              !prediction.direction_valid ||
                              prediction.predicted_taken != resolution.actual_taken ||
                              (resolution.actual_taken &&
                               (!prediction.target_valid ||
                                prediction.predicted_target != resolution.actual_next_pc));
            if (!prediction.resolution_required) begin
                stats.branches++;
                if (redirect_needed)
                    stats.misses++;
            end
            if (prediction.target_source == TARGET_RAS) begin
                stats.ras_predictions++;
                if (prediction.predicted_target == resolution.actual_next_pc)
                    stats.ras_hits++;
            end
            backend[resolve_index].resolved = 1;
            backend[resolve_index].taken = resolution.actual_taken;
            backend[resolve_index].next_pc = resolution.actual_next_pc;
            assert (prediction.ras_action ==
                        backend[resolve_index].record.fetched.prediction.ras_action &&
                    prediction.indirect_wait ==
                        backend[resolve_index].record.fetched.prediction.indirect_wait)
            else
                $fatal(1, "backend prediction metadata mismatch");
            if (prediction.cf_type == CF_CONDITIONAL)
                conditional_no++;
            if (override_window && redirect_needed)
                assert (retire_accept < retire_offer || retire_offer == 0)
                else
                    $fatal(1, "same-cycle resolution owner retired");
        end
        for (int i = 0; i < int'(retire_accept); i++) begin
            job = backend.pop_front();
            unused_last_retired = job.record;
            assert (job.resolved && job.record.disposition != DISP_EXCEPTION &&
                    (!check_retired_path || job.record.fetched.pc == expected_pc))
            else
                $fatal(1, "incorrect retirement pc=%h expected=%h", job.record.fetched.pc,
                       expected_pc);
            if (model_file != 0 && model_rows < 40) begin
                assert ($fscanf(model_file, "%h %h %d %h", model_pc, model_raw, model_length,
                                model_valid) == 4 &&
                        job.record.fetched.pc == BASE + pc_t'(model_pc) &&
                        job.record.fetched.raw == model_raw &&
                        int'(instr_length_bytes(job.record.fetched.length)) == model_length &&
                        job.record.fetched.raw_byte_valid == model_valid)
                else
                    $fatal(1, "independent byte-image oracle mismatch at row %0d", model_rows);
                model_rows++;
            end
            expected_pc = job.next_pc;
            owners[job.record.fetched.instr_id] = RETIRED;
            stats.retired++;
        end

        accepted_training_lane = -1;
        for (int i = 0; i < int'(retire_accept); i++)
            if (retire_bundle[i].training_required) begin
                assert (accepted_training_lane < 0)
                else
                    $fatal(1, "retirement accepted two training owners");
                accepted_training_lane = i;
            end
        assert (u_dut.train_valid == (accepted_training_lane >= 0))
        else
            $fatal(1, "retirement and training were not atomic");
        if (accepted_training_lane >= 0)
            assert (u_dut.train_ready &&
                    u_dut.train == retire_bundle[accepted_training_lane].training)
            else
                $fatal(1, "retired training payload mismatch");

        release_sources = int'(backend_cancel_count != 0) + int'(u_dut.decode_cancel_count != 0) +
                          int'(u_dut.u_fetch.cancelled != 0);
        if (release_sources > cancellation_sources_peak)
            cancellation_sources_peak = release_sources;
        old_cancelled = stats.cancelled;
        if (did_recover) begin
            stats.recoveries++;
            foreach (owners[id])
                if (owners[id] inside {IN_FETCH, IN_DECODE, IN_BACKEND} &&
                    killed(applied, id, owners[id] != IN_BACKEND)) begin
                    owners[id] = CANCELLED;
                    stats.cancelled++;
                end
            for (int i = backend.size() - 1; i >= 0; i--)
                if (owners[backend[i].record.fetched.instr_id] == CANCELLED)
                    backend.delete(i);
        end
        if (stats.cancelled - old_cancelled > simultaneous_cancel_peak)
            simultaneous_cancel_peak = stats.cancelled - old_cancelled;
        if (restart_valid && restart_ready) begin
            restart_count++;
            if (restart.cause == REC_BRANCH)
                stats.branch_redirects++;
        end
        if (u_dut.decode_recovery_valid && u_dut.decode_recovery.cause == REC_DECODE_CORRECTION)
            assert (recovery_ready && !u_dut.external_fire)
            else
                $fatal(1, "correction restart was sent back as external recovery");
        if (u_dut.u_fetch.admit && status.sync_active)
            assert (fence_done)
            else
                $fatal(1, "premature synchronization restart");

        did_fence = fence_valid && fence_ready;
        did_complete = fence_done;
        if (cache_sync_valid && cache_sync_ready) begin
            assert (pending.size() == 0 && status.transactions_drained)
            else
                $fatal(1, "maintenance started before cache drain");
            sync_requests++;
            visibility_delay = cycle + 5 + (random_service ? int'(random_word() % 10) : 0);
        end
        if (did_complete) begin
            assert (visibility_delay >= 0 && cycle >= visibility_delay)
            else
                $fatal(1, "frontend completed before modeled visibility");
            sync_completions++;
        end
        @(negedge clk);
        if (did_fence) begin
            fence_accepted = 1;
            fence_valid = 0;
        end
        if (did_complete)
            fence_completed = 1;
        if (external_event)
            recovery_valid = 0;
        delayed_release.delete();
        if (hold_response > 0)
            hold_response--;
        if (hold_restart > 0)
            hold_restart--;
        if (hold_rename > 0)
            hold_rename--;
        if (hold_retire > 0)
            hold_retire--;
        if (hold_resolve > 0)
            hold_resolve--;

        if (!BENCHMARK)
            check_ownership();
    endtask

    always_comb begin
        executable = '1;
        if (access_valid)
            for (int i = 0; i < FETCH_PARCELS; i++)
                if (block_base(access_pc) + pc_t'(2 * i) == denied_pc)
                    executable[i] = 0;
    end

    task automatic drain;
        recovery = '{REC_REPLAY, REC_ARCHITECTURAL, 1'b0, 64'd0, 1'b0, 1'b0, 64'd0};
        recovery_valid = 1;
        do
            step();
        while (recovery_valid);
        repeat (4 * (FTQ_ENTRIES + RAS_ACTION_LOG_ENTRIES))
            if (!(status.transactions_drained && int'(status.free_ftq) == FTQ_ENTRIES &&
                  u_dut.u_predictor.training_empty && !u_dut.u_predictor.busy))
                step();
        assert (pending.size() == 0 && backend.size() == 0 && status.transactions_drained &&
                int'(status.free_ftq) == FTQ_ENTRIES && u_dut.u_fetch.unused_occupancy == 0 &&
                u_dut.u_decode.u_buffer.count_q == 0 && u_dut.u_predictor.unused_log_count == 0 &&
                !u_dut.u_predictor.busy && u_dut.u_predictor.training_empty &&
                !u_dut.predictor_restart_pending && !status.correction_active)
        else
            $fatal(1, "frontend did not drain");
    endtask

    task automatic run_retired
        (input int count,
         input int bound_cycles);
        int limit;
        limit = cycle + bound_cycles;
        while (stats.retired < count && cycle < limit)
            step();
        assert (stats.retired >= count)
        else
            $fatal(1, "retirement progress bound workload=%0d got=%0d target=%0d", workload,
                   stats.retired, count);
    endtask

    task automatic mixed_width;
        clear_case(BASE + pc_t'(CACHE_LINE_BYTES) - 2);
        put32(CACHE_LINE_BYTES - 2, 32'h00128293);
        put32(CACHE_LINE_BYTES + 4, 32'h002080d3);
        put32(CACHE_LINE_BYTES + 8, 32'h022180d7);
        if ($value$plusargs("MODEL=%s", model_path)) begin
            model_file = $fopen(model_path, "r");
            assert (model_file != 0)
            else
                $fatal(1, "cannot open reference image trace");
        end
        run_retired(1, 200);
        assert (unused_last_retired.fetched.pc == BASE + pc_t'(CACHE_LINE_BYTES) - 2 &&
                unused_last_retired.fetched.length == ILEN_32 &&
                unused_last_retired.opcode == OP_ADDI &&
                unused_last_retired.fetched.raw == 32'h00128293)
        else
            $fatal(1, "split ADDI result");
        run_retired(3, 200);
        assert (unused_last_retired.opcode == OP_FADD_S &&
                unused_last_retired.dst.reg_class == REG_FP)
        else
            $fatal(1, "integrated FP decode");
        run_retired(4, 200);
        assert (unused_last_retired.opcode == OP_VADD &&
                unused_last_retired.dst.reg_class == REG_VEC)
        else
            $fatal(1, "integrated RVV decode");
        run_retired(40, 1000);
        if (model_file != 0) begin
            assert (model_rows == 40)
            else
                $fatal(1, "incomplete reference image comparison");
            $fclose(model_file);
            model_file = 0;
        end
        drain();
        $display("PASS mixed-width split/cache-line and INT/FP/RVV");
    endtask

    task automatic program_image
        (input int kind);
        workload = kind;
        case (kind)
            0:
                for (int i = 0; i < IMAGE_BYTES; i += 4)
                    put32(i, 32'h00128293);
            2, 7, 8:
                for (int i = 0; i < IMAGE_BYTES; i += 6) begin
                    put16(i, 16'h0285);
                    if (i + 5 < IMAGE_BYTES)
                        put32(i + 2, 32'h00128293);
                end
            3, 6: begin
                put32(0, 32'h00001063); // Conditional self-loop with scripted outcomes.
                put32(4, jal(0, 20'(-2)));
            end
            4: begin
                put32(0, jal(1, 20'd4));
                put32(4, jal(0, 20'(-2)));
                put32(8, 32'h00008067);
            end
            5:
                put32(0, 32'h00010067);
            9: begin
                put32(0, 32'h00001463);
                put16(4, 16'h0285);
                put16(6, 16'h0305);
                put32(8, jal(1, 20'd4));
                put32(12, jal(0, 20'(-6)));
                put32(16, 32'h00008067);
            end
            10: begin
                put32(0, jal(1, 20'd4));
                put32(4, jal(0, 20'(-2)));
                put32(8, jal(5, 20'd4));
                put32(12, 32'h00008067);
                put32(16, 32'h00028067);
            end
            default:
                ;
        endcase
    endtask

    task automatic recover_to
        (input recovery_t scope);
        recovery = scope;
        recovery_valid = 1;
        do
            step();
        while (recovery_valid);
    endtask

    task automatic branch_streams;
        for (int kind = 3; kind <= 6; kind++) begin
            clear_case(BASE);
            program_image(kind);
            run_retired(40, 2400);
            assert (stats.branches > 0)
            else
                $fatal(1, "no resolved predicted branches");
            if (kind == 4)
                assert (stats.ras_hits > 0 && u_dut.u_predictor.unused_committed.count <= 1)
                else
                    $fatal(1, "call/return RAS history");
            if (kind == 5)
                assert (stats.indirect_misses > 0 && restart_count == stats.indirect_misses &&
                        stats.indirects > 4 * stats.indirect_misses)
                else
                    $fatal(1, "indirect misses and accepted restarts disagree");
            if (kind == 6)
                assert (stats.misses > 0 && stats.cancelled > 0)
                else
                    $fatal(1, "misprediction did not kill younger work");
            drain();
        end

        clear_case(BASE);
        program_image(10);
        run_retired(30, 2200);
        assert (stats.ras_hits >= 10 && stats.ras_hits == stats.ras_predictions)
        else
            $fatal(1, "nested x1/x5 returns selected incorrect RAS targets");
        drain();

        clear_case(BASE);
        program_image(9);
        run_retired(150, 6000);
        assert (stats.reordered > 0 && stats.misses > 0 && stats.ras_hits > 0 && saw_reused &&
                stats.cancelled > 0)
        else
            $fatal(1, "randomized frontend events missing");
        drain();
        $display("PASS directed branches and randomized mixed control flow");
    endtask

    task automatic restart_barrier
        (input bit supersede);
        instr_id_t owner_id;
        clear_case(BASE);
        auto_retire = 0;
        auto_resolve = 0;
        random_service = 0;
        put32(0, 32'h00128293);
        put32(4, 32'h00001463);
        put32(8, 32'h00128293);
        branch_delay = 1;
        while (backend.size() < 4)
            step();
        owner_id = backend[1].record.fetched.instr_id;
        workload = 3;
        auto_resolve = 1;
        auto_retire = 1;
        override_window = 1;
        hold_restart = 20;
        step();
        assert (stats.retired == 1 && backend[0].record.fetched.instr_id == owner_id &&
                backend[0].resolved)
        else
            $fatal(1, "same-cycle branch barrier did not admit older retirement");
        override_window = 0;
        repeat (5) begin
            step();
            assert (restart_valid && restart.boundary == owner_id && stats.retired == 1)
            else
                $fatal(1, "retirement crossed retained architectural restart");
        end
        if (supersede) begin
            recover_to('{REC_REPLAY, REC_ARCHITECTURAL, 1'b1, owner_id, 1'b1, 1'b1, BASE + 4});
            assert (!u_dut.predictor_restart_pending && owners[owner_id] == CANCELLED)
            else
                $fatal(1, "older recovery failed to supersede restart");
        end else begin
            hold_restart = 0;
            run_retired(4, 800);
            assert (owners[owner_id] == RETIRED && restart_count != 0 && stats.cancelled != 0)
            else
                $fatal(1, "restart owner or younger cancellation was lost");
        end
        drain();
    endtask

    task automatic correction_case
        (input int kind,
         input bit supersede);
        instr_id_t correcting_id;
        clear_case(BASE);
        random_service = 0;
        auto_retire = !supersede;
        hold_rename = 28;
        if (kind == 3)
            recover_to('{REC_REPLAY, REC_ARCHITECTURAL, 1'b0, 64'd0, 1'b0, 1'b1, BASE});
        put32(0, 32'h00128293);
        case (kind)
            0:
                put32(4, 32'h00130313);
            1:
                put32(4, 32'h00001463);
            3:
                put32(4, jal(1, 20'd4));
            default:
                put32(4, 32'h00002063);
        endcase
        while (!(u_dut.prediction_req_valid && u_dut.prediction_req.instruction.pc == BASE + 4))
            step();
        correcting_id = u_dut.prediction_req.instruction.instr_id;
        injected_prediction = '0;
        injected_prediction.valid = 1;
        if (kind != 1 && kind != 3) begin
            injected_prediction.cf_type = CF_INDIRECT_JUMP;
            injected_prediction.direction_valid = 1;
            injected_prediction.predicted_taken = 1;
            injected_prediction.indirect_wait = 1;
            injected_prediction.resolution_required = 1;
            injected_prediction.ras_action = RAS_PUSH;
        end
        injected_response = '{u_dut.prediction_req.instruction, injected_prediction};
        step();
        assert (u_dut.prediction_rsp_valid)
        else
            $fatal(1, "metadata injection missed prediction response");
        force u_dut.u_predictor.prediction_q = injected_response;
        step();
        release u_dut.u_predictor.prediction_q;
        while (!status.correction_active)
            step();
        hold_rename = 0;
        if (supersede) begin
            recover_to(
                '{REC_REPLAY, REC_ARCHITECTURAL, 1'b1, correcting_id - 1, 1'b0, 1'b1, BASE + 8});
            assert (!status.correction_active && owners[correcting_id] == CANCELLED)
            else
                $fatal(1, "older recovery failed to cancel correction");
            drain();
            return;
        end
        while (status.correction_active)
            step();
        if (kind == 1 || kind == 3)
            assert (status.stop_reason == FETCH_INDIRECT_WAIT && status.wait_valid &&
                    status.wait_instr == correcting_id)
            else
                $fatal(1, "corrected control flow lacks explicit wait");
        if (kind == 2) begin
            while (backend.size() == 0 || backend[0].record.fetched.instr_id != correcting_id)
                step();
            assert (backend[0].record.disposition == DISP_EXCEPTION &&
                    status.stop_reason == FETCH_FAULT_WAIT && !u_dut.predictor_wait &&
                    stats.retired == 1 && u_dut.u_predictor.unused_log_count == 0)
            else
                $fatal(1, "corrected exception cannot reach precise trap");
            recover_to(
                '{REC_EXCEPTION, REC_ARCHITECTURAL, 1'b1, correcting_id, 1'b1, 1'b1, BASE + 8});
            expected_pc = BASE + 8;
            assert (owners[correcting_id] == CANCELLED)
            else
                $fatal(1, "faulting instruction retired");
        end else begin
            run_retired(2, 400);
            assert (unused_last_retired.fetched.instr_id == correcting_id &&
                    unused_last_retired.fetched.prediction.resolution_required ==
                        (kind == 1 || kind == 3))
            else
                $fatal(1, "repaired prediction metadata did not reach retirement");
            if (kind == 3)
                assert (u_dut.u_predictor.unused_committed.count == 1 &&
                        original[correcting_id].stream_id != 0)
                else
                    $fatal(1, "inserted correction action did not retire");
            if (kind == 1)
                assert (restart_count == 1 && restart.redirect_pc == BASE + 8)
                else
                    $fatal(1, "corrected conditional sequential restart was lost");
        end
        run_retired(8, 400);
        assert (correction_count == 1)
        else
            $fatal(1, "duplicate correction");
        drain();
    endtask

    task automatic fence_case;
        clear_case(BASE);
        random_service = 0;
        cache_delay = 12;
        put32(0, 32'h0000100f);
        put32(4, 32'h00100313);
        while (backend.size() == 0)
            step();
        assert (backend[0].record.opcode == OP_FENCE_I && pending.size() > 0)
        else
            $fatal(1, "FENCE.I test did not retain old transactions");
        fence_scope = '{REC_SYNCHRONIZATION,
                        REC_ARCHITECTURAL,
                        1'b1,
                        backend[0].record.fetched.instr_id,
                        1'b0,
                        1'b1,
                        BASE + 4};
        fence_valid = 1;
        modification_offset = 4;
        hold_response = 16;
        while (!fence_accepted)
            step();
        while (!fence_completed) begin
            step();
            assert (stats.retired == 0 && (fence_completed || status.sync_active))
            else
                $fatal(1, "FENCE.I retired before synchronization");
        end
        run_retired(2, 600);
        assert (sync_requests == 1 && sync_completions == 1 &&
                unused_last_retired.fetched.pc == BASE + 4 &&
                unused_last_retired.fetched.raw == 32'h00700313)
        else
            $fatal(1, "stale instruction after synchronization");
        drain();
    endtask

    task automatic ownership_pressure;
        instr_id_t newest_id;
        pc_t newest_next_pc;
        clear_case(BASE);
        random_service = 0;
        auto_retire = 0;
        backend_limit = RENAME_WIDTH;
        hold_rename = 100;
        put32(0, jal(1, 20'd4));
        put32(8, jal(1, 20'd4));
        repeat (65)
            step();
        assert (u_dut.u_predictor.unused_log_count == 2 &&
                int'(u_dut.u_decode.u_buffer.count_q) == DECODE_BUFFER_ENTRIES)
        else
            $fatal(1, "did not accumulate multiple RAS owners in decode");
        hold_rename = 0;
        repeat (7 * FETCH_BUFFER_SLOTS)
            step();
        assert (multi_owner_limited == 1 && backend.size() == backend_limit &&
                u_dut.u_predictor.unused_log_count == 2 &&
                int'(u_dut.u_decode.u_buffer.count_q) == DECODE_BUFFER_ENTRIES &&
                stats.peak_fetch > 0 && stats.ftq_stall > 0)
        else
            $fatal(1, "ownership pressure did not reach expected limits");
        newest_id = backend[backend.size() - 1].record.fetched.instr_id;
        newest_next_pc = backend[backend.size() - 1].next_pc;
        recover_to('{REC_REPLAY, REC_FRONTEND_ONLY, 1'b1, newest_id, 1'b0, 1'b1, newest_next_pc});
        assert (backend.size() == backend_limit && u_dut.u_predictor.unused_log_count == 2)
        else
            $fatal(1, "frontend-only recovery killed backend call owners");
        auto_retire = 1;
        run_retired(16, 600);
        assert (retirement_training_limited > 0 && stats.peak_training > 0 &&
                u_dut.u_predictor.unused_log_count == 0)
        else
            $fatal(1, "training prefix did not release both call actions");
        $display(
            "PASS ownership pressure backend=%0d decode=%0d fetch=%0d actions=%0d training=%0d",
            stats.peak_backend, stats.peak_decode, stats.peak_fetch, stats.peak_actions,
            stats.peak_training);
        drain();
    endtask

    task automatic pressure_case;
        instr_id_t boundary;
        int before_resume;
        clear_case(BASE + pc_t'(FETCH_BYTES) - 2);
        random_service = 0;
        auto_retire = 0;
        hold_rename = 6 * FETCH_BUFFER_SLOTS;
        cache_delay = 4;
        for (int i = FETCH_BYTES - 2; i < IMAGE_BYTES - 3; i += FETCH_BYTES)
            put32(i, 32'h00128293);
        repeat (8 * FETCH_BUFFER_SLOTS)
            step();
        assert (saw_carry && stats.ftq_stall != 0 && stats.peak_decode == DECODE_BUFFER_ENTRIES &&
                stats.peak_fetch != 0 && stats.outstanding_max > 1)
        else
            $fatal(1, "did not exercise simultaneous fetch limits");
        before_resume = stats.retired;
        auto_retire = 1;
        hold_rename = 0;
        run_retired(before_resume + 10 * FETCH_PARCELS, 1200);
        assert (saw_reused)
        else
            $fatal(1, "frontend pressure did not reclaim FTQ");

        hold_retire = 1000;
        while (backend.size() < 3)
            step();
        boundary = backend[0].record.fetched.instr_id;
        hold_rename = 1000;
        while (u_dut.u_decode.u_buffer.count_q < 2 || u_dut.u_fetch.unused_occupancy == 0)
            step();
        recover_to(
            '{REC_REPLAY, REC_ARCHITECTURAL, 1'b1, boundary, 1'b0, 1'b1, backend[0].next_pc});
        assert (simultaneous_cancel_peak > 3 && cancellation_sources_peak == 3)
        else
            $fatal(1, "did not exercise all three cancellation producers together");
        hold_rename = 0;
        hold_retire = 0;
        run_retired(before_resume + 12 * FETCH_PARCELS, 800);
        $display("PASS pressure releases sources=%0d batch=%0d FTQ=%0d requests=%0d",
                 cancellation_sources_peak, simultaneous_cancel_peak, stats.ftq_max,
                 stats.outstanding_max);
        drain();
    endtask

    task automatic response_on_recovery;
        clear_case(BASE);
        random_service = 0;
        hold_response = 100;
        while (pending.size() == 0 || pending[0].due > cycle + 1)
            step();
        hold_response = 0;
        recover_to('{REC_REPLAY, REC_ARCHITECTURAL, 1'b0, 64'd0, 1'b0, 1'b1, BASE + 64});
        expected_pc = BASE + 64;
        assert (saw_stale && stats.same_edge_response == 1 && stats.published == 0)
        else
            $fatal(1, "recovery did not discharge coincident old response");
        run_retired(8, 600);
        drain();
    endtask

    task automatic reserved_continuation;
        clear_case(BASE + pc_t'(FETCH_BYTES) - 2);
        random_service = 0;
        single_live = 1;
        auto_retire = 0;
        for (int i = FETCH_BYTES - 2; i < IMAGE_BYTES - 3; i += FETCH_BYTES)
            put32(i, 32'h00128293);
        repeat (48 * FTQ_ENTRIES)
            step();
        assert (saw_full && saw_carry && stats.ftq_stall != 0 && stats.outstanding_max == 1)
        else
            $fatal(1, "single-live continuation did not use the reserved FTQ allocation");
        auto_retire = 1;
        run_retired(12 * FETCH_PARCELS, 1300);
        assert (saw_reused)
        else
            $fatal(1, "continued split stream did not reclaim the FTQ");
        $display("PASS reserved continuation FTQ=%0d outstanding=%0d retired=%0d", stats.ftq_max,
                 stats.outstanding_max, stats.retired);
        drain();
    endtask

    task automatic split_cache_fault;
        instr_id_t fault_id;
        clear_case(BASE + pc_t'(CACHE_LINE_BYTES) - 2);
        put32(CACHE_LINE_BYTES - 2, 32'h00128293);
        failed_pc = BASE + pc_t'(CACHE_LINE_BYTES);
        while (backend.size() == 0)
            step();
        fault_id = backend[0].record.fetched.instr_id;
        assert (last_delivered.fetched.length == ILEN_32 &&
                last_delivered.fetched.raw == 32'h00008293 &&
                last_delivered.fetched.raw_byte_valid == 4'b0011 &&
                last_delivered.fetched.fault.fault_addr == failed_pc &&
                last_delivered.exception.cause == 64'd1 &&
                last_delivered.disposition == DISP_EXCEPTION && stats.retired == 0)
        else
            $fatal(1, "cache continuation fault evidence");
        expected_pc = failed_pc + 2;
        recover_to('{REC_EXCEPTION, REC_ARCHITECTURAL, 1'b1, fault_id, 1'b1, 1'b1, expected_pc});
        run_retired(5, 500);
        drain();
    endtask

    task automatic stale_and_reset;
        ftq_release_t old;
        bit killed_fault;
        clear_case(BASE);
        random_service = 0;
        denied_pc = BASE + 6;
        branch_delay = 24;
        workload = 3;
        // Wrong-path denial follows the branch. The correct path loops elsewhere.
        put32(0, 32'h00001863);
        put32(16, jal(0, 20'd0));
        run_retired(6, 800);
        killed_fault = 0;
        foreach (original[id])
            if (original[id].fault.valid && original[id].fault.fault_addr == denied_pc)
                killed_fault |= owners[id] == CANCELLED;
        assert (killed_fault && restart_count != 0)
        else
            $fatal(1, "wrong-path fault was not cancelled");
        old = '{unused_last_retired.fetched.ftq_ref, unused_last_retired.fetched.instr_id};
        while (int'(u_dut.u_fetch.u_ftq.entries_q[old.ftq_ref.index].generation) ==
               int'(old.ftq_ref.generation))
            step();
        stale_release_expected = 1;
        delayed_release.push_back(old);
        step();
        stale_release_expected = 0;
        hold_retire = 30;
        while (backend.size() == 0 || pending.size() == 0)
            step();
        clear_case(BASE);
        assert (status.free_ftq == ftq_count_t'(FTQ_ENTRIES) && backend.size() == 0 &&
                status.transactions_drained)
        else
            $fatal(1, "coordinated reset leaked frontend owners");
        program_image(0);
        run_retired(24, 600);
        drain();
    endtask

    task automatic benchmark;
        for (int kind = 0; kind < 9; kind++) begin
            clear_case(BASE);
            rng_state = 32'(seed) ^ 32'h68ab98d1;
            random_service = kind >= 7;
            cache_delay = kind >= 7 ? 6 : 3;
            single_live = kind == 8;
            program_image(kind);
            run_retired(24, 2400);
            print_metrics(kind, 0);
            stats = '0;
            run_retired(250, 12000);
            print_metrics(kind, 1);
        end
    endtask

    task automatic print_metrics
        (input int kind,
         input bit warmed);
        $write("METRICS %0d %0d %0d %0d %0d %0d %0d %0d %0d %0d %0d %0d", kind, warmed,
               stats.cycles, stats.published, stats.delivered, stats.retired, stats.cancelled,
               stats.bytes_returned, stats.ftq_stall, stats.fetch_stall, stats.decode_stall,
               stats.prediction_wait);
        $display(" %0d %0d %0d %0d %0d %0d %0d %0d %0d %0d %0d %0d %0d", stats.branches,
                 stats.misses, stats.btb_lookups, stats.btb_hits, stats.indirects,
                 stats.indirect_misses, stats.ras_predictions, stats.ras_hits,
                 stats.recovery_cycles, stats.replay_cycles, stats.ftq_sum, stats.ftq_max,
                 stats.outstanding_sum);
        $display("OUTSTANDING_MAX %0d", stats.outstanding_max);
        $display("RESTART_LATENCY %0d %0d %0d", stats.restart_latency_sum,
                 stats.restart_latency_count, stats.restart_latency_max);
    endtask

    initial begin
        if (!$value$plusargs("SEED=%d", seed))
            seed = 1;
        rng_state = 32'(seed);
        if ($test$plusargs("TRACE")) begin
            $dumpfile("frontend.fst");
            $dumpvars(2, tb_frontend);
        end
        if (BENCHMARK)
            benchmark();
        else if ($test$plusargs("SMOKE"))
            mixed_width();
        else if ($test$plusargs("FENCE_ONLY"))
            fence_case();
        else begin
            mixed_width();
            branch_streams();
            restart_barrier(0);
            restart_barrier(1);
            correction_case(0, 0);
            correction_case(1, 0);
            correction_case(2, 0);
            correction_case(3, 0);
            correction_case(1, 1);
            fence_case();
            ownership_pressure();
            pressure_case();
            reserved_continuation();
            response_on_recovery();
            split_cache_fault();
            stale_and_reset();
            $display("PASS integrated frontend seed=%0d", seed);
        end
        $finish;
    end
endmodule
