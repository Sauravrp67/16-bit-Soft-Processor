module tb_frontend_ownership;
    import eisoc_config_pkg::*;
    import eisoc_types_pkg::*;
    import eisoc_frontend_pkg::*;
    import eisoc_decode_pkg::*;
    import eisoc_fetch_pkg::*;
    import eisoc_predictor_pkg::*;
    import eisoc_frontend_integration_pkg::*;

    logic clk = 0, rst = 0;
    logic hold_rename = 0, hold_retire = 0, correction_active = 0;
    logic barrier_valid = 0, owner_ready = 0, owner_valid, train_ready = 0, train_valid;
    instr_id_t correction_id = 0, barrier = 0, owner_id;
    decode_out_count_t offered = 0, capacity = 0, rename_offer, transfer;
    decoded_bundle_t decoded = '0;
    retire_count_t retire_offer = 0, retire_accept;
    retire_bundle_t retiring = '0;
    predictor_train_t train;
    decode_cancel_count_t decode_count = 0;
    decode_cancel_bundle_t decode_cancel = '0;
    backend_release_count_t backend_count = 0;
    backend_release_batch_t backend_cancel;
    ftq_external_count_t release_count;
    ftq_external_releases_t released;

    always
        #5 clk <= !clk;

    eisoc_frontend_ownership u_dut(.clk_i(clk),
                                   .rst_ni(rst),
                                   .hold_rename_i(hold_rename),
                                   .hold_retire_i(hold_retire),
                                   .correction_active_i(correction_active),
                                   .correction_instr_i(correction_id),
                                   .retire_barrier_valid_i(barrier_valid),
                                   .retire_barrier_i(barrier),
                                   .offered_i(offered),
                                   .rename_capacity_i(capacity),
                                   .decoded_i(decoded),
                                   .rename_offer_o(rename_offer),
                                   .rename_transfer_o(transfer),
                                   .owner_ready_i(owner_ready),
                                   .owner_valid_o(owner_valid),
                                   .owner_instr_o(owner_id),
                                   .retire_offer_i(retire_offer),
                                   .retiring_i(retiring),
                                   .retire_accept_o(retire_accept),
                                   .train_ready_i(train_ready),
                                   .train_valid_o(train_valid),
                                   .train_o(train),
                                   .decode_cancel_count_i(decode_count),
                                   .decode_cancel_i(decode_cancel),
                                   .backend_cancel_count_i(backend_count),
                                   .backend_cancel_i(backend_cancel),
                                   .release_count_o(release_count),
                                   .release_o(released));

    initial begin
        for (int i = 0; i < BACKEND_RELEASE_CAPACITY; i++)
            backend_cancel[i] = '0;
        if ($test$plusargs("TRACE")) begin
            $dumpfile("frontend-ownership.fst");
            $dumpvars(1, tb_frontend_ownership);
        end
        @(negedge clk);
        rst = 1;
        offered = decode_out_count_t'(RENAME_WIDTH);
        capacity = offered;
        for (int i = 0; i < RENAME_WIDTH; i++)
            decoded[i].fetched.instr_id = 64'd100 + 64'(i);

        decoded[1].fetched.prediction.ras_action = RAS_PUSH;
        if (RENAME_WIDTH > 2)
            decoded[RENAME_WIDTH - 1].fetched.prediction.ras_action = RAS_POP;
        #1;
        assert (rename_offer == offered && transfer == 1 && !owner_valid)
        else
            $fatal(1, "ordinary rename prefix must drain ahead of stalled notification");
        owner_ready = 1;
        #1;
        assert (int'(transfer) == (RENAME_WIDTH == 2 ? 2 : RENAME_WIDTH - 1) && owner_valid &&
                owner_id == 101)
        else
            $fatal(1, "rename crossed second RAS ownership");
        decoded[0].fetched.prediction.resolution_required = 1;
        #1;
        assert (transfer == 1 && owner_valid && owner_id == 100)
        else
            $fatal(1, "rename crossed second RAS ownership");
        correction_id = 101;
        correction_active = 1;
        #1;
        assert (rename_offer == 1 && transfer == 1)
        else
            $fatal(1, "correcting instruction escaped before repair");
        hold_rename = 1;
        correction_active = 0;
        offered = 0;

        retire_offer = retire_count_t'(COMMIT_WIDTH);
        for (int i = 0; i < COMMIT_WIDTH; i++) begin
            retiring[i].reference = '{'{ftq_idx_t'(i), 64'd17}, 64'd200 + 64'(i)};
            retiring[i].training.instr_id = 64'd200 + 64'(i);
            retiring[i].training.pc = 64'd4096 + 64'(4 * i);
            retiring[i].training.cf_type = CF_CONDITIONAL;
        end
        retiring[1].training_required = 1;
        if (COMMIT_WIDTH > 2)
            retiring[COMMIT_WIDTH - 1].training_required = 1;
        #1;
        assert (retire_accept == 1 && !train_valid && train == retiring[1].training)
        else
            $fatal(1, "training backpressure lost older retirement");
        train_ready = 1;
        #1;
        assert (int'(retire_accept) == (COMMIT_WIDTH == 2 ? 2 : COMMIT_WIDTH - 1) && train_valid &&
                train == retiring[1].training)
        else
            $fatal(1, "multiple training records accepted");
        barrier_valid = 1;
        barrier = 201;
        #1;
        assert (retire_accept == 1 && !train_valid)
        else
            $fatal(1, "retirement crossed pending recovery boundary");
        barrier = 200;
        #1;
        assert (retire_accept == 0)
        else
            $fatal(1, "ordinary recovery owner retired");
        barrier_valid = 0;
        hold_retire = 1;
        #1;
        assert (retire_accept == 0)
        else
            $fatal(1, "retirement crossed maintenance barrier");
        hold_retire = 0;
        for (int i = 0; i < COMMIT_WIDTH; i++)
            retiring[i].training_required = 0;

        decode_count = decode_cancel_count_t'(DECODE_BUFFER_ENTRIES);
        backend_count = backend_release_count_t'(BACKEND_RELEASE_CAPACITY);
        for (int i = 0; i < DECODE_BUFFER_ENTRIES; i++) begin
            decode_cancel[i].ftq_ref = '{ftq_idx_t'(i), 64'd44};
            decode_cancel[i].instr_id = 64'd300 + 64'(i);
        end
        for (int i = 0; i < BACKEND_RELEASE_CAPACITY; i++)
            backend_cancel[i] = '{'{ftq_idx_t'(i), 64'd65}, 64'd1000 + 64'(i)};
        #1;
        assert (int'(release_count) == FTQ_EXTERNAL_RELEASES)
        else
            $fatal(1, "release batch was truncated");
        for (int i = 0; i < DECODE_BUFFER_ENTRIES; i++)
            assert (released[i] ==
                    ftq_release_t'({decode_cancel[i].ftq_ref, decode_cancel[i].instr_id}))
            else
                $fatal(1, "decoder cancellation release missing");
        for (int i = 0; i < BACKEND_RELEASE_CAPACITY; i++)
            assert (released[i + DECODE_BUFFER_ENTRIES] == backend_cancel[i])
            else
                $fatal(1, "backend cancellation release missing");
        for (int i = 0; i < COMMIT_WIDTH; i++)
            assert (released[i + DECODE_BUFFER_ENTRIES + BACKEND_RELEASE_CAPACITY] ==
                    retiring[i].reference)
            else
                $fatal(1, "retirement release missing");
        @(negedge clk);
        $display("PASS frontend ownership prefixes and maximum release batch");
        $finish;
    end
endmodule
