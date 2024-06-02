`default_nettype none
// Actual scalar scheduling and operand delivery; execution/LSU/validation remain external.
module eisoc_core_scheduling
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
(
    input logic clk_i,
    input logic rst_ni,
    input dispatch_credits_t credits_i,
    output rename_count_t admission_count_o,
    output dispatch_admissions_t admission_o,
    input logic[RENAME_WIDTH-1:0] completion_valid_i,
    input rob_completions_t completion_i,
    output logic[RENAME_WIDTH-1:0] completion_ready_o,
    output logic[RENAME_WIDTH-1:0] completion_applied_o,
    output logic[INPUT_RECORDS-1:0] execution_valid_o,
    output logic[INPUT_RECORDS-1:0] execution_cancel_o,
    input logic[INPUT_RECORDS-1:0] execution_ready_i,
    output execution_inputs_t execution_o,
    output issue_entries_t issue_entries_o,
    output input_states_t input_states_o,
    output logic[RENAME_WIDTH-1:0] write_accept_o,
    output rob_completions_t write_o,
    input logic branch_valid_i,
    input rob_resolution_t branch_i,
    output logic branch_ready_o,
    input logic recovery_valid_i,
    input logic recovery_capacity_i,
    input backend_recovery_t recovery_i,
    output logic recovery_ready_o,
    input logic ordered_service_enable_i,
    output rob_head_bundle_t retirement_heads_o,
    output logic accepted_recovery_valid_o,
    output recovery_t accepted_recovery_o,
    input retire_count_t effects_capacity_i,
    output retire_count_t retired_count_o,
    output logic authorization_valid_o,
    input logic authorization_ready_i,
    output rob_entry_t head_service_o,
    output logic fault_valid_o,
    output logic cleanup_valid_o,
    output rob_cleanup_t cleanup_o,
    input logic cleanup_ready_i,
    output rob_banks_t banks_o,
    output rob_count_t occupancy_o,
    output rob_count_t live_count_o,
    output staging_count_t staging_count_o,
    output scalar_maps_t rat_o,
    output scalar_maps_t rrat_o,
    output scalar_owners_t owners_o,
    output rename_checkpoints_t checkpoints_o,
    output logic recovery_active_o,
    output logic protocol_error_o,
    output logic exhaustion_o,
    input pc_t reset_pc_i,
    input logic single_live_i,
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
    input logic cache_sync_ready_i,cache_sync_done_i,
    output frontend_status_t frontend_status_o
);
    decode_out_count_t transfer_count;
    decoded_bundle_t decoded;
    decode_out_count_t capacity;
    logic resolution_valid;
    branch_resolution_t resolution;
    logic resolution_ready;
    resolution_verdict_t verdict;
    logic recovery_valid;
    recovery_t recovery;
    logic recovery_ready;
    logic restart_valid,restart_pending;
    recovery_t restart;
    logic restart_ready;
    retire_count_t retire_offer;
    retire_bundle_t retire;
    retire_count_t retire_accept;
    logic fence_valid;
    recovery_t fence;
    logic fence_ready;
    logic fence_done;
    backend_release_count_t cancel_count;
    backend_release_batch_t cancel;
    dispatch_credits_t scheduling_credits,actual_credits;
    logic scheduling_recovery_fire;
    recovery_t scheduling_recovery;
    logic[RENAME_WIDTH-1:0] execution_owned,backend_completion_valid,backend_completion_ready;
    logic branch_owned,backend_branch_ready;
    logic[INPUT_RECORDS-1:0] unused_grants;
    execution_inputs_t unused_grant_records;
    always_comb begin
        actual_credits=credits_i;
        actual_credits.int_iq=scheduling_credits.int_iq;
        actual_credits.fp_iq=scheduling_credits.fp_iq;
        actual_credits.mem_iq=scheduling_credits.mem_iq;
        actual_credits.system_service=1;
        actual_credits.vector_service=0; // Native vector ownership is explicitly deferred.
        backend_completion_valid=completion_valid_i;
        completion_ready_o=backend_completion_ready;
        for(int c=0;c<RENAME_WIDTH;c++)if((completion_i[c].execution_done || completion_i[c].result_valid) && !execution_owned[c])begin
            backend_completion_valid[c]=0;completion_ready_o[c]=rst_ni;
        end
    end
    assign branch_ready_o=branch_owned ? backend_branch_ready:rst_ni;
    eisoc_issue_scheduler u_scheduling(.clk_i,.rst_ni,.admission_count_i(admission_count_o),.admission_i(admission_o),
        .credits_o(scheduling_credits),.banks_i(banks_o),.owners_i(owners_o),
        .recovery_fire_i(scheduling_recovery_fire),.recovery_active_i(recovery_active_o),.recovery_i(scheduling_recovery),
        .completion_applied_i(completion_applied_o),.write_accept_i(write_accept_o),.completion_i,.write_i(write_o),.head_i(head_service_o),
        .execution_valid_o,.execution_cancel_o,.execution_ready_i,.execution_o,.execution_owned_o(execution_owned),.completion_probe_i(completion_i),
        .branch_probe_i(branch_i.work),.branch_owned_o(branch_owned),.entries_o(issue_entries_o),.states_o(input_states_o),
        .grant_o(unused_grants),.grants_o(unused_grant_records));
    /* verilator lint_off UNUSEDSIGNAL */
    logic unused_scheduling;
    assign unused_scheduling=^{unused_grants,unused_grant_records,scheduling_credits};
    /* verilator lint_on UNUSEDSIGNAL */
    assign accepted_recovery_valid_o=scheduling_recovery_fire;
    assign accepted_recovery_o=scheduling_recovery;
    eisoc_backend_allocation u_backend(
        .ordered_service_enable_i,.retirement_heads_o,
        .scheduling_recovery_fire_o(scheduling_recovery_fire),.scheduling_recovery_o(scheduling_recovery),
        .clk_i,
        .rst_ni,
        .transfer_count_i(transfer_count),
        .transfer_i(decoded),
        .capacity_o(capacity),
        .credits_i(actual_credits),
        .admission_count_o,
        .admission_o,
        .completion_valid_i(backend_completion_valid),
        .completion_i,
        .completion_ready_o(backend_completion_ready),
        .completion_applied_o,
        .write_capacity_i('1),
        .write_accept_o,
        .write_o,
        .branch_valid_i(branch_valid_i && branch_owned),
        .branch_i,
        .branch_ready_o(backend_branch_ready),
        .frontend_resolution_valid_o(resolution_valid),
        .frontend_resolution_o(resolution),
        .frontend_resolution_ready_i(resolution_ready),
        .frontend_verdict_i(verdict),
        .recovery_valid_i,
        .recovery_capacity_i,
        .recovery_i,
        .recovery_ready_o,
        .frontend_recovery_valid_o(recovery_valid),
        .frontend_recovery_o(recovery),
        .frontend_recovery_ready_i(recovery_ready),
        .frontend_restart_valid_i(restart_valid),
        .frontend_restart_pending_i(restart_pending),
        .frontend_restart_i(restart),
        .frontend_restart_ready_o(restart_ready),
        .effects_capacity_i,
        .retire_offer_o(retire_offer),
        .retire_o(retire),
        .retire_accept_i(retire_accept),
        .retired_count_o,
        .authorization_valid_o,
        .authorization_ready_i,
        .head_service_o,
        .fault_valid_o,
        .cleanup_valid_o,
        .cleanup_o,
        .cleanup_ready_i,
        .frontend_fence_valid_o(fence_valid),
        .frontend_fence_o(fence),
        .frontend_fence_ready_i(fence_ready),
        .frontend_fence_done_i(fence_done),
        .cancel_count_o(cancel_count),
        .cancel_o(cancel),
        .banks_o,
        .occupancy_o,
        .live_count_o,
        .staging_count_o,
        .rat_o,
        .rrat_o,
        .owners_o,
        .checkpoints_o,
        .recovery_active_o,
        .protocol_error_o,
        .exhaustion_o
    );
    decode_out_count_t unused_frontend_offer;
    eisoc_frontend u_frontend(
        .clk_i,.rst_ni,.reset_pc_i,.single_live_i,
        .access_valid_o,.access_ready_i,.access_pc_o,.executable_i,
        .cache_valid_o,.cache_ready_i,.cache_o,.response_valid_i,.response_ready_o,.response_i,
        .rename_count_o(unused_frontend_offer),.rename_bundle_o(decoded),.rename_capacity_i(capacity),.rename_transfer_count_o(transfer_count),
        .resolution_valid_i(resolution_valid),.resolution_ready_o(resolution_ready),.resolution_i(resolution),.resolution_verdict_o(verdict),
        .recovery_valid_i(recovery_valid),.recovery_ready_o(recovery_ready),.recovery_i(recovery),
        .restart_pending_o(restart_pending),.restart_valid_o(restart_valid),.restart_ready_i(restart_ready),.restart_o(restart),
        .retire_offer_count_i(retire_offer),.retire_bundle_i(retire),.retire_accept_count_o(retire_accept),
        .backend_cancel_count_i(cancel_count),.backend_cancel_i(cancel),
        .fence_valid_i(fence_valid),.fence_ready_o(fence_ready),.fence_i(fence),.fence_done_o(fence_done),
        .cache_sync_valid_o,.cache_sync_ready_i,.cache_sync_done_i,.status_o(frontend_status_o)
    );
endmodule
`default_nettype wire
