`default_nettype none
module eisoc_frontend_ownership
    (input logic clk_i, rst_ni,
     input logic hold_rename_i, hold_retire_i,
     input logic correction_active_i,
     input eisoc_types_pkg::instr_id_t correction_instr_i,
     input logic retire_barrier_valid_i,
     input eisoc_types_pkg::instr_id_t retire_barrier_i,

     input eisoc_decode_pkg::decode_out_count_t offered_i, rename_capacity_i,
     input eisoc_decode_pkg::decoded_bundle_t decoded_i,
     output eisoc_decode_pkg::decode_out_count_t rename_offer_o, rename_transfer_o,
     input logic owner_ready_i,
     output logic owner_valid_o,
     output eisoc_types_pkg::instr_id_t owner_instr_o,

     input eisoc_frontend_integration_pkg::retire_count_t retire_offer_i,
     input eisoc_frontend_integration_pkg::retire_bundle_t retiring_i,
     output eisoc_frontend_integration_pkg::retire_count_t retire_accept_o,
     input logic train_ready_i,
     output logic train_valid_o,
     output eisoc_predictor_pkg::predictor_train_t train_o,

     input eisoc_decode_pkg::decode_cancel_count_t decode_cancel_count_i,
     input eisoc_decode_pkg::decode_cancel_bundle_t decode_cancel_i,
     input eisoc_frontend_integration_pkg::backend_release_count_t backend_cancel_count_i,
     input eisoc_frontend_integration_pkg::backend_release_batch_t backend_cancel_i,
     output eisoc_fetch_pkg::ftq_external_count_t release_count_o,
     output eisoc_fetch_pkg::ftq_external_releases_t release_o);
    import eisoc_config_pkg::*;
    import eisoc_types_pkg::*;
    import eisoc_frontend_pkg::*;
    import eisoc_decode_pkg::*;
    import eisoc_fetch_pkg::*;
    import eisoc_frontend_integration_pkg::*;

    function automatic logic needs_owner
        (input prediction_t unused_prediction);
        return unused_prediction.ras_action != RAS_NONE || unused_prediction.resolution_required ||
                   unused_prediction.indirect_wait;
    endfunction

    always_comb begin
        rename_offer_o = '0;
        for (int i = 0; i < RENAME_WIDTH; i++)
            if (rst_ni && !hold_rename_i && i < int'(offered_i) &&
                (!correction_active_i || decoded_i[i].fetched.instr_id < correction_instr_i))
                rename_offer_o = decode_out_count_t'(i + 1);
    end

    always_comb begin
        rename_transfer_o = '0;
        owner_valid_o = 0;
        owner_instr_o = '0;
        for (int i = 0; i < RENAME_WIDTH; i++) begin
            if (i == int'(rename_transfer_o) && i < int'(rename_offer_o) &&
                i < int'(rename_capacity_i)) begin
                if (!needs_owner(decoded_i[i].fetched.prediction))
                    rename_transfer_o = decode_out_count_t'(i + 1);
                else if (owner_ready_i && !owner_valid_o) begin
                    owner_valid_o = 1;
                    owner_instr_o = decoded_i[i].fetched.instr_id;
                    rename_transfer_o = decode_out_count_t'(i + 1);
                end
            end
        end
    end

    int train_lane, eligible;

    // Select the training payload independently of predictor readiness.
    always_comb begin
        eligible = 0;
        train_lane = -1;
        train_o = '0;
        for (int i = 0; i < COMMIT_WIDTH; i++) begin
            if (rst_ni && !hold_retire_i && i == eligible && i < int'(retire_offer_i) &&
                (!retire_barrier_valid_i || retiring_i[i].reference.instr_id < retire_barrier_i) &&
                (train_lane < 0 || !retiring_i[i].training_required)) begin
                eligible++;
                if (retiring_i[i].training_required) begin
                    train_lane = i;
                    train_o = retiring_i[i].training;
                end
            end
        end
    end

    assign train_valid_o = train_lane >= 0 && train_ready_i;
    assign retire_accept_o =
               retire_count_t'(train_lane >= 0 && !train_ready_i ? train_lane : eligible);

    always_comb begin
        int offset;
        for (int i = 0; i < FTQ_EXTERNAL_RELEASES; i++)
            release_o[i] = '0;
        offset = 0;
        for (int i = 0; i < DECODE_BUFFER_ENTRIES; i++)
            if (i < int'(decode_cancel_count_i)) begin
                release_o[offset] = '{decode_cancel_i[i].ftq_ref, decode_cancel_i[i].instr_id};
                offset++;
            end
        for (int i = 0; i < BACKEND_RELEASE_CAPACITY; i++)
            if (i < int'(backend_cancel_count_i)) begin
                release_o[offset] = backend_cancel_i[i];
                offset++;
            end
        for (int i = 0; i < COMMIT_WIDTH; i++)
            if (i < int'(retire_accept_o)) begin
                release_o[offset] = retiring_i[i].reference;
                offset++;
            end
        release_count_o = ftq_external_count_t'(offset);
    end

    // synthesis translate_off
    always_ff @(posedge clk_i)
        if (rst_ni) begin
            assert (int'(rename_capacity_i) <= RENAME_WIDTH &&
                    int'(retire_offer_i) <= COMMIT_WIDTH &&
                    int'(backend_cancel_count_i) <= BACKEND_RELEASE_CAPACITY &&
                    int'(decode_cancel_count_i) <= DECODE_BUFFER_ENTRIES)
            else
                $fatal(1, "frontend prefix or release capacity");
            for (int i = 0; i < int'(retire_offer_i); i++) begin
                if (i > 0)
                    assert (retiring_i[i - 1].reference.instr_id < retiring_i[i].reference.instr_id)
                    else
                        $fatal(1, "retirement order");
                if (retiring_i[i].training_required)
                    assert (retiring_i[i].training.instr_id == retiring_i[i].reference.instr_id &&
                            retiring_i[i].training.cf_type != CF_NONE)
                    else
                        $fatal(1, "retirement training identity");
            end
            for (int i = 0; i < int'(release_count_o); i++) begin
                for (int j = 0; j < i; j++)
                    assert (release_o[i].instr_id != release_o[j].instr_id)
                    else
                        $fatal(1, "duplicate frontend release");
                for (int j = 0; j < int'(rename_transfer_o); j++)
                    assert (release_o[i].instr_id != decoded_i[j].fetched.instr_id)
                    else
                        $fatal(1, "rename transfer released its FTQ reference");
            end
        end
    // synthesis translate_on
endmodule
`default_nettype wire
