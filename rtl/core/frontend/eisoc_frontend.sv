`default_nettype none
module eisoc_frontend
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

     output eisoc_decode_pkg::decode_out_count_t rename_count_o,
     output eisoc_decode_pkg::decoded_bundle_t rename_bundle_o,
     input eisoc_decode_pkg::decode_out_count_t rename_capacity_i,
     output eisoc_decode_pkg::decode_out_count_t rename_transfer_count_o,

     input logic resolution_valid_i,
     output logic resolution_ready_o,
     input eisoc_predictor_pkg::branch_resolution_t resolution_i,
     input logic recovery_valid_i,
     output logic recovery_ready_o,
     input eisoc_frontend_pkg::recovery_t recovery_i,
     output logic restart_valid_o,
     input logic restart_ready_i,
     output eisoc_frontend_pkg::recovery_t restart_o,

     input eisoc_frontend_integration_pkg::retire_count_t retire_offer_count_i,
     input eisoc_frontend_integration_pkg::retire_bundle_t retire_bundle_i,
     output eisoc_frontend_integration_pkg::retire_count_t retire_accept_count_o,
     input eisoc_frontend_integration_pkg::backend_release_count_t backend_cancel_count_i,
     input eisoc_frontend_integration_pkg::backend_release_batch_t backend_cancel_i,

     input logic fence_valid_i,
     output logic fence_ready_o,
     input eisoc_frontend_pkg::recovery_t fence_i,
     output logic fence_done_o,
     output logic cache_sync_valid_o,
     input logic cache_sync_ready_i, cache_sync_done_i,
     output eisoc_frontend_integration_pkg::frontend_status_t status_o,
     output eisoc_predictor_pkg::resolution_verdict_t resolution_verdict_o,
     output logic restart_pending_o);
    import eisoc_types_pkg::*;
    import eisoc_frontend_pkg::*;
    import eisoc_decode_pkg::*;
    import eisoc_fetch_pkg::*;
    import eisoc_predictor_pkg::*;

    btb_lookup_req_t lookup_req;
    btb_lookup_rsp_t lookup_rsp;
    prediction_req_t prediction_req;
    prediction_rsp_t prediction_rsp;
    logic lookup_req_valid, lookup_req_ready, lookup_rsp_valid, lookup_rsp_ready, lookup_cancel;
    logic prediction_req_valid, prediction_req_ready, prediction_rsp_valid, prediction_rsp_ready;
    logic prediction_cancel, predictor_blocked, predictor_wait;
    instr_id_t predictor_wait_id;

    prefix_count_t fetch_count, fetch_accept, decode_offer;
    fetched_bundle_t fetched;
    decode_out_count_t decoded_count;
    decoded_bundle_t decoded;
    decode_cancel_count_t decode_cancel_count;
    decode_cancel_bundle_t decode_cancel;
    decode_correction_t correction;
    logic correction_valid, correction_ready, correction_active;
    instr_id_t correction_instr;

    logic external_fire, decode_recovery_valid, decode_restart_valid;
    recovery_t decode_recovery, restart;
    logic predictor_restart_valid, predictor_restart_pending, predictor_restart_ready;
    logic fetch_restart_ready, sync_active, fence_fire;
    logic fetch_sync_ready, fetch_sync_done, predictor_fence_ready, predictor_fence_done;
    logic cache_visibility, transactions_drained;

    logic owner_valid, owner_ready, train_valid, train_ready, retire_barrier_valid;
    instr_id_t owner_instr, retire_barrier;
    predictor_train_t train;
    ftq_external_count_t release_count;
    ftq_external_releases_t releases;
    fetch_stop_reason_e stop_reason;
    ftq_count_t free_ftq;
    logic wait_valid, release_error, response_rejected;
    instr_id_t wait_instr;

    assign decode_offer = correction_active || sync_active ? '0 : fetch_count;
    assign restart_o = restart;
    assign restart_pending_o = predictor_restart_pending;
    assign rename_bundle_o = decoded;
    assign status_o = '{stop_reason,       wait_valid,  wait_instr,           free_ftq,
                        correction_active, sync_active, transactions_drained, release_error,
                        response_rejected};

    eisoc_fetch_unit u_fetch(.clk_i,
                             .rst_ni,
                             .reset_pc_i,
                             .single_live_i,
                             .access_valid_o,
                             .access_ready_i,
                             .access_pc_o,
                             .executable_i,
                             .cache_valid_o,
                             .cache_ready_i,
                             .cache_o,
                             .response_valid_i,
                             .response_ready_o,
                             .response_i,
                             .response_rejected_o(response_rejected),
                             .lookup_valid_o(lookup_req_valid),
                             .lookup_ready_i(lookup_req_ready),
                             .lookup_o(lookup_req),
                             .lookup_valid_i(lookup_rsp_valid),
                             .lookup_ready_o(lookup_rsp_ready),
                             .lookup_i(lookup_rsp),
                             .lookup_cancel_i(lookup_cancel),
                             .prediction_valid_o(prediction_req_valid),
                             .prediction_ready_i(prediction_req_ready),
                             .prediction_o(prediction_req),
                             .prediction_valid_i(prediction_rsp_valid),
                             .prediction_ready_o(prediction_rsp_ready),
                             .prediction_i(prediction_rsp),
                             .prediction_cancel_i(prediction_cancel),
                             .predictor_blocked_i(predictor_blocked),
                             .decode_count_o(fetch_count),
                             .decode_bundle_o(fetched),
                             .decode_accept_count_i(fetch_accept),
                             .recovery_valid_i(external_fire),
                             .recovery_i,
                             .restart_valid_i(decode_restart_valid),
                             .restart_ready_o(fetch_restart_ready),
                             .restart_i(restart),
                             .release_count_i(release_count),
                             .release_i(releases),
                             .release_error_o(release_error),
                             .sync_valid_i(fence_fire),
                             .sync_ready_o(fetch_sync_ready),
                             .sync_scope_i(fence_i),
                             .cache_visibility_done_i(cache_visibility),
                             .predictor_sync_done_i(predictor_fence_done),
                             .sync_done_o(fetch_sync_done),
                             .stop_reason_o(stop_reason),
                             .wait_valid_o(wait_valid),
                             .wait_instr_o(wait_instr),
                             .free_ftq_o(free_ftq),
                             .transactions_drained_o(transactions_drained),
                             .restart_resolution_wait_i(predictor_wait &&
                                                        predictor_wait_id == restart.boundary));

    eisoc_branch_predictor u_predictor(.clk_i,
                                       .rst_ni,
                                       .lookup_valid_i(lookup_req_valid),
                                       .lookup_ready_o(lookup_req_ready),
                                       .lookup_i(lookup_req),
                                       .lookup_valid_o(lookup_rsp_valid),
                                       .lookup_ready_i(lookup_rsp_ready),
                                       .lookup_o(lookup_rsp),
                                       .lookup_cancel_o(lookup_cancel),
                                       .prediction_valid_i(prediction_req_valid),
                                       .prediction_ready_o(prediction_req_ready),
                                       .prediction_i(prediction_req),
                                       .prediction_valid_o(prediction_rsp_valid),
                                       .prediction_ready_i(prediction_rsp_ready),
                                       .prediction_o(prediction_rsp),
                                       .prediction_cancel_o(prediction_cancel),
                                       .train_valid_i(train_valid),
                                       .train_ready_o(train_ready),
                                       .train_i(train),
                                       .owner_valid_i(owner_valid),
                                       .owner_ready_o(owner_ready),
                                       .owner_instr_i(owner_instr),
                                       .recovery_valid_i(external_fire),
                                       .recovery_i,
                                       .correction_valid_i(correction_valid),
                                       .correction_ready_o(correction_ready),
                                       .correction_i(correction),
                                       .resolution_valid_i,
                                       .resolution_ready_o,
                                       .resolution_i,
                                       .resolution_verdict_o,
                                       .restart_valid_o(predictor_restart_valid),
                                       .restart_pending_o(predictor_restart_pending),
                                       .restart_ready_i(predictor_restart_ready),
                                       .restart_o(restart),
                                       .fence_valid_i(fence_fire),
                                       .fence_ready_o(predictor_fence_ready),
                                       .fence_scope_i(fence_i),
                                       .fence_done_o(predictor_fence_done),
                                       .frontend_blocked_o(predictor_blocked),
                                       .wait_valid_o(predictor_wait),
                                       .wait_instr_o(predictor_wait_id),
                                       .retire_barrier_valid_o(retire_barrier_valid),
                                       .retire_barrier_o(retire_barrier));

    eisoc_decode_unit u_decode(.clk_i,
                               .rst_ni,
                               .fetch_count_i(decode_offer),
                               .fetch_bundle_i(fetched),
                               .fetch_accept_count_o(fetch_accept),
                               .rename_count_o(decoded_count),
                               .rename_bundle_o(decoded),
                               .rename_accept_count_i(rename_transfer_count_o),
                               .recovery_valid_i(decode_recovery_valid),
                               .recovery_i(decode_recovery),
                               .correction_valid_o(correction_valid),
                               .correction_o(correction),
                               .correction_ready_i(correction_ready),
                               .cancel_count_o(decode_cancel_count),
                               .cancel_bundle_o(decode_cancel));

    eisoc_frontend_control u_control(.clk_i,
                                     .rst_ni,
                                     .recovery_valid_i,
                                     .recovery_ready_o,
                                     .recovery_i,
                                     .external_fire_o(external_fire),
                                     .restart_valid_i(predictor_restart_valid),
                                     .restart_pending_i(predictor_restart_pending),
                                     .restart_ready_o(predictor_restart_ready),
                                     .restart_i(restart),
                                     .fetch_restart_ready_i(fetch_restart_ready),
                                     .backend_restart_ready_i(restart_ready_i),
                                     .fetch_restart_valid_o(decode_restart_valid),
                                     .backend_restart_valid_o(restart_valid_o),
                                     .correction_fire_i(correction_valid && correction_ready),
                                     .correction_instr_i(correction.instr_id),
                                     .correction_active_o(correction_active),
                                     .correction_instr_o(correction_instr),
                                     .fence_valid_i,
                                     .fence_ready_o,
                                     .fence_i,
                                     .fetch_sync_ready_i(fetch_sync_ready),
                                     .predictor_fence_ready_i(predictor_fence_ready),
                                     .fence_fire_o(fence_fire),
                                     .fetch_sync_done_i(fetch_sync_done),
                                     .transactions_drained_i(transactions_drained),
                                     .sync_active_o(sync_active),
                                     .fence_done_o,
                                     .cache_sync_valid_o,
                                     .cache_sync_ready_i,
                                     .cache_sync_done_i,
                                     .cache_visibility_o(cache_visibility),
                                     .decode_recovery_valid_o(decode_recovery_valid),
                                     .decode_recovery_o(decode_recovery));

    eisoc_frontend_ownership u_ownership(.clk_i,
                                         .rst_ni,
                                         .hold_rename_i(sync_active),
                                         .hold_retire_i(decode_recovery_valid || sync_active),
                                         .correction_active_i(correction_active),
                                         .correction_instr_i(correction_instr),
                                         .retire_barrier_valid_i(retire_barrier_valid),
                                         .retire_barrier_i(retire_barrier),
                                         .offered_i(decoded_count),
                                         .rename_capacity_i,
                                         .decoded_i(decoded),
                                         .rename_offer_o(rename_count_o),
                                         .rename_transfer_o(rename_transfer_count_o),
                                         .owner_ready_i(owner_ready),
                                         .owner_valid_o(owner_valid),
                                         .owner_instr_o(owner_instr),
                                         .retire_offer_i(retire_offer_count_i),
                                         .retiring_i(retire_bundle_i),
                                         .retire_accept_o(retire_accept_count_o),
                                         .train_ready_i(train_ready),
                                         .train_valid_o(train_valid),
                                         .train_o(train),
                                         .decode_cancel_count_i(decode_cancel_count),
                                         .decode_cancel_i(decode_cancel),
                                         .backend_cancel_count_i,
                                         .backend_cancel_i,
                                         .release_count_o(release_count),
                                         .release_o(releases));
endmodule
`default_nettype wire
