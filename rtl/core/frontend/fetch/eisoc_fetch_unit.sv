`default_nettype none
module eisoc_fetch_unit
    (input logic clk_i, rst_ni,
     input eisoc_types_pkg::pc_t reset_pc_i,
     input logic single_live_i,
     output logic access_valid_o,
     input logic access_ready_i,
     output eisoc_types_pkg::pc_t access_pc_o,
     input eisoc_fetch_pkg::fetch_parcel_mask_t executable_i,
     output logic cache_valid_o,
     input logic cache_ready_i,
     output eisoc_fetch_pkg::fetch_block_req_t cache_o,
     input logic response_valid_i,
     output logic response_ready_o,
     input eisoc_fetch_pkg::fetch_block_rsp_t response_i,
     output logic response_rejected_o,
     output logic lookup_valid_o,
     input logic lookup_ready_i,
     output eisoc_predictor_pkg::btb_lookup_req_t lookup_o,
     input logic lookup_valid_i,
     output logic lookup_ready_o,
     input eisoc_predictor_pkg::btb_lookup_rsp_t lookup_i,
     input logic lookup_cancel_i,
     output logic prediction_valid_o,
     input logic prediction_ready_i,
     output eisoc_predictor_pkg::prediction_req_t prediction_o,
     input logic prediction_valid_i,
     output logic prediction_ready_o,
     input eisoc_predictor_pkg::prediction_rsp_t prediction_i,
     input logic prediction_cancel_i, predictor_blocked_i,
     output eisoc_frontend_pkg::prefix_count_t decode_count_o,
     output eisoc_frontend_pkg::fetched_bundle_t decode_bundle_o,
     input eisoc_frontend_pkg::prefix_count_t decode_accept_count_i,
     input logic recovery_valid_i,
     input eisoc_frontend_pkg::recovery_t recovery_i,
     input logic restart_valid_i,
     output logic restart_ready_o,
     input eisoc_frontend_pkg::recovery_t restart_i,
     input eisoc_fetch_pkg::ftq_external_count_t release_count_i,
     input eisoc_fetch_pkg::ftq_external_releases_t release_i,
     output logic release_error_o,
     input logic sync_valid_i,
     output logic sync_ready_o,
     input eisoc_frontend_pkg::recovery_t sync_scope_i,
     input logic cache_visibility_done_i, predictor_sync_done_i,
     output logic sync_done_o,
     output eisoc_fetch_pkg::fetch_stop_reason_e stop_reason_o,
     output logic wait_valid_o,
     output eisoc_types_pkg::instr_id_t wait_instr_o,
     output eisoc_fetch_pkg::ftq_count_t free_ftq_o,
     output logic transactions_drained_o,
     input logic restart_resolution_wait_i);
    import eisoc_config_pkg::*;
    import eisoc_types_pkg::*;
    import eisoc_isa_pkg::*;
    import eisoc_frontend_pkg::*;
    import eisoc_predictor_pkg::*;
    import eisoc_fetch_pkg::*;
    pc_t pc, unused_base, unused_next, redirect_pc;
    logic [$clog2(FETCH_BYTES) - 1 : 0] unused_offset;
    logic pc_overflow;
    logic published_q;
    instr_id_t last_published_q;
    stream_id_t stream_q;
    fetch_req_id_t next_request_q;
    fetch_stop_reason_e state_q;
    recovery_t event_scope;
    pc_t sync_pc_q;
    logic unused_carry_fields;
    assign unused_carry_fields = ^carry;
    logic recovery_event, restart_fire, sync_fire, sync_complete;
    logic cache_done_q, predictor_done_q;
    logic wait_q;
    instr_id_t wait_id_q;
    logic redirect, local_event, cancel_work, admit, alloc_ready, continuation_present;
    logic tracker_empty, candidate_valid, candidate_ready, block_valid, block_done;
    logic buffer_ready, enqueue, add_ready, bypass, prediction_sent_q, prediction_match;
    logic prediction_fire, continuation;
    logic [FTQ_ENTRIES - 1 : 0] tracker_owners, aligner_owners, local_owners;
    ftq_count_t live_blocks;
    btb_lookup_req_t admission;
    ftq_ref_t allocation_ref;
    fetch_ordered_block_t block_record;
    fetch_candidate_t candidate;
    fetch_carry_t carry;
    fetched_instr_t published;
    ftq_release_t addition;
    ftq_release_count_t releases_count;
    ftq_release_batch_t releases;
    fetch_cancel_batch_t cancellations;
    fetch_buffer_count_t cancelled, unused_occupancy;
    fetch_buffer_byte_count_t unused_credits;

    assign restart_ready_o = rst_ni && !recovery_valid_i && state_q != FETCH_SYNC_WAIT;
    assign restart_fire = restart_valid_i && restart_ready_o;
    assign sync_ready_o =
               rst_ni && !recovery_valid_i && !restart_valid_i && state_q != FETCH_SYNC_WAIT;
    assign sync_fire = sync_valid_i && sync_ready_o;
    assign recovery_event = recovery_valid_i || restart_fire || sync_fire;
    assign event_scope = recovery_valid_i ? recovery_i : restart_fire ? restart_i : sync_scope_i;
    assign sync_complete = state_q == FETCH_SYNC_WAIT && tracker_empty &&
                           (cache_done_q || cache_visibility_done_i) &&
                           (predictor_done_q || predictor_sync_done_i) && !recovery_valid_i;
    assign transactions_drained_o = tracker_empty;
    assign stop_reason_o = state_q;
    assign wait_valid_o = wait_q;
    assign wait_instr_o = wait_id_q;
    assign local_owners = tracker_owners | aligner_owners;
    assign continuation = carry.valid && !continuation_present;
    assign admit = rst_ni && state_q == FETCH_RUNNING && !predictor_blocked_i && !cancel_work &&
                   alloc_ready && !pc_overflow && identity_can_advance(next_request_q) &&
                   identity_can_advance(stream_q) && (!single_live_i || live_blocks == 0);
    always_comb begin
        admission.pc = continuation ? carry.expected_next_pc : pc;
        admission.stream_id = continuation ? carry.stream_id : stream_q;
        admission.request_id = next_request_q;
        admission.ftq_ref = allocation_ref;
    end
    assign bypass = candidate.instruction.fault.valid ||
                    !instr_length_supported(candidate.instruction.length);
    assign prediction_o =
               '{candidate.instruction, candidate.origin_request_id, candidate.origin_lookup};
    assign prediction_valid_o = rst_ni && candidate_valid && !bypass && !prediction_sent_q &&
                                !recovery_event && state_q == FETCH_RUNNING;
    assign prediction_match = prediction_i.instruction == candidate.instruction;
    assign prediction_ready_o = rst_ni && candidate_valid && prediction_sent_q &&
                                prediction_match && buffer_ready && add_ready && !recovery_event &&
                                !prediction_cancel_i && state_q == FETCH_RUNNING;
    assign prediction_fire = prediction_valid_i && prediction_ready_o;
    always_comb begin
        published = candidate.instruction;
        if (!bypass)
            published.prediction = prediction_i.prediction;
    end
    assign enqueue = candidate_valid && add_ready && !recovery_event && state_q == FETCH_RUNNING &&
                     (bypass || (prediction_valid_i && prediction_sent_q && prediction_match &&
                                 !prediction_cancel_i));
    assign candidate_ready = enqueue && buffer_ready;
    assign addition = '{candidate.instruction.ftq_ref, candidate.instruction.instr_id};
    assign local_event = candidate_ready && (bypass || (published.prediction.valid &&
                                                        published.prediction.direction_valid &&
                                                        published.prediction.predicted_taken));
    assign cancel_work = recovery_event || local_event || sync_complete;
    assign redirect = (recovery_event && event_scope.redirect_valid && !sync_fire &&
                       state_q != FETCH_SYNC_WAIT) ||
                      sync_complete ||
                      (local_event && !bypass && published.prediction.target_valid);
    assign redirect_pc = recovery_event  ? event_scope.redirect_pc
                         : sync_complete ? sync_pc_q
                                         : published.prediction.predicted_target;
    eisoc_fetch_pc u_pc(clk_i,
                        rst_ni,
                        reset_pc_i,
                        redirect,
                        redirect_pc,
                        admit,
                        state_q != FETCH_RUNNING,
                        pc,
                        unused_base,
                        unused_next,
                        unused_offset,
                        pc_overflow);
    eisoc_ftq u_ftq(clk_i,
                    rst_ni,
                    admit,
                    continuation,
                    alloc_ready,
                    admission,
                    allocation_ref,
                    local_owners,
                    lookup_valid_i && lookup_ready_o && !lookup_cancel_i,
                    lookup_i,
                    candidate_ready,
                    addition,
                    add_ready,
                    releases_count,
                    releases,
                    release_error_o,
                    free_ftq_o);
    eisoc_fetch_request_tracker u_tracker(clk_i,
                                          rst_ni,
                                          cancel_work,
                                          admit,
                                          admission,
                                          tracker_owners,
                                          tracker_empty,
                                          carry.expected_next_pc,
                                          carry.stream_id,
                                          continuation_present,
                                          live_blocks,
                                          lookup_valid_o,
                                          lookup_ready_i,
                                          lookup_o,
                                          lookup_valid_i,
                                          lookup_cancel_i,
                                          lookup_ready_o,
                                          lookup_i,
                                          access_valid_o,
                                          access_ready_i,
                                          access_pc_o,
                                          executable_i,
                                          cache_valid_o,
                                          cache_ready_i,
                                          cache_o,
                                          response_valid_i,
                                          response_ready_o,
                                          response_i,
                                          response_rejected_o,
                                          block_valid,
                                          block_record,
                                          block_done);
    eisoc_instruction_aligner u_aligner(clk_i,
                                        rst_ni,
                                        recovery_event,
                                        event_scope,
                                        local_event,
                                        state_q != FETCH_RUNNING,
                                        block_valid,
                                        block_record,
                                        block_done,
                                        candidate_valid,
                                        candidate_ready,
                                        candidate,
                                        aligner_owners,
                                        carry);
    eisoc_fetch_buffer u_buffer(clk_i,
                                rst_ni,
                                enqueue,
                                buffer_ready,
                                published,
                                decode_count_o,
                                decode_bundle_o,
                                decode_accept_count_i,
                                recovery_event,
                                event_scope,
                                cancelled,
                                cancellations,
                                unused_occupancy,
                                unused_credits);
    always_comb begin
        for (int i = 0; i < FTQ_RELEASE_PORTS; i++)
            releases[i] = '0;
        releases_count = ftq_release_count_t'(release_count_i) + ftq_release_count_t'(cancelled);
        for (int i = 0; i < FTQ_EXTERNAL_RELEASES; i++)
            if (i < int'(release_count_i))
                releases[i] = release_i[i];
        for (int i = 0; i < FETCH_BUFFER_SLOTS; i++)
            if (i < int'(cancelled))
                releases[int'(release_count_i) + i] = cancellations[i];
    end
    always_ff @(posedge clk_i) begin
        if (!rst_ni) begin
            state_q <= FETCH_RUNNING;
            stream_q <= 0;
            next_request_q <= 0;
            prediction_sent_q <= 0;
            wait_q <= 0;
            wait_id_q <= 0;
            cache_done_q <= 0;
            predictor_done_q <= 0;
            sync_done_o <= 0;
            sync_pc_q <= '0;
            published_q <= 0;
            last_published_q <= 0;
        end else begin
            sync_done_o <= 0;
            if (candidate_ready) begin
                published_q <= 1;
                last_published_q <= published.instr_id;
            end
            if (recovery_event && event_scope.boundary_valid)
                assert (published_q && event_scope.boundary <= last_published_q)
                else
                    $fatal(1, "recovery boundary is unpublished");
            assert (!pc_overflow || !admit)
            else
                $fatal(1, "admission after sequential overflow");
            if (state_q == FETCH_RUNNING && !cancel_work && alloc_ready && !predictor_blocked_i)
                assert (identity_can_advance(next_request_q) && identity_can_advance(stream_q))
                else
                    $fatal(1, "fetch identity exhausted");
            if (admit) begin
                assert (identity_can_advance(next_request_q))
                else
                    $fatal(1, "request identity exhausted");
                next_request_q <= identity_successor(next_request_q);
            end
            if (prediction_valid_o && prediction_ready_i)
                prediction_sent_q <= 1;
            if (prediction_cancel_i || candidate_ready)
                prediction_sent_q <= 0;
            if (recovery_event) begin
                prediction_sent_q <= 0;
                if (state_q == FETCH_SYNC_WAIT) begin
                    if (event_scope.redirect_valid)
                        sync_pc_q <= event_scope.redirect_pc;
                end else if (wait_q &&
                             !recovery_kills_instr(event_scope.scope, event_scope.boundary_valid,
                                                   event_scope.boundary,
                                                   event_scope.boundary_inclusive, wait_id_q,
                                                   1'b1) &&
                             !((event_scope.redirect_valid ||
                                event_scope.cause == REC_DECODE_CORRECTION) &&
                               event_scope.boundary_valid &&
                               event_scope.boundary == wait_id_q)) begin
                    wait_q <= 1;
                end else begin
                    state_q <= event_scope.redirect_valid ? FETCH_RUNNING
                               : restart_fire && restart_resolution_wait_i ? FETCH_INDIRECT_WAIT
                                                                           : FETCH_FAULT_WAIT;
                    wait_q <= restart_fire && !event_scope.redirect_valid &&
                              event_scope.boundary_valid && !event_scope.boundary_inclusive;
                    wait_id_q <= event_scope.boundary;
                end
            end else if (local_event) begin
                if (bypass)
                    state_q <= FETCH_FAULT_WAIT;
                else if (!published.prediction.target_valid)
                    state_q <= FETCH_INDIRECT_WAIT;
                wait_q <= bypass || !published.prediction.target_valid;
                wait_id_q <= published.instr_id;
            end
            if (sync_fire) begin
                assert (sync_scope_i.redirect_valid)
                else
                    $fatal(1, "sync restart address required");
                state_q <= FETCH_SYNC_WAIT;
                sync_pc_q <= sync_scope_i.redirect_pc;
                cache_done_q <= cache_visibility_done_i;
                predictor_done_q <= predictor_sync_done_i;
                wait_q <= 0;
            end else if (state_q == FETCH_SYNC_WAIT) begin
                cache_done_q <= cache_done_q || cache_visibility_done_i;
                predictor_done_q <= predictor_done_q || predictor_sync_done_i;
            end
            if (sync_complete) begin
                state_q <= FETCH_RUNNING;
                sync_done_o <= 1;
                wait_q <= 0;
            end
            if (cancel_work) begin
                assert (identity_can_advance(stream_q))
                else
                    $fatal(1, "stream identity exhausted");
                stream_q <= identity_successor(stream_q);
            end
            assert (int'(release_count_i) <= FTQ_EXTERNAL_RELEASES)
            else
                $fatal(1, "external release capacity");
            assert (!prediction_fire || candidate_ready)
            else
                $fatal(1, "prediction without instruction retention");
            if (prediction_cancel_i)
                assert (prediction_i.instruction.instr_id == candidate.instruction.instr_id)
                else
                    $fatal(1, "prediction cancellation identity");
        end
    end
endmodule
`default_nettype wire
