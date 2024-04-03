`default_nettype none
module eisoc_branch_predictor
    (input logic clk_i, rst_ni,
     input logic lookup_valid_i,
     output logic lookup_ready_o,
     input eisoc_predictor_pkg::btb_lookup_req_t lookup_i,
     output logic lookup_valid_o,
     input logic lookup_ready_i,
     output eisoc_predictor_pkg::btb_lookup_rsp_t lookup_o,
     output logic lookup_cancel_o,
     input logic prediction_valid_i,
     output logic prediction_ready_o,
     input eisoc_predictor_pkg::prediction_req_t prediction_i,
     output logic prediction_valid_o,
     input logic prediction_ready_i,
     output eisoc_predictor_pkg::prediction_rsp_t prediction_o,
     output logic prediction_cancel_o,
     input logic train_valid_i,
     output logic train_ready_o,
     input eisoc_predictor_pkg::predictor_train_t train_i,
     input logic owner_valid_i,
     output logic owner_ready_o,
     input eisoc_types_pkg::instr_id_t owner_instr_i,
     input logic recovery_valid_i,
     input eisoc_frontend_pkg::recovery_t recovery_i,
     input logic correction_valid_i,
     output logic correction_ready_o,
     input eisoc_decode_pkg::decode_correction_t correction_i,
     input logic resolution_valid_i,
     output logic resolution_ready_o,
     input eisoc_predictor_pkg::branch_resolution_t resolution_i,
     output logic restart_valid_o,
     input logic restart_ready_i,
     output eisoc_frontend_pkg::recovery_t restart_o,
     input logic fence_valid_i,
     output logic fence_ready_o,
     input eisoc_frontend_pkg::recovery_t fence_scope_i,
     output logic fence_done_o,
     output logic frontend_blocked_o,
     output logic wait_valid_o,
     output eisoc_types_pkg::instr_id_t wait_instr_o,
     output logic restart_pending_o,
     output logic retire_barrier_valid_o,
     output eisoc_types_pkg::instr_id_t retire_barrier_o,
     output eisoc_predictor_pkg::resolution_verdict_t resolution_verdict_o);
    import eisoc_config_pkg::*;
    import eisoc_types_pkg::*;
    import eisoc_isa_pkg::*;
    import eisoc_frontend_pkg::*;
    import eisoc_decode_pkg::*;
    import eisoc_predictor_pkg::*;
    typedef enum logic [2 : 0] {
        NORMAL,
        CORRECTION_START,
        CORRECTION_WAIT,
        CORRECTION_EVENT,
        FENCE_DRAIN,
        FENCE_START,
        FENCE_WAIT
    } phase_e;
    phase_e phase_q;
    btb_candidate_t candidate;
    branch_predecode_t predecoded;
    prediction_t selected;
    btb_lookup_rsp_t lookup_q;
    prediction_rsp_t prediction_q;
    logic lookup_pending_q, prediction_pending_q, restart_pending_q;
    recovery_t restart_q, fence_q, ras_recovery;
    decode_correction_t correction_q;
    logic wait_q, wait_frontend_q, correction_frontend_q;
    instr_id_t wait_id_q;
    logic busy, ras_top_valid, ras_action_ready, ras_retire_ready, ras_correction_ready;
    logic ras_owner_ready, ras_recovery_valid, ras_correction_valid;
    pc_t ras_top;
    ras_state_t unused_speculative, unused_committed;
    ras_log_count_t unused_log_count;
    ras_action_record_t action;
    logic bht_taken;
    logic [1 : 0] unused_counter;
    logic update_valid, training_ready, training_empty, training_enable, retire_fire;
    logic retained_retirement_barrier, resolving_retirement_barrier;
    predictor_train_t update_record;
    logic correction_fire, resolution_fire, restart_fire, fence_fire, prediction_fire;
    logic normal_admission, cancel_responses, needs_restart, duplicate_resolution,
          resolution_qualified;
    logic ras_owner_valid, table_invalidate;
    logic [ROB_ENTRIES - 1 : 0] seen_valid_q;
    instr_id_t [ROB_ENTRIES - 1 : 0] seen_id_q;
    int free_seen;
    instr_id_t retired_id_q;
    logic retired_valid_q, unused_resolution;
    pc_t predicted_next;
    assign unused_resolution = ^resolution_i;

    eisoc_bht u_bht(clk_i,
                    rst_ni,
                    prediction_i.instruction.pc,
                    bht_taken,
                    unused_counter,
                    update_valid && update_record.cf_type == CF_CONDITIONAL,
                    update_record.pc,
                    update_record.actual_taken);
    eisoc_btb u_btb(clk_i,
                    rst_ni,
                    table_invalidate,
                    lookup_i.pc,
                    candidate,
                    update_valid && update_record.actual_taken,
                    update_record);
    eisoc_branch_predecode u_predecode(prediction_i.instruction.raw,
                                       prediction_i.instruction.length,
                                       prediction_i.instruction.raw_byte_valid,
                                       predecoded);
    eisoc_prediction_select u_select(prediction_i,
                                     predecoded,
                                     bht_taken,
                                     ras_top_valid,
                                     ras_top,
                                     selected);
    eisoc_predictor_training u_training(clk_i,
                                        rst_ni,
                                        training_enable,
                                        train_valid_i,
                                        training_ready,
                                        train_i,
                                        update_valid,
                                        1'b1,
                                        update_record,
                                        training_empty);
    eisoc_ras_recovery u_ras_recovery(.clk_i,
                                      .rst_ni,
                                      .action_valid_i(prediction_fire && action.action != RAS_NONE),
                                      .action_ready_o(ras_action_ready),
                                      .action_i(action),
                                      .retire_valid_i(retire_fire),
                                      .retire_ready_o(ras_retire_ready),
                                      .retire_i(train_i),
                                      .owner_valid_i(ras_owner_valid),
                                      .owner_ready_o(ras_owner_ready),
                                      .owner_instr_i,
                                      .recovery_valid_i(ras_recovery_valid),
                                      .recovery_i(ras_recovery),
                                      .correction_valid_i(ras_correction_valid),
                                      .correction_ready_o(ras_correction_ready),
                                      .correction_i(phase_q == NORMAL ? correction_i
                                                                      : correction_q),
                                      .busy_o(busy),
                                      .top_valid_o(ras_top_valid),
                                      .top_address_o(ras_top),
                                      .speculative_o(unused_speculative),
                                      .committed_o(unused_committed),
                                      .count_o(unused_log_count));
    assign correction_ready_o = rst_ni && !recovery_valid_i && phase_q == NORMAL && !busy &&
                                !restart_pending_q && !fence_valid_i && ras_correction_ready;
    assign correction_fire = correction_valid_i && correction_ready_o;
    assign fence_ready_o =
               rst_ni && !recovery_valid_i && phase_q == NORMAL && !busy
               && (!restart_pending_q || (restart_q.scope == REC_ARCHITECTURAL
                   && recovery_kills_instr(fence_scope_i.scope, fence_scope_i.boundary_valid,
                       fence_scope_i.boundary, fence_scope_i.boundary_inclusive, restart_q.boundary, 1'b0)));
    assign fence_fire = fence_valid_i && fence_ready_o;
    assign restart_valid_o = rst_ni && !recovery_valid_i && restart_pending_q &&
        !(resolution_valid_i && resolution_qualified && phase_q==NORMAL && !busy &&
          restart_q.scope==REC_ARCHITECTURAL && resolution_i.instr_id<restart_q.boundary);
    assign restart_o = restart_q;
    assign restart_pending_o = restart_pending_q;

    always_comb begin
        retire_barrier_valid_o = wait_q;
        retire_barrier_o = wait_id_q;
        if (restart_pending_q && restart_q.scope == REC_ARCHITECTURAL &&
            restart_q.boundary_valid && (!retire_barrier_valid_o ||
                                         restart_q.boundary < retire_barrier_o)) begin
            retire_barrier_valid_o = 1;
            retire_barrier_o = restart_q.boundary;
        end
        // A live resolution may establish a restart on this edge.
        if (resolution_valid_i && resolution_i.live &&
            (!retire_barrier_valid_o || resolution_i.instr_id < retire_barrier_o)) begin
            retire_barrier_valid_o = 1;
            retire_barrier_o = resolution_i.instr_id;
        end
    end
    assign restart_fire = restart_valid_o && restart_ready_i;
    assign ras_correction_valid = phase_q == CORRECTION_START && !recovery_valid_i;
    assign table_invalidate = phase_q == FENCE_START && !recovery_valid_i;
    assign ras_recovery_valid = recovery_valid_i || table_invalidate ||
                                (restart_fire && phase_q != CORRECTION_EVENT);
    assign ras_recovery = recovery_valid_i ? recovery_i : table_invalidate ? fence_q : restart_q;
    assign normal_admission = rst_ni && phase_q == NORMAL && !busy && !recovery_valid_i &&
                              !restart_pending_q && !wait_q && !correction_valid_i &&
                              !resolution_valid_i && !fence_valid_i;
    assign frontend_blocked_o = !normal_admission;
    assign wait_valid_o = wait_q;
    assign wait_instr_o = wait_id_q;
    assign retained_retirement_barrier = restart_pending_q && restart_q.cause == REC_BRANCH &&
                                         restart_q.scope == REC_ARCHITECTURAL &&
                                         restart_q.boundary_valid &&
                                         train_i.instr_id >= restart_q.boundary;
    assign resolving_retirement_barrier =
               resolution_fire && needs_restart && train_i.instr_id >= resolution_i.instr_id;
    assign training_enable = rst_ni && (phase_q == NORMAL || phase_q == CORRECTION_EVENT) &&
                             !recovery_valid_i && !correction_fire && !fence_fire &&
                             !restart_fire && ras_retire_ready && !retained_retirement_barrier &&
                             !resolving_retirement_barrier &&
                             (!wait_q || train_i.instr_id != wait_id_q);
    assign train_ready_o = training_ready;
    assign retire_fire = train_valid_i && train_ready_o;
    assign owner_ready_o = rst_ni && !recovery_valid_i && !correction_fire && !fence_fire &&
                           !restart_fire && ras_owner_ready;
    assign ras_owner_valid = owner_valid_i && owner_ready_o;

    always_comb begin
        free_seen = -1;
        duplicate_resolution = retired_valid_q && resolution_i.instr_id <= retired_id_q;
        for (int i = 0; i < ROB_ENTRIES; i++) begin
            if (!seen_valid_q[i] && free_seen == -1)
                free_seen = i;
            if (seen_valid_q[i] && seen_id_q[i] == resolution_i.instr_id)
                duplicate_resolution = 1;
        end
        predicted_next = resolution_i.instruction.prediction.predicted_taken
                             ? resolution_i.instruction.prediction.predicted_target
                             : resolution_i.instruction.pc +
                                   64'(instr_length_bytes(resolution_i.instruction.length));
        resolution_qualified = resolution_i.live && !resolution_i.fault_valid &&
                               resolution_i.instruction.prediction.cf_type != CF_NONE &&
                               resolution_i.instr_id == resolution_i.instruction.instr_id &&
                               !duplicate_resolution;
        if (resolution_i.instruction.prediction.resolution_required)
            resolution_qualified =
                resolution_qualified && wait_q && wait_id_q == resolution_i.instr_id;
        needs_restart =
            resolution_qualified &&
            (resolution_i.instruction.prediction.resolution_required ||
             !resolution_i.instruction.prediction.valid ||
             !resolution_i.instruction.prediction.direction_valid ||
             resolution_i.instruction.prediction.predicted_taken != resolution_i.actual_taken ||
             (resolution_i.actual_taken && !resolution_i.instruction.prediction.target_valid) ||
             predicted_next != resolution_i.actual_next_pc);
    end
    assign resolution_ready_o = rst_ni && !recovery_valid_i && phase_q == NORMAL && !busy &&
                                (!restart_pending_q || (resolution_qualified && restart_q.scope==REC_ARCHITECTURAL &&
                                  resolution_i.instr_id<restart_q.boundary)) && !correction_fire && !fence_valid_i &&
                                (!resolution_qualified || free_seen != -1);
    assign resolution_fire = resolution_valid_i && resolution_ready_o;
    always_comb begin
        resolution_verdict_o='0;
        resolution_verdict_o.accepted=resolution_fire;
        resolution_verdict_o.correct=resolution_fire && resolution_qualified && !needs_restart;
        resolution_verdict_o.restart=resolution_fire && needs_restart;
        resolution_verdict_o.fault=resolution_fire && resolution_i.live && resolution_i.fault_valid &&
            !duplicate_resolution && resolution_i.instr_id==resolution_i.instruction.instr_id;
        resolution_verdict_o.rejected=resolution_fire && !resolution_qualified && !resolution_verdict_o.fault;
    end
    // Cancellation returns response ownership; live instructions may retry after recovery.
    assign cancel_responses = recovery_valid_i || correction_fire || fence_fire || restart_fire ||
                              (resolution_fire && needs_restart);
    assign lookup_cancel_o = rst_ni && lookup_pending_q && cancel_responses;
    assign prediction_cancel_o = rst_ni && prediction_pending_q && cancel_responses;
    assign lookup_valid_o = rst_ni && lookup_pending_q && !cancel_responses;
    assign lookup_o = lookup_q;
    assign lookup_ready_o = normal_admission && (!lookup_pending_q || lookup_ready_i);
    assign prediction_valid_o = rst_ni && prediction_pending_q && !cancel_responses;
    assign prediction_o = prediction_q;
    assign prediction_ready_o = normal_admission && !prediction_pending_q &&
                                (selected.ras_action == RAS_NONE || ras_action_ready);
    assign prediction_fire = prediction_valid_o && prediction_ready_i;
    assign action = '{
        instr_id: prediction_q.instruction.instr_id,
        stream_id: prediction_q.instruction.stream_id,
        action: prediction_q.prediction.ras_action,
        return_address:
            prediction_q.instruction.pc + 64'(instr_length_bytes(prediction_q.instruction.length)),
        frontend_owned: 1'b1
    };

    always_ff @(posedge clk_i) begin
        if (!rst_ni) begin
            phase_q <= NORMAL;
            lookup_pending_q <= 0;
            prediction_pending_q <= 0;
            restart_pending_q <= 0;
            wait_q <= 0;
            wait_id_q <= 0;
            wait_frontend_q <= 1;
            seen_valid_q <= '0;
            retired_valid_q <= 0;
            retired_id_q <= 0;
            fence_done_o <= 0;
            correction_frontend_q <= 1;
            correction_q <= '0;
            fence_q <= '0;
            restart_q <= '0;
        end else begin
            fence_done_o <= 0;
            if (lookup_valid_o && lookup_ready_i)
                lookup_pending_q <= 0;
            if (lookup_valid_i && lookup_ready_o) begin
                lookup_pending_q <= 1;
                lookup_q <= '{request: lookup_i, candidate: candidate};
            end
            if (prediction_fire) begin
                prediction_pending_q <= 0;
                if (prediction_q.prediction.resolution_required) begin
                    wait_q <= 1;
                    wait_id_q <= prediction_q.instruction.instr_id;
                    wait_frontend_q <= 1;
                end
            end
            if (prediction_valid_i && prediction_ready_o) begin
                prediction_pending_q <= 1;
                prediction_q <= '{instruction: prediction_i.instruction, prediction: selected};
            end
            if (cancel_responses) begin
                lookup_pending_q <= 0;
                prediction_pending_q <= 0;
            end
            if (owner_valid_i && owner_ready_o) begin
                if (owner_instr_i == wait_id_q)
                    wait_frontend_q <= 0;
                if (owner_instr_i == correction_q.instr_id)
                    correction_frontend_q <= 0;
            end
            if (retire_fire) begin
                retired_id_q <= train_i.instr_id;
                retired_valid_q <= 1;
                for (int i = 0; i < ROB_ENTRIES; i++)
                    if (seen_valid_q[i] && seen_id_q[i] == train_i.instr_id)
                        seen_valid_q[i] <= 0;
            end
            if (restart_fire) begin
                restart_pending_q <= 0;
                if (wait_q && (restart_q.boundary == wait_id_q ||
                               recovery_kills_instr(
                                   restart_q.scope, restart_q.boundary_valid, restart_q.boundary,
                                   restart_q.boundary_inclusive, wait_id_q, wait_frontend_q)))
                    wait_q <= 0;
                if (phase_q == CORRECTION_EVENT) begin
                    phase_q <= NORMAL;
                    if (correction_q.require_backend_resolution) begin
                        wait_q <= 1;
                        wait_id_q <= correction_q.instr_id;
                    end
                end
            end
            if (resolution_fire && resolution_qualified) begin
                if (!(retire_fire && train_i.instr_id == resolution_i.instr_id)) begin
                    seen_valid_q[free_seen] <= 1;
                    seen_id_q[free_seen] <= resolution_i.instr_id;
                end
                if (needs_restart) begin
                    restart_pending_q <= 1;
                    restart_q <= '{
                        cause: REC_BRANCH,
                        scope: REC_ARCHITECTURAL,
                        boundary_valid: 1'b1,
                        boundary: resolution_i.instr_id,
                        boundary_inclusive: 1'b0,
                        redirect_valid: 1'b1,
                        redirect_pc: resolution_i.actual_next_pc
                    };
                end
            end
            case (phase_q)
                NORMAL:
                    if (fence_fire) begin
                        restart_pending_q <= 0;
                        fence_q <= fence_scope_i;
                        phase_q <= FENCE_DRAIN;
                    end else if (correction_fire) begin
                        correction_q <= correction_i;
                        correction_frontend_q <= 1;
                        phase_q <= CORRECTION_START;
                        if (wait_q && wait_frontend_q && wait_id_q >= correction_i.instr_id)
                            wait_q <= 0;
                        if (correction_i.require_backend_resolution) begin
                            wait_q <= 1;
                            wait_id_q <= correction_i.instr_id;
                            wait_frontend_q <= 1;
                        end
                    end
                CORRECTION_START:
                    if (ras_correction_valid && ras_correction_ready)
                        phase_q <= CORRECTION_WAIT;
                CORRECTION_WAIT:
                    if (!busy && !recovery_valid_i) begin
                        phase_q <= CORRECTION_EVENT;
                        restart_pending_q <= 1;
                        restart_q <= '{
                            cause: REC_DECODE_CORRECTION,
                            scope: REC_FRONTEND_ONLY,
                            boundary_valid: 1'b1,
                            boundary: correction_q.instr_id,
                            boundary_inclusive: 1'b0,
                            redirect_valid: correction_q.restart_valid,
                            redirect_pc: correction_q.restart_pc
                        };
                    end
                FENCE_DRAIN:
                    if (training_empty && !recovery_valid_i)
                        phase_q <= FENCE_START;
                FENCE_START:
                    if (!recovery_valid_i)
                        phase_q <= FENCE_WAIT;
                FENCE_WAIT:
                    if (!busy && !recovery_valid_i) begin
                        phase_q <= NORMAL;
                        fence_done_o <= 1;
                    end
                default:
                    ;
            endcase
            if (table_invalidate && wait_q &&
                recovery_kills_instr(fence_q.scope, fence_q.boundary_valid, fence_q.boundary,
                                     fence_q.boundary_inclusive, wait_id_q, wait_frontend_q))
                wait_q <= 0;
            if (ras_recovery_valid) begin
                for (int i = 0; i < ROB_ENTRIES; i++)
                    if (seen_valid_q[i] &&
                        recovery_kills_instr(ras_recovery.scope, ras_recovery.boundary_valid,
                                             ras_recovery.boundary, ras_recovery.boundary_inclusive,
                                             seen_id_q[i], 1'b0))
                        seen_valid_q[i] <= 0;
            end
            if (recovery_valid_i) begin
                if (wait_q && recovery_kills_instr(
                                  recovery_i.scope, recovery_i.boundary_valid, recovery_i.boundary,
                                  recovery_i.boundary_inclusive, wait_id_q, wait_frontend_q))
                    wait_q <= 0;
                if (restart_pending_q &&
                    recovery_kills_instr(recovery_i.scope, recovery_i.boundary_valid,
                                         recovery_i.boundary, recovery_i.boundary_inclusive,
                                         restart_q.boundary,
                                         phase_q == CORRECTION_EVENT && correction_frontend_q))
                    restart_pending_q <= 0;
                if (phase_q inside {CORRECTION_START, CORRECTION_WAIT, CORRECTION_EVENT} &&
                    recovery_kills_instr(recovery_i.scope, recovery_i.boundary_valid,
                                         recovery_i.boundary, recovery_i.boundary_inclusive,
                                         correction_q.instr_id, correction_frontend_q)) begin
                    phase_q <= NORMAL;
                    restart_pending_q <= 0;
                end
            end
        end
    end
    assert property (@(posedge clk_i) disable iff(!rst_ni) prediction_fire &&
                         action.action != RAS_NONE |->
                     ras_action_ready);
    assert property (@(posedge clk_i) disable iff(!rst_ni) retire_fire |-> ras_retire_ready);
    assert property (@(posedge clk_i) disable iff(!rst_ni) prediction_valid_o &&
                         !prediction_ready_i |=> cancel_responses ||
                     (prediction_valid_o && $stable(prediction_o)));
    assert property (@(posedge clk_i) disable iff(!rst_ni) retire_fire |->
                     train_i.cf_type != CF_NONE && instr_length_supported(train_i.length) &&
                         (!retired_valid_q || train_i.instr_id > retired_id_q));
    assert property (@(posedge clk_i) disable iff(!rst_ni) table_invalidate |->
                     training_empty && !update_valid);
    assert property (@(posedge clk_i) disable iff(!rst_ni) phase_q == NORMAL && !busy &&
                         !recovery_valid_i && !restart_pending_q && !fence_valid_i &&
                         !correction_ready_o && (!resolution_qualified || free_seen != -1) |->
                     resolution_ready_o);
    assert property (@(posedge clk_i) disable iff(!rst_ni) retire_fire |->
                     !wait_q || train_i.instr_id != wait_id_q);
    assert property (@(posedge clk_i) disable iff(!rst_ni) retire_fire && restart_pending_q &&
                         restart_q.cause == REC_BRANCH && restart_q.scope == REC_ARCHITECTURAL &&
                         restart_q.boundary_valid |->
                     train_i.instr_id < restart_q.boundary);
    assert property (@(posedge clk_i) disable iff(!rst_ni) retire_fire && resolution_fire &&
                         needs_restart |->
                     train_i.instr_id < resolution_i.instr_id);
endmodule
`default_nettype wire
