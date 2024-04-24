`default_nettype none
module eisoc_frontend_control
    (input logic clk_i, rst_ni,
     input logic recovery_valid_i,
     output logic recovery_ready_o,
     input eisoc_frontend_pkg::recovery_t recovery_i,
     output logic external_fire_o,

     input logic restart_valid_i, restart_pending_i,
     output logic restart_ready_o,
     input eisoc_frontend_pkg::recovery_t restart_i,
     input logic fetch_restart_ready_i, backend_restart_ready_i,
     output logic fetch_restart_valid_o, backend_restart_valid_o,

     input logic correction_fire_i,
     input eisoc_types_pkg::instr_id_t correction_instr_i,
     output logic correction_active_o,
     output eisoc_types_pkg::instr_id_t correction_instr_o,

     input logic fence_valid_i,
     output logic fence_ready_o,
     input eisoc_frontend_pkg::recovery_t fence_i,
     input logic fetch_sync_ready_i, predictor_fence_ready_i,
     output logic fence_fire_o,
     input logic fetch_sync_done_i, transactions_drained_i,
     output logic sync_active_o, fence_done_o,
     output logic cache_sync_valid_o,
     input logic cache_sync_ready_i, cache_sync_done_i,
     output logic cache_visibility_o,

     output logic decode_recovery_valid_o,
     output eisoc_frontend_pkg::recovery_t decode_recovery_o);
    import eisoc_frontend_pkg::*;
    import eisoc_types_pkg::*;

    logic correction_q, sync_q, cache_issued_q, cache_done_q;
    instr_id_t correction_id_q;
    logic restart_fire, architectural, cache_fire, kills_correction;
    logic fence_supersedes_restart;

    assign recovery_ready_o = rst_ni && !sync_q;
    assign external_fire_o = recovery_valid_i && recovery_ready_o;
    assign architectural = restart_i.scope == REC_ARCHITECTURAL;
    assign fence_supersedes_restart = fence_valid_i && restart_pending_i && architectural
        && recovery_kills_instr(fence_i.scope, fence_i.boundary_valid, fence_i.boundary,
            fence_i.boundary_inclusive, restart_i.boundary, 1'b0);
    assign backend_restart_valid_o = rst_ni && !external_fire_o && !sync_q && !fence_supersedes_restart && restart_valid_i &&
                                     architectural && fetch_restart_ready_i;
    assign fetch_restart_valid_o = rst_ni && !external_fire_o && !sync_q && !fence_supersedes_restart && restart_valid_i &&
                                   (!architectural || backend_restart_ready_i);
    assign restart_ready_o = rst_ni && !external_fire_o && !sync_q && !fence_supersedes_restart && fetch_restart_ready_i &&
                             (!architectural || backend_restart_ready_i);
    assign restart_fire = restart_valid_i && restart_ready_o;

    assign fence_ready_o = rst_ni && !sync_q && !external_fire_o && (!restart_pending_i || fence_supersedes_restart) &&
                           !correction_q && fetch_sync_ready_i && predictor_fence_ready_i;
    assign fence_fire_o = fence_valid_i && fence_ready_o;
    assign decode_recovery_valid_o = external_fire_o || restart_fire || fence_fire_o;
    assign decode_recovery_o = external_fire_o ? recovery_i : restart_fire ? restart_i : fence_i;

    assign correction_active_o = correction_q;
    assign correction_instr_o = correction_id_q;
    assign kills_correction = external_fire_o &&
                              recovery_kills_instr(
                                  recovery_i.scope, recovery_i.boundary_valid, recovery_i.boundary,
                                  recovery_i.boundary_inclusive, correction_id_q, 1'b1);

    assign sync_active_o = sync_q;
    assign cache_sync_valid_o = rst_ni && sync_q && transactions_drained_i && !cache_issued_q;
    assign cache_fire = cache_sync_valid_o && cache_sync_ready_i;
    assign cache_visibility_o = rst_ni && sync_q && !cache_done_q && cache_sync_done_i &&
                                (cache_issued_q || cache_fire);
    assign fence_done_o = rst_ni && sync_q && fetch_sync_done_i;

    always_ff @(posedge clk_i) begin
        if (!rst_ni) begin
            correction_q <= 0;
            correction_id_q <= '0;
            sync_q <= 0;
            cache_issued_q <= 0;
            cache_done_q <= 0;
        end else begin
            if (kills_correction || (restart_fire && restart_i.cause == REC_DECODE_CORRECTION))
                correction_q <= 0;
            else if (correction_fire_i) begin
                correction_q <= 1;
                correction_id_q <= correction_instr_i;
            end

            if (fence_fire_o)
                sync_q <= 1;
            else if (fence_done_o)
                sync_q <= 0;

            if (fence_fire_o || fence_done_o) begin
                cache_issued_q <= 0;
                cache_done_q <= 0;
            end else begin
                if (cache_fire)
                    cache_issued_q <= 1;
                if (cache_visibility_o)
                    cache_done_q <= 1;
            end
        end
    end

    // synthesis translate_off
    always_ff @(posedge clk_i)
        if (rst_ni) begin
            if (external_fire_o && restart_pending_i && architectural)
                assert (restart_i.boundary_valid &&
                        recovery_kills_instr(recovery_i.scope, recovery_i.boundary_valid,
                                             recovery_i.boundary, recovery_i.boundary_inclusive,
                                             restart_i.boundary, 1'b0))
                else
                    $fatal(1, "external recovery does not supersede architectural restart");
            if (restart_fire && restart_i.cause == REC_DECODE_CORRECTION)
                assert (correction_q && restart_i.boundary_valid &&
                        restart_i.boundary == correction_id_q && !architectural)
                else
                    $fatal(1, "correction completion identity");
            if (correction_fire_i)
                assert (!correction_q && !decode_recovery_valid_o && !sync_q)
                else
                    $fatal(1, "conflicting frontend correction admission");
            if (fence_fire_o)
                assert (fence_i.cause == REC_SYNCHRONIZATION && fence_i.redirect_valid &&
                        fence_i.boundary_valid && !fence_i.boundary_inclusive)
                else
                    $fatal(1, "FENCE.I must preserve its published owner");
            if (cache_sync_done_i)
                assert (cache_visibility_o)
                else
                    $fatal(1, "cache visibility completion without pending request");
            if (fence_done_o)
                assert (cache_done_q && transactions_drained_i)
                else
                    $fatal(1, "synchronization completed before cache visibility");
        end
    // synthesis translate_on
endmodule
`default_nettype wire
