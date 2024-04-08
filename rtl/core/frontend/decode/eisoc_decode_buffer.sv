`default_nettype none

module eisoc_decode_buffer
    (input logic clk_i, rst_ni,
     input eisoc_frontend_pkg::prefix_count_t in_count_i,
     input eisoc_decode_pkg::decode_input_bundle_t in_bundle_i,
     output eisoc_frontend_pkg::prefix_count_t in_accept_count_o,
     output eisoc_decode_pkg::decode_out_count_t out_count_o,
     output eisoc_decode_pkg::decoded_bundle_t out_bundle_o,
     input eisoc_decode_pkg::decode_out_count_t out_accept_count_i,
     input logic recovery_valid_i,
     input eisoc_frontend_pkg::recovery_t recovery_i,
     input logic correction_pending_i, correction_accept_i,
     input eisoc_decode_pkg::decode_correction_t correction_i,
     output eisoc_decode_pkg::decode_cancel_count_t cancel_count_o,
     output eisoc_decode_pkg::decode_cancel_bundle_t cancel_bundle_o);

    import eisoc_config_pkg::*;
    import eisoc_frontend_pkg::*;
    import eisoc_decode_pkg::*;

    decoded_instr_t [DECODE_BUFFER_ENTRIES - 1 : 0] records_q, records_d;
    decode_cancel_count_t count_q, count_d;
    logic unused_control;

    assign unused_control = ^{
      recovery_i, correction_i
    };
    integer retained, offered, accepted, space_available;

    // Offer is independent of consumer acceptance, preventing an interface loop.
    always_comb begin
        out_count_o = '0;
        out_bundle_o = '0;
        offered = 0;
        if (rst_ni && !recovery_valid_i) begin
            for (int k = 0; k < RENAME_WIDTH; k++) begin
                if (k < int'(count_q) && (!correction_pending_i || records_q[k].fetched.instr_id <
                                                                       correction_i.instr_id)) begin
                    out_bundle_o[k] = records_q[k];
                    offered++;
                end
            end
            out_count_o = decode_out_count_t'(offered);
        end
    end

    always_comb begin
        records_d = '0;
        count_d = count_q;
        cancel_count_o = '0;
        cancel_bundle_o = '0;
        in_accept_count_o = '0;
        retained = 0;
        accepted = 0;
        space_available = 0;
        if (!rst_ni) begin
            count_d = '0;
        end else if (recovery_valid_i) begin
            for (int k = 0; k < DECODE_BUFFER_ENTRIES; k++) begin
                if (k < int'(count_q)) begin
                    if (recovery_kills_instr(recovery_i.scope, recovery_i.boundary_valid,
                                             recovery_i.boundary, recovery_i.boundary_inclusive,
                                             records_q[k].fetched.instr_id, 1'b1)) begin
                        cancel_bundle_o[cancel_count_o] = records_q[k].fetched;
                        cancel_count_o = cancel_count_o + 1'b1;
                    end else begin
                        records_d[retained] = records_q[k];
                        retained++;
                    end
                end
            end
            count_d = decode_cancel_count_t'(retained);
        end else begin
            for (int k = 0; k < DECODE_BUFFER_ENTRIES; k++) begin
                if (k < int'(count_q) && k >= int'(out_accept_count_i)) begin
                    records_d[retained] = records_q[k];
                    if (correction_accept_i &&
                        records_q[k].fetched.instr_id == correction_i.instr_id) begin
                        records_d[retained].fetched.prediction = '0;
                        records_d[retained].fetched.prediction.valid = 1'b1;
                        records_d[retained].fetched.prediction.cf_type =
                            correction_i.authoritative_cf;
                        records_d[retained].fetched.prediction.ras_action =
                            correction_i.authoritative_ras;
                        records_d[retained].fetched.prediction.resolution_required =
                            correction_i.require_backend_resolution;
                        records_d[retained].fetched.prediction.indirect_wait =
                            correction_i.require_backend_resolution &&
                            correction_i.authoritative_cf == CF_INDIRECT_JUMP;
                    end
                    retained++;
                end
            end
            space_available = DECODE_BUFFER_ENTRIES - retained;
            if (!correction_pending_i) begin
                accepted = int'(in_count_i) < space_available ? int'(in_count_i) : space_available;
                for (int k = 0; k < DECODE_WIDTH; k++)
                    if (k < accepted)
                        records_d[retained + k] = in_bundle_i[k];
            end
            in_accept_count_o = prefix_count_t'(accepted);
            count_d = decode_cancel_count_t'(retained + accepted);
        end
    end

    always_ff @(posedge clk_i) begin
        if (!rst_ni)
            count_q <= '0;
        else begin
            count_q <= count_d;
            records_q <= records_d;
        end
    end

    // Reset is coordinated invalidation; normal recovery explicitly releases owners.

    // synthesis translate_off
    always_ff @(posedge clk_i)
        if (rst_ni) begin
            assert (int'(count_q) <= DECODE_BUFFER_ENTRIES)
            else
                $fatal(1, "decode occupancy");
            assert (out_accept_count_i <= out_count_o)
            else
                $fatal(1, "rename prefix");
            assert (int'(in_count_i) <= DECODE_WIDTH)
            else
                $fatal(1, "input prefix");
            if (recovery_valid_i)
                assert (in_accept_count_o == 0 && out_count_o == 0)
                else
                    $fatal(1, "recovery transfers");
        end

    // synthesis translate_on
endmodule
`default_nettype wire
