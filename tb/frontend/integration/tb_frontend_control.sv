module tb_frontend_control;
    import eisoc_frontend_pkg::*;
    import eisoc_types_pkg::*;

    logic clk = 0, rst = 0;
    logic recovery_valid = 0, recovery_ready, external_fire;
    recovery_t recovery = '0, restart = '0, fence = '0, decode_scope;
    logic restart_valid = 0, restart_pending = 0, restart_ready;
    logic fetch_ready = 1, backend_ready = 0, fetch_valid, backend_valid;
    logic correction_fire = 0, correction_active;
    instr_id_t correction_id = 0, held_id;
    logic fence_valid = 0, fence_ready, fetch_sync_ready = 1, predictor_ready = 1, fence_fire;
    logic fetch_sync_done = 0, drained = 0, sync_active, fence_done;
    logic cache_valid, cache_ready = 0, cache_done = 0, visibility, decode_recovery;

    always
        #5 clk <= !clk;
    eisoc_frontend_control u_dut(.clk_i(clk),
                                 .rst_ni(rst),
                                 .recovery_valid_i(recovery_valid),
                                 .recovery_ready_o(recovery_ready),
                                 .recovery_i(recovery),
                                 .external_fire_o(external_fire),
                                 .restart_valid_i(restart_valid),
                                 .restart_pending_i(restart_pending),
                                 .restart_i(restart),
                                 .restart_ready_o(restart_ready),
                                 .fetch_restart_ready_i(fetch_ready),
                                 .backend_restart_ready_i(backend_ready),
                                 .fetch_restart_valid_o(fetch_valid),
                                 .backend_restart_valid_o(backend_valid),
                                 .correction_fire_i(correction_fire),
                                 .correction_instr_i(correction_id),
                                 .correction_active_o(correction_active),
                                 .correction_instr_o(held_id),
                                 .fence_valid_i(fence_valid),
                                 .fence_ready_o(fence_ready),
                                 .fence_i(fence),
                                 .fetch_sync_ready_i(fetch_sync_ready),
                                 .predictor_fence_ready_i(predictor_ready),
                                 .fence_fire_o(fence_fire),
                                 .fetch_sync_done_i(fetch_sync_done),
                                 .transactions_drained_i(drained),
                                 .sync_active_o(sync_active),
                                 .fence_done_o(fence_done),
                                 .cache_sync_valid_o(cache_valid),
                                 .cache_sync_ready_i(cache_ready),
                                 .cache_sync_done_i(cache_done),
                                 .cache_visibility_o(visibility),
                                 .decode_recovery_valid_o(decode_recovery),
                                 .decode_recovery_o(decode_scope));

    initial begin
        if ($test$plusargs("TRACE")) begin
            $dumpfile("frontend-control.fst");
            $dumpvars(1, tb_frontend_control);
        end
        @(negedge clk);
        rst = 1;
        restart = '{REC_BRANCH, REC_ARCHITECTURAL, 1'b1, 64'd20, 1'b0, 1'b1, 64'h4000};
        restart_pending = 1;
        restart_valid = 1;
        #1;
        assert (backend_valid && !fetch_valid && !restart_ready && !decode_recovery)
        else
            $fatal(1, "restart applied before backend acknowledgement");
        recovery = '{REC_REPLAY, REC_ARCHITECTURAL, 1'b1, 64'd19, 1'b0, 1'b1, 64'h5000};
        if ($test$plusargs("YOUNGER_RECOVERY"))
            recovery.boundary = 21;
        recovery_valid = 1;
        #1;
        assert (recovery_ready && external_fire && !backend_valid && !fetch_valid &&
                decode_recovery && decode_scope == recovery)
        else
            $fatal(1, "qualified older recovery did not win");
        @(negedge clk);
        recovery_valid = 0;
        restart_valid = 0;
        restart_pending = 0;
        correction_id = 30;
        correction_fire = 1;
        @(negedge clk);
        correction_fire = 0;
        #1;
        assert (correction_active && held_id == 30)
        else
            $fatal(1, "correction barrier lost its owner");
        restart = '{REC_DECODE_CORRECTION, REC_FRONTEND_ONLY, 1'b1, 64'd30, 1'b0, 1'b1, 64'h5000};
        restart_valid = 1;
        restart_pending = 1;
        #1;
        assert (!backend_valid && fetch_valid && restart_ready && decode_recovery &&
                !external_fire && decode_scope == restart)
        else
            $fatal(1, "frontend correction restart was not scoped");
        @(negedge clk);
        assert (!correction_active)
        else
            $fatal(1, "correction barrier survived completion");
        restart_valid = 0;
        restart_pending = 0;
        fence = '{REC_SYNCHRONIZATION, REC_ARCHITECTURAL, 1'b1, 64'd40, 1'b0, 1'b1, 64'h6000};
        fence_valid = 1;
        restart = '{REC_BRANCH, REC_ARCHITECTURAL, 1'b1, 64'd50, 1'b0, 1'b1, 64'h7000};
        restart_valid = 1;
        restart_pending = 1;
        backend_ready = 1;
        predictor_ready = 0;
        #1;
        assert (!fence_ready && !fence_fire && !decode_recovery && !restart_ready && !fetch_valid)
        else
            $fatal(1, "partial FENCE.I admission");
        @(negedge clk);
        predictor_ready = 1;
        #1;
        assert (fence_ready && fence_fire && decode_recovery && decode_scope == fence)
        else
            $fatal(1, "joint fence acceptance failed");
        @(negedge clk);
        fence_valid = 0;
        restart_valid = 0;
        restart_pending = 0;
        recovery_valid = 1;
        #1;
        assert (sync_active && !recovery_ready && !cache_valid && !external_fire)
        else
            $fatal(1, "maintenance did not defer recovery or wait for reads");
        @(negedge clk);
        drained = 1;
        @(negedge clk);
        assert (cache_valid && !fence_done)
        else
            $fatal(1, "cache operation was not retained");
        cache_ready = 1;
        cache_done = 1;
        #1;
        assert (visibility && cache_valid)
        else
            $fatal(1, "same-cycle visibility completion lost");
        @(negedge clk);
        cache_done = 0;
        fetch_sync_done = 1;
        #1;
        assert (fence_done && !cache_valid && !visibility && !external_fire)
        else
            $fatal(1, "synchronization completion");
        @(negedge clk);
        fetch_sync_done = 0;
        #1;
        assert (recovery_ready && external_fire && !sync_active)
        else
            $fatal(1, "deferred recovery did not resume");
        $display("PASS frontend control arbitration and synchronization");
        $finish;
    end
endmodule
