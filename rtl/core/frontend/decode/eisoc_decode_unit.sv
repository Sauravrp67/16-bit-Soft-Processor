`default_nettype none

module eisoc_decode_unit
    (input logic clk_i, rst_ni,
     input eisoc_frontend_pkg::prefix_count_t fetch_count_i,
     input eisoc_frontend_pkg::fetched_bundle_t fetch_bundle_i,
     output eisoc_frontend_pkg::prefix_count_t fetch_accept_count_o,
     output eisoc_decode_pkg::decode_out_count_t rename_count_o,
     output eisoc_decode_pkg::decoded_bundle_t rename_bundle_o,
     input eisoc_decode_pkg::decode_out_count_t rename_accept_count_i,
     input logic recovery_valid_i,
     input eisoc_frontend_pkg::recovery_t recovery_i,
     output logic correction_valid_o,
     output eisoc_decode_pkg::decode_correction_t correction_o,
     input logic correction_ready_i,
     output eisoc_decode_pkg::decode_cancel_count_t cancel_count_o,
     output eisoc_decode_pkg::decode_cancel_bundle_t cancel_bundle_o);

    import eisoc_config_pkg::*;
    import eisoc_frontend_pkg::*;
    import eisoc_decode_pkg::*;

    decode_input_bundle_t lanes;
    logic [DECODE_WIDTH - 1 : 0] candidate_valid;
    decode_correction_t [DECODE_WIDTH - 1 : 0] candidates;
    logic pending_q;
    decode_correction_t correction_q;
    prefix_count_t admitted_offer;
    integer first_candidate;

    for (genvar k = 0; k < DECODE_WIDTH; k++) begin : gen_lanes
        eisoc_decode_lane u_lane(fetch_bundle_i[k],
                                 lanes[k],
                                 candidate_valid[k],
                                 candidates[k]);
    end

    // Include the correction owner, but hold its younger instructions upstream.
    always_comb begin
        first_candidate = DECODE_WIDTH;
        admitted_offer = fetch_count_i;
        for (int k = DECODE_WIDTH - 1; k >= 0; k--)
            if (k < int'(fetch_count_i) && candidate_valid[k])
                first_candidate = k;
        if (first_candidate < int'(fetch_count_i))
            admitted_offer = prefix_count_t'(first_candidate + 1);
        if (pending_q)
            admitted_offer = '0;
    end

    assign correction_valid_o = rst_ni && !recovery_valid_i && pending_q;
    assign correction_o = correction_q;
    eisoc_decode_buffer u_buffer(.clk_i,
                                 .rst_ni,
                                 .in_count_i(admitted_offer),
                                 .in_bundle_i(lanes),
                                 .in_accept_count_o(fetch_accept_count_o),
                                 .out_count_o(rename_count_o),
                                 .out_bundle_o(rename_bundle_o),
                                 .out_accept_count_i(rename_accept_count_i),
                                 .recovery_valid_i,
                                 .recovery_i,
                                 .correction_pending_i(pending_q),
                                 .correction_accept_i(correction_valid_o && correction_ready_i),
                                 .correction_i(correction_q),
                                 .cancel_count_o,
                                 .cancel_bundle_o);

    // Latch only an admitted correction. A stalled fetch candidate owns nothing yet.
    always_ff @(posedge clk_i) begin
        if (!rst_ni) begin
            pending_q <= 1'b0;
            correction_q <= '0;
        end else if (recovery_valid_i) begin
            if (pending_q && recovery_kills_instr(
                                 recovery_i.scope, recovery_i.boundary_valid, recovery_i.boundary,
                                 recovery_i.boundary_inclusive, correction_q.instr_id, 1'b1))
                pending_q <= 1'b0;
        end else if (pending_q) begin
            if (correction_ready_i)
                pending_q <= 1'b0;
        end else if (first_candidate < int'(fetch_accept_count_o)) begin
            pending_q <= 1'b1;
            correction_q <= candidates[first_candidate];
        end
    end

    // synthesis translate_off
    assert property (@(posedge clk_i) disable iff(!rst_ni || recovery_valid_i) correction_valid_o &&
                     !correction_ready_i |=> correction_valid_o && $stable(correction_o));

    // synthesis translate_on
endmodule
`default_nettype wire
