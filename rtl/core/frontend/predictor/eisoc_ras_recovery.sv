`default_nettype none
module eisoc_ras_recovery
    (input logic clk_i, rst_ni,
     input logic action_valid_i,
     output logic action_ready_o,
     input eisoc_predictor_pkg::ras_action_record_t action_i,
     input logic retire_valid_i,
     output logic retire_ready_o,
     input eisoc_predictor_pkg::predictor_train_t retire_i,
     input logic owner_valid_i,
     output logic owner_ready_o,
     input eisoc_types_pkg::instr_id_t owner_instr_i,
     input logic recovery_valid_i,
     input eisoc_frontend_pkg::recovery_t recovery_i,
     input logic correction_valid_i,
     output logic correction_ready_o,
     input eisoc_decode_pkg::decode_correction_t correction_i,
     output logic busy_o,
     output logic top_valid_o,
     output eisoc_types_pkg::pc_t top_address_o,
     output eisoc_predictor_pkg::ras_state_t speculative_o, committed_o,
     output eisoc_predictor_pkg::ras_log_count_t count_o);
    import eisoc_config_pkg::*;
    import eisoc_types_pkg::*;
    import eisoc_isa_pkg::*;
    import eisoc_frontend_pkg::*;
    import eisoc_decode_pkg::*;
    import eisoc_predictor_pkg::*;
    typedef enum logic [1 : 0] { IDLE, FILTER, RESTORE, REPLAY } phase_e;
    phase_e phase_q;
    ras_action_record_t [RAS_ACTION_LOG_ENTRIES - 1 : 0] log_q, log_d;
    ras_log_count_t count_q, count_d;
    int kept, replay_q;
    recovery_t recovery_q;
    decode_correction_t correction_q;
    logic correction_room;
    logic repair_q, spec_valid, spec_action_valid, retire_fire, action_fire, inserted;
    ras_action_e spec_action;
    pc_t spec_address;
    ras_action_record_t repaired;
    logic unused_inputs, unused_committed_valid;
    pc_t unused_committed_top;
    recovery_t filtering;
    assign unused_inputs = ^{
      retire_i, correction_q, recovery_q, filtering
    };
    assign busy_o = phase_q != IDLE;
    assign count_o = count_q;
    assign correction_ready_o = rst_ni && !recovery_valid_i && phase_q == IDLE && correction_room;
    assign retire_ready_o = rst_ni && !recovery_valid_i &&
                            !(correction_valid_i && correction_ready_o) && phase_q == IDLE;
    assign owner_ready_o = retire_ready_o;
    assign action_ready_o =
               retire_ready_o && !correction_valid_i && int'(count_q) < RAS_ACTION_LOG_ENTRIES - 1;
    assign retire_fire = retire_valid_i && retire_ready_o;
    assign action_fire = action_valid_i && action_ready_o;
    assign top_valid_o = spec_valid && !busy_o && !recovery_valid_i && !correction_valid_i;

    eisoc_ras u_committed_ras(.clk_i,
                              .rst_ni,
                              .top_valid_o(unused_committed_valid),
                              .top_address_o(unused_committed_top),
                              .action_valid_i(retire_fire),
                              .action_i(retire_i.ras_action),
                              .return_address_i(retire_i.pc +
                                                64'(instr_length_bytes(retire_i.length))),
                              .state_o(committed_o),
                              .restore_valid_i(1'b0),
                              .restore_state_i('0));
    eisoc_ras u_speculative_ras(.clk_i,
                                .rst_ni,
                                .top_valid_o(spec_valid),
                                .top_address_o,
                                .action_valid_i(spec_action_valid),
                                .action_i(spec_action),
                                .return_address_i(spec_address),
                                .state_o(speculative_o),
                                .restore_valid_i(phase_q == RESTORE && !recovery_valid_i),
                                .restore_state_i(committed_o));
    always_comb begin
        correction_room = int'(count_q) < RAS_ACTION_LOG_ENTRIES;
        for (int i = 0; i < RAS_ACTION_LOG_ENTRIES; i++)
            if (i < int'(count_q) &&
                (log_q[i].instr_id == correction_i.instr_id ||
                 (log_q[i].frontend_owned && log_q[i].instr_id > correction_i.instr_id)))
                correction_room = 1;
    end
    always_comb begin
        spec_action_valid = 0;
        spec_action = RAS_NONE;
        spec_address = '0;
        if (!recovery_valid_i) begin
            if (phase_q == REPLAY && replay_q < int'(count_q)) begin
                spec_action_valid = 1;
                spec_action = log_q[replay_q].action;
                spec_address = log_q[replay_q].return_address;
            end else if (action_fire) begin
                spec_action_valid = 1;
                spec_action = action_i.action;
                spec_address = action_i.return_address;
            end
        end
        filtering = recovery_valid_i ? recovery_i : recovery_q;
        log_d = log_q;
        kept = 0;
        inserted = 0;
        repaired = '{
            instr_id: correction_q.instr_id,
            stream_id: correction_q.stream_id,
            action: correction_q.authoritative_ras,
            return_address: correction_q.restart_pc,
            frontend_owned: 1'b1
        };
        for (int i = 0; i < RAS_ACTION_LOG_ENTRIES; i++) begin
            if (i < int'(count_q)) begin
                if (recovery_valid_i || phase_q == FILTER) begin
                    if (!recovery_kills_instr(filtering.scope, filtering.boundary_valid,
                                              filtering.boundary, filtering.boundary_inclusive,
                                              log_q[i].instr_id, log_q[i].frontend_owned) &&
                        !(repair_q && !recovery_valid_i &&
                          log_q[i].instr_id == correction_q.instr_id) &&
                        !(repair_q && log_q[i].frontend_owned &&
                          log_q[i].instr_id > correction_q.instr_id)) begin
                        if (!recovery_valid_i && repair_q && !inserted &&
                            repaired.action != RAS_NONE && repaired.instr_id < log_q[i].instr_id)
                        begin
                            log_d[kept] = repaired;
                            kept++;
                            inserted = 1;
                        end
                        log_d[kept] = log_q[i];
                        kept++;
                    end
                end else if (!(retire_fire && log_q[i].instr_id == retire_i.instr_id)) begin
                    log_d[kept] = log_q[i];
                    if (owner_valid_i && owner_ready_o && log_q[i].instr_id == owner_instr_i)
                        log_d[kept].frontend_owned = 0;
                    kept++;
                end
            end
        end
        if (!recovery_valid_i && phase_q == FILTER && repair_q && !inserted &&
            repaired.action != RAS_NONE) begin
            log_d[kept] = repaired;
            kept++;
        end
        if (action_fire && action_i.action != RAS_NONE) begin
            log_d[kept] = action_i;
            kept++;
        end
        count_d = ras_log_count_t'(kept);
    end
    always_ff @(posedge clk_i) begin
        if (!rst_ni) begin
            phase_q <= IDLE;
            count_q <= '0;
            replay_q <= 0;
            repair_q <= 0;
            recovery_q <= '0;
            correction_q <= '0;
        end else if (recovery_valid_i) begin
            // Filter immediately on superseding recovery; never expose partial replay.
            recovery_q <= recovery_i;
            repair_q <= repair_q && phase_q == FILTER &&
                        !recovery_kills_instr(recovery_i.scope, recovery_i.boundary_valid,
                                              recovery_i.boundary, recovery_i.boundary_inclusive,
                                              correction_q.instr_id, 1'b1);
            log_q <= log_d;
            count_q <= count_d;
            phase_q <= FILTER;
            replay_q <= 0;
        end else begin
            log_q <= log_d;
            count_q <= count_d;
            case (phase_q)
                IDLE:
                    if (correction_valid_i && correction_ready_o) begin
                        correction_q <= correction_i;
                        recovery_q <= '{
                            cause: REC_DECODE_CORRECTION,
                            scope: REC_FRONTEND_ONLY,
                            boundary_valid: 1'b1,
                            boundary: correction_i.instr_id,
                            boundary_inclusive: 1'b0,
                            redirect_valid: 1'b0,
                            redirect_pc: 64'd0
                        };
                        repair_q <= 1;
                        phase_q <= FILTER;
                    end
                FILTER: begin
                    phase_q <= RESTORE;
                    repair_q <= 0;
                end
                RESTORE: begin
                    replay_q <= 0;
                    phase_q <= REPLAY;
                end
                REPLAY:
                    if (replay_q >= int'(count_q) - 1)
                        phase_q <= IDLE;
                    else
                        replay_q <= replay_q + 1;
                default:
                    phase_q <= IDLE;
            endcase
        end
    end
    assert property (@(posedge clk_i) disable iff(!rst_ni) kept <= RAS_ACTION_LOG_ENTRIES);
    for (genvar i = 1; i < RAS_ACTION_LOG_ENTRIES; i++) begin : gen_order
        assert property (@(posedge clk_i) disable iff(!rst_ni) i < int'(count_q) |->
                         log_q[i - 1].instr_id < log_q[i].instr_id);
    end
endmodule
`default_nettype wire
