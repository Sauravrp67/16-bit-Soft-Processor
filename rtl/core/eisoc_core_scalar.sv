`default_nettype none

module eisoc_core_scalar
    import eisoc_config_pkg::*;
    import eisoc_types_pkg::*;
    import eisoc_isa_pkg::*;
    import eisoc_opcode_pkg::*;
    import eisoc_frontend_pkg::*;
    import eisoc_decode_pkg::*;
    import eisoc_fetch_pkg::*;
    import eisoc_predictor_pkg::*;
    import eisoc_frontend_integration_pkg::*;
    import eisoc_backend_pkg::*;
    import eisoc_rename_pkg::*;
    import eisoc_rob_pkg::*;
    import eisoc_dispatch_pkg::*;
    import eisoc_issue_pkg::*;
    import eisoc_execution_pkg::*;
(
    input logic clk_i,
    input logic rst_ni,
    input pc_t reset_pc_i,
    input logic single_live_i,
    input dispatch_credits_t memory_credits_i,
    input xlen_t time_i,
    input logic external_pending_i,
    input logic timer_pending_i,

    output logic access_valid_o,
    input logic access_ready_i,
    output pc_t access_pc_o,
    input fetch_parcel_mask_t executable_i,
    output logic cache_valid_o,
    input logic cache_ready_i,
    output fetch_block_req_t cache_o,
    input logic response_valid_i,
    output logic response_ready_o,
    input fetch_block_rsp_t response_i,
    output logic cache_sync_valid_o,
    input logic cache_sync_ready_i,
    input logic cache_sync_done_i,

    output logic memory_probe_valid_o,
    output memory_request_t memory_probe_o,
    input logic classification_valid_i,
    input service_kind_e classification_kind_i,
    input logic classification_authorization_i,
    input logic classification_irrevocable_i,
    output logic memory_valid_o,
    input logic memory_ready_i,
    output memory_request_t memory_o,
    output logic memory_cancel_o,
    input logic memory_response_valid_i,
    output logic memory_response_ready_o,
    input service_ref_t memory_response_reference_i,
    input rob_completion_t memory_response_i,
    output logic clear_lr_valid_o,
    input logic clear_lr_ready_i,

    input logic replay_valid_i,
    output logic replay_ready_o,
    input backend_recovery_t replay_i,
    output retire_count_t retired_count_o,
    output pc_t committed_next_pc_o,
    output xlen_t mstatus_o,
    output xlen_t mie_o,
    output xlen_t mtvec_o,
    output xlen_t mepc_o,
    output xlen_t cycle_o,
    output xlen_t instret_o,
    output logic [4:0] fflags_o,
    output logic [2:0] frm_o,
    output logic [PMP_ENTRIES-1:0][7:0] pmpcfg_o,
    output logic [PMP_ENTRIES-1:0][PADDR_WIDTH-3:0] pmpaddr_o,
    output logic protocol_error_o,
    output logic exhaustion_o,
    output frontend_status_t frontend_status_o
);
    localparam int COMPLETION_SOURCES = INPUT_RECORDS + 2;
    rename_count_t admission_count;
    dispatch_admissions_t admissions;
    rob_banks_t banks;
    rob_entry_t head;
    rob_head_bundle_t retirement_heads;
    logic authorization_valid, authorization_ready, fault_valid, cleanup_valid;
    rob_cleanup_t cleanup;
    logic recovery_active, accepted_recovery_valid, recovery_was_active_q;
    recovery_t accepted_recovery;
    logic [INPUT_RECORDS-1:0] execution_valid, execution_ready, execution_cancel;
    execution_inputs_t execution;
    execution_contexts_t contexts;
    logic [INPUT_RECORDS-1:0] unit_valid, unit_ready;
    execution_results_t unit_result;
    logic [NUM_BRANCH_UNITS-1:0] branch_valid, branch_ready;
    rob_resolution_t [NUM_BRANCH_UNITS-1:0] branch_result;
    logic [NUM_AGUS-1:0] agu_valid, agu_ready;
    memory_request_t [NUM_AGUS-1:0] agu_request;
    logic head_valid, head_ready, head_cancel, head_result_valid, head_result_ready;
    execution_input_t head_input;
    execution_result_t head_result;
    logic head_memory_valid, head_memory_ready;
    memory_request_t head_memory;
    logic [NUM_AGUS:0] ticket_request_valid, ticket_request_ready;
    memory_request_t [NUM_AGUS:0] ticket_request;

    logic [COMPLETION_SOURCES-1:0] producer_valid, producer_ready;
    execution_result_t [COMPLETION_SOURCES-1:0] producer_result;
    logic [RENAME_WIDTH-1:0] arbiter_valid, arbiter_ready, completion_valid, completion_ready;
    logic [RENAME_WIDTH-1:0] completion_applied, write_accept, effect_capacity, completion_cancel;
    execution_completions_t completion_result;
    rob_completions_t completions, writes;
    logic validation_valid, validation_ready, validation_cancel;
    rob_completion_t validation;
    logic ticket_completion_valid, ticket_completion_ready;
    execution_result_t ticket_completion;
    parent_effects_t parent_effects;
    logic [ROB_ENTRIES-1:0] effects_complete, retired_rows;
    logic [COMMIT_WIDTH-1:0] publication;
    retirement_effects_t published_effects;
    retire_count_t effects_capacity;
    logic resolution_applied;

    csr_ctrl_t validation_probe, head_csr_request, csr_request;
    xlen_t head_csr_source, mip;
    prepared_csr_t csr_prepared;
    logic csr_illegal, head_csr_ready;
    logic irreversible_pending, accepting_irreversible, irreversible_reserved, head_fault_safe;
    logic synchronization_valid, synchronization_publish, synchronization_capacity, commit_sync_capacity;
    parent_effect_t synchronization;
    logic block_retirement, block_authorization, trap_publish, event_admitted, event_active;
    architectural_event_t event_payload;
    logic architectural_recovery_valid, architectural_recovery_ready;
    backend_recovery_t architectural_recovery;
    logic recovery_valid, recovery_ready;
    logic qualified_replay_valid, replay_discarded;
    backend_recovery_t qualified_replay;
    backend_recovery_t recovery;

    /* verilator lint_off UNUSEDSIGNAL */
    issue_entries_t observed_entries;
    input_states_t observed_states;
    rob_count_t occupancy, live_count;
    staging_count_t staging_count;
    scalar_maps_t rat, rrat;
    scalar_owners_t owners;
    rename_checkpoints_t checkpoints;
    logic unused_observers;
    assign unused_observers = ^{completion_cancel, validation_cancel, synchronization_valid, event_admitted, write_accept, writes, replay_discarded};
    /* verilator lint_on UNUSEDSIGNAL */

    eisoc_core_scheduling u_core(
        .clk_i, .rst_ni, .credits_i(memory_credits_i), .admission_count_o(admission_count), .admission_o(admissions),
        .completion_valid_i(completion_valid), .completion_i(completions), .completion_ready_o(completion_ready),
        .completion_applied_o(completion_applied), .write_accept_o(write_accept), .write_o(writes),
        .execution_valid_o(execution_valid), .execution_ready_i(execution_ready), .execution_o(execution),
        .execution_cancel_o(execution_cancel), .issue_entries_o(observed_entries), .input_states_o(observed_states),
        .branch_valid_i(branch_valid[0]), .branch_i(branch_result[0]), .branch_ready_o(branch_ready[0]),
        .recovery_valid_i(recovery_valid), .recovery_capacity_i(1'b1), .recovery_i(recovery), .recovery_ready_o(recovery_ready),
        .effects_capacity_i(effects_capacity), .retired_count_o, .retirement_heads_o(retirement_heads),
        .ordered_service_enable_i(!block_authorization),
        .accepted_recovery_valid_o(accepted_recovery_valid), .accepted_recovery_o(accepted_recovery),
        .authorization_valid_o(authorization_valid), .authorization_ready_i(authorization_ready),
        .head_service_o(head), .fault_valid_o(fault_valid), .cleanup_valid_o(cleanup_valid), .cleanup_o(cleanup), .cleanup_ready_i(1'b1),
        .banks_o(banks), .occupancy_o(occupancy), .live_count_o(live_count), .staging_count_o(staging_count),
        .rat_o(rat), .rrat_o(rrat), .owners_o(owners), .checkpoints_o(checkpoints), .recovery_active_o(recovery_active),
        .protocol_error_o, .exhaustion_o, .reset_pc_i, .single_live_i,
        .access_valid_o, .access_ready_i, .access_pc_o, .executable_i,
        .cache_valid_o, .cache_ready_i, .cache_o, .response_valid_i, .response_ready_o, .response_i,
        .cache_sync_valid_o, .cache_sync_ready_i, .cache_sync_done_i, .frontend_status_o
    );

    eisoc_execution u_execution(
        .clk_i, .rst_ni, .input_valid_i(execution_valid), .input_ready_o(execution_ready), .input_i(execution),
        .input_cancel_i(execution_cancel), .contexts_i(contexts), .banks_i(banks),
        .recovery_fire_i(accepted_recovery_valid), .recovery_i(accepted_recovery),
        .result_valid_o(unit_valid), .result_ready_i(unit_ready), .result_o(unit_result),
        .resolution_valid_o(branch_valid), .resolution_ready_i(branch_ready), .resolution_o(branch_result),
        .memory_valid_o(agu_valid), .memory_ready_i(agu_ready), .memory_o(agu_request),
        .head_valid_o(head_valid), .head_ready_i(head_ready), .head_o(head_input), .head_cancel_o(head_cancel),
        .head_result_valid_i(head_result_valid), .head_result_ready_o(head_result_ready), .head_result_i(head_result)
    );

    eisoc_state_validation u_validation(
        .clk_i, .rst_ni, .banks_i(banks), .head_i(head),
        .recovery_fire_i(accepted_recovery_valid), .recovery_active_i(recovery_active), .recovery_i(accepted_recovery),
        .mstatus_i(mstatus_o), .frm_i(frm_o), .permission_probe_o(validation_probe), .csr_illegal_i(csr_illegal),
        .completion_valid_o(validation_valid), .completion_ready_i(validation_ready), .completion_o(validation),
        .completion_cancel_o(validation_cancel), .contexts_o(contexts)
    );
    assign csr_request = validation_probe.valid ? validation_probe : head_csr_request;
    assign head_csr_ready = !validation_probe.valid;
    eisoc_head_service u_head(
        .clk_i, .rst_ni, .input_valid_i(head_valid), .input_ready_o(head_ready), .input_i(head_input),
        .input_cancel_i(head_cancel), .head_i(head), .mstatus_i(mstatus_o), .mepc_i(mepc_o),
        .csr_request_o(head_csr_request), .csr_source_o(head_csr_source), .csr_prepared_i(csr_prepared),
        .csr_illegal_i(csr_illegal), .csr_port_ready_i(head_csr_ready),
        .result_valid_o(head_result_valid), .result_ready_i(head_result_ready), .result_o(head_result),
        .result_cancel_i(!execution_live(head_result.completion.work, banks, accepted_recovery_valid, accepted_recovery, '0, '0)),
        .memory_valid_o(head_memory_valid), .memory_ready_i(head_memory_ready), .memory_o(head_memory),
        .memory_cancel_i(!execution_live(head_memory.owner, banks, accepted_recovery_valid, accepted_recovery, '0, '0))
    );
    assign ticket_request_valid = {head_memory_valid, agu_valid};
    assign ticket_request = {head_memory, agu_request};
    assign {head_memory_ready, agu_ready} = ticket_request_ready;
    eisoc_service_tickets u_tickets(
        .clk_i, .rst_ni, .admission_count_i(admission_count), .admission_i(admissions), .banks_i(banks),
        .recovery_fire_i(accepted_recovery_valid), .recovery_i(accepted_recovery), .retired_i(retired_rows),
        .cleanup_valid_i(cleanup_valid), .cleanup_i(cleanup),
        .authorization_valid_i(authorization_valid), .authorization_ready_o(authorization_ready),
        .head_i(head), .block_authorization_i(block_authorization),
        .request_valid_i(ticket_request_valid), .request_ready_o(ticket_request_ready), .request_i(ticket_request),
        .probe_valid_o(memory_probe_valid_o), .probe_o(memory_probe_o), .classification_valid_i,
        .classification_kind_i, .classification_authorization_i, .classification_irrevocable_i,
        .service_valid_o(memory_valid_o), .service_ready_i(memory_ready_i), .service_o(memory_o), .service_cancel_o(memory_cancel_o),
        .accepting_irreversible_o(accepting_irreversible), .irreversible_reserved_o(irreversible_reserved), .response_valid_i(memory_response_valid_i),
        .response_ready_o(memory_response_ready_o), .response_reference_i(memory_response_reference_i), .response_i(memory_response_i),
        .completion_valid_o(ticket_completion_valid), .completion_ready_i(ticket_completion_ready), .completion_o(ticket_completion),
        .irreversible_pending_o(irreversible_pending), .head_fault_safe_o(head_fault_safe)
    );

    assign producer_valid = {ticket_completion_valid, validation_valid, unit_valid};
    always_comb begin
        for (int source = 0; source < COMPLETION_SOURCES; source++) producer_result[source] = '0;
        for (int unit_index = 0; unit_index < INPUT_RECORDS; unit_index++) producer_result[unit_index] = unit_result[unit_index];
        producer_result[INPUT_RECORDS].completion = validation;
        producer_result[INPUT_RECORDS+1] = ticket_completion;
    end
    assign {ticket_completion_ready, validation_ready, unit_ready} = producer_ready;
    eisoc_result_arbiter #(.SOURCES(COMPLETION_SOURCES)) u_results(
        .clk_i, .rst_ni, .valid_i(producer_valid), .ready_o(producer_ready), .result_i(producer_result),
        .valid_o(arbiter_valid), .ready_i(arbiter_ready), .result_o(completion_result), .cancel_o(completion_cancel)
    );
    for (genvar lane = 0; lane < RENAME_WIDTH; lane++) begin : g_completion
        logic retained_or_stale;
        assign completions[lane] = completion_result[lane].completion;
        assign retained_or_stale = effect_capacity[lane]
            || !work_matches(banks[bank_of(int'(completions[lane].work.parent.index))][row_of(int'(completions[lane].work.parent.index))], completions[lane].work);
        assign completion_valid[lane] = arbiter_valid[lane] && retained_or_stale;
        assign arbiter_ready[lane] = completion_ready[lane] && retained_or_stale;
    end
    assign resolution_applied = branch_valid[0] && branch_ready[0]
        && execution_live(branch_result[0].work, banks, accepted_recovery_valid, accepted_recovery, completion_applied, completions);
    eisoc_parent_effects u_effects(
        .clk_i, .rst_ni, .admission_count_i(admission_count), .admission_i(admissions), .banks_i(banks),
        .update_i(completion_result), .update_capacity_o(effect_capacity), .update_applied_i(completion_applied),
        .resolution_applied_i(resolution_applied), .resolution_i(branch_result[0]), .retired_i(retired_rows),
        .cleanup_valid_i(cleanup_valid), .cleanup_i(cleanup), .effects_o(parent_effects), .complete_o(effects_complete)
    );

    assign commit_sync_capacity = synchronization_capacity
        && (synchronization.payload.system_effect.kind != SYSTEM_MRET || clear_lr_ready_i);
    assign clear_lr_valid_o = synchronization_publish && synchronization.payload.system_effect.clear_lr;
    eisoc_commit u_commit(
        .clk_i, .rst_ni, .reset_pc_i, .heads_i(retirement_heads), .parent_effects_i(parent_effects),
        .effect_complete_i(effects_complete), .block_i(block_retirement), .synchronization_capacity_i(commit_sync_capacity),
        .effects_capacity_o(effects_capacity), .final_count_i(retired_count_o), .publication_o(publication),
        .effects_o(published_effects), .retired_rows_o(retired_rows), .synchronization_valid_o(synchronization_valid),
        .synchronization_o(synchronization), .synchronization_publish_o(synchronization_publish),
        .trap_publish_i(trap_publish), .trap_target_i(event_payload.target), .committed_next_pc_o
    );
    eisoc_csr_file u_csrs(
        .clk_i, .rst_ni, .request_i(csr_request), .source_i(head_csr_source), .time_i, .external_pending_i, .timer_pending_i,
        .prepared_o(csr_prepared), .illegal_o(csr_illegal), .retirement_i(publication), .effects_i(published_effects),
        .trap_publish_i(trap_publish), .trap_i(event_payload), .mstatus_o, .mie_o, .mip_o(mip), .mtvec_o, .mepc_o,
        .frm_o, .fflags_o, .cycle_o, .instret_o, .pmpcfg_o, .pmpaddr_o
    );
    eisoc_trap_controller u_traps(
        .clk_i, .rst_ni, .fault_valid_i(fault_valid && head_fault_safe), .head_i(head), .committed_next_pc_i(committed_next_pc_o),
        .mstatus_i(mstatus_o), .mie_i(mie_o), .mip_i(mip), .mtvec_i(mtvec_o), .irreversible_pending_i(irreversible_pending),
        .service_accepting_irreversible_i(accepting_irreversible), .service_boundary_reserved_i(irreversible_reserved), .recovery_active_i(recovery_active),
        .recovery_complete_i(recovery_was_active_q && !recovery_active),
        .synchronization_publish_i(synchronization_publish), .synchronization_i(synchronization),
        .synchronization_capacity_o(synchronization_capacity), .block_retirement_o(block_retirement), .block_authorization_o(block_authorization),
        .recovery_valid_o(architectural_recovery_valid), .recovery_ready_i(architectural_recovery_ready), .recovery_o(architectural_recovery),
        .trap_publish_o(trap_publish), .event_o(event_payload), .event_admitted_o(event_admitted), .event_active_o(event_active)
    );
    eisoc_replay_guard u_replay_guard(
        .clk_i, .rst_ni, .banks_i(banks),
        .blocked_i(event_active || irreversible_pending || architectural_recovery_valid),
        .reconstruction_active_i(recovery_active), .valid_i(replay_valid_i),
        .ready_o(replay_ready_o), .request_i(replay_i), .valid_o(qualified_replay_valid),
        .ready_i(recovery_ready && !architectural_recovery_valid), .request_o(qualified_replay),
        .discarded_o(replay_discarded)
    );
    assign recovery_valid = architectural_recovery_valid || qualified_replay_valid;
    assign recovery = architectural_recovery_valid ? architectural_recovery : qualified_replay;
    assign architectural_recovery_ready = recovery_ready && architectural_recovery_valid;
    always_ff @(posedge clk_i) begin
        if (!rst_ni) recovery_was_active_q <= 1'b0;
        else recovery_was_active_q <= recovery_active;
    end
    initial assert (NUM_BRANCH_UNITS == 1) else $fatal(1, "EX selected branch count unsupported");
endmodule

`default_nettype wire
