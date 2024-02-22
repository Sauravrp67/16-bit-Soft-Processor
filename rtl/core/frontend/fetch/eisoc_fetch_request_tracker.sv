`default_nettype none
module eisoc_fetch_request_tracker
    (input logic clk_i, rst_ni, cancel_i,
     input logic admit_valid_i,
     input eisoc_predictor_pkg::btb_lookup_req_t admit_i,
     output logic [eisoc_config_pkg::FTQ_ENTRIES - 1 : 0] owner_mask_o,
     output logic empty_o,
     input eisoc_types_pkg::pc_t continuation_pc_i,
     input eisoc_types_pkg::stream_id_t continuation_stream_i,
     output logic continuation_present_o,
     output eisoc_fetch_pkg::ftq_count_t live_count_o,
     output logic lookup_valid_o,
     input logic lookup_ready_i,
     output eisoc_predictor_pkg::btb_lookup_req_t lookup_o,
     input logic lookup_valid_i, lookup_cancel_i,
     output logic lookup_ready_o,
     input eisoc_predictor_pkg::btb_lookup_rsp_t lookup_i,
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
     output logic response_rejected_o,
     output logic block_valid_o,
     output eisoc_fetch_pkg::fetch_ordered_block_t block_o,
     input logic block_done_i);
    import eisoc_config_pkg::*;
    import eisoc_types_pkg::*;
    import eisoc_frontend_pkg::*;
    import eisoc_predictor_pkg::*;
    import eisoc_fetch_pkg::*;
    fetch_tracking_entry_t [FTQ_ENTRIES - 1 : 0] entries_q, entries_d;
    int lookup_slot, access_slot, issue_slot, oldest_slot, live_count;
    int response_slot, lookup_response_slot;
    fetch_parcel_mask_t permitted, local_fault, unused_applicable;
    logic unused_address_valid, misaligned;
    logic response_match, lookup_match;
    logic [63 : 0] accepted_q, completed_q;
    int outstanding;
    fetch_req_id_t last_admitted_q;
    logic admitted_q;
    eisoc_fetch_access u_access(access_pc_o,
                                executable_i,
                                unused_applicable,
                                permitted,
                                local_fault,
                                unused_address_valid,
                                misaligned);
    always_comb begin
        lookup_slot = -1;
        access_slot = -1;
        issue_slot = -1;
        oldest_slot = -1;
        live_count = 0;
        outstanding = 0;
        owner_mask_o = '0;
        continuation_present_o = 0;
        for (int i = 0; i < FTQ_ENTRIES; i++) begin
            owner_mask_o[i] = entries_q[i].valid;
            if (entries_q[i].valid && entries_q[i].state == TRACK_IN_FLIGHT)
                outstanding++;
            if (entries_q[i].valid && !entries_q[i].stale) begin
                live_count++;
                if (block_base(entries_q[i].origin.pc) == block_base(continuation_pc_i) &&
                    entries_q[i].origin.stream_id == continuation_stream_i)
                    continuation_present_o = 1;
                if (oldest_slot == -1 ||
                    entries_q[i].origin.request_id < entries_q[oldest_slot].origin.request_id)
                    oldest_slot = i;
                if (entries_q[i].state == TRACK_LOOKUP && !entries_q[i].lookup_pending &&
                    (lookup_slot == -1 ||
                     entries_q[i].origin.request_id < entries_q[lookup_slot].origin.request_id))
                    lookup_slot = i;
                if (entries_q[i].state == TRACK_ACCESS &&
                    (access_slot == -1 ||
                     entries_q[i].origin.request_id < entries_q[access_slot].origin.request_id))
                    access_slot = i;
                if (entries_q[i].state == TRACK_ISSUE &&
                    (issue_slot == -1 ||
                     entries_q[i].origin.request_id < entries_q[issue_slot].origin.request_id))
                    issue_slot = i;
            end
        end
        live_count_o = ftq_count_t'(live_count);
        empty_o = owner_mask_o == 0;
        lookup_valid_o = rst_ni && !cancel_i && lookup_slot >= 0;
        lookup_o = lookup_slot >= 0 ? entries_q[lookup_slot].origin : '0;
        access_valid_o = rst_ni && !cancel_i && access_slot >= 0;
        access_pc_o = access_slot >= 0 ? entries_q[access_slot].origin.pc : '0;
        cache_valid_o = rst_ni && !cancel_i && issue_slot >= 0;
        cache_o = '0;
        if (issue_slot >= 0) begin
            cache_o.request_id = entries_q[issue_slot].origin.request_id;
            cache_o.block_addr = paddr_t'(block_base(entries_q[issue_slot].origin.pc));
            cache_o.requested_parcels = entries_q[issue_slot].requested;
        end
        block_valid_o = rst_ni && !cancel_i && oldest_slot >= 0 &&
                        entries_q[oldest_slot].state == TRACK_RESPONSE;
        block_o = '0;
        if (oldest_slot >= 0) begin
            block_o.origin = entries_q[oldest_slot].origin;
            block_o.lookup = entries_q[oldest_slot].lookup;
            block_o.response = entries_q[oldest_slot].response;
            block_o.misaligned = entries_q[oldest_slot].misaligned;
        end
    end
    assign lookup_ready_o = rst_ni;
    assign response_ready_o = rst_ni;
    always_comb begin
        entries_d = entries_q;
        response_slot = -1;
        lookup_response_slot = -1;
        response_match = 0;
        lookup_match = 0;
        for (int i = 0; i < FTQ_ENTRIES; i++) begin
            if (entries_q[i].valid &&
                (entries_q[i].state == TRACK_IN_FLIGHT ||
                 (cache_valid_o && cache_ready_i && issue_slot == i)) &&
                entries_q[i].origin.request_id == response_i.request_id)
                response_slot = i;
            if (entries_q[i].valid && entries_q[i].lookup_pending &&
                entries_q[i].origin == lookup_i.request)
                lookup_response_slot = i;
        end
        response_rejected_o = response_valid_i && response_slot < 0;
        if (response_valid_i && response_ready_o && response_slot >= 0) begin
            response_match = 1;
            entries_d[response_slot].state = TRACK_RESPONSE;
            entries_d[response_slot].response.data = response_i.data;
            entries_d[response_slot].response.data_valid =
                response_i.data_valid & entries_q[response_slot].requested;
            entries_d[response_slot].response.access_fault |=
                response_i.access_fault & entries_q[response_slot].requested;
            if (entries_q[response_slot].stale)
                entries_d[response_slot].valid = 0;
        end
        if ((lookup_valid_i || lookup_cancel_i) && lookup_response_slot >= 0) begin
            lookup_match = 1;
            entries_d[lookup_response_slot].lookup_pending = 0;
            if (entries_q[lookup_response_slot].stale)
                entries_d[lookup_response_slot].valid = 0;
            else if (!lookup_cancel_i) begin
                entries_d[lookup_response_slot].lookup = lookup_i;
                entries_d[lookup_response_slot].state = TRACK_ACCESS;
            end
        end
        if (cancel_i) begin
            for (int i = 0; i < FTQ_ENTRIES; i++) begin
                entries_d[i].stale = 1;
                if (entries_d[i].state != TRACK_IN_FLIGHT && !entries_d[i].lookup_pending)
                    entries_d[i].valid = 0;
            end
        end else begin
            if (lookup_valid_o && lookup_ready_i)
                entries_d[lookup_slot].lookup_pending = 1;
            if (access_valid_o && access_ready_i) begin
                entries_d[access_slot].requested = permitted;
                entries_d[access_slot].response.access_fault = local_fault;
                entries_d[access_slot].misaligned = misaligned;
                entries_d[access_slot].state = permitted == 0 ? TRACK_RESPONSE : TRACK_ISSUE;
            end
            if (cache_valid_o && cache_ready_i && !(response_match && response_slot == issue_slot))
                entries_d[issue_slot].state = TRACK_IN_FLIGHT;
            if (block_valid_o && block_done_i)
                entries_d[oldest_slot].valid = 0;
            if (admit_valid_i) begin
                entries_d[admit_i.ftq_ref.index] = '0;
                entries_d[admit_i.ftq_ref.index].valid = 1;
                entries_d[admit_i.ftq_ref.index].state = TRACK_LOOKUP;
                entries_d[admit_i.ftq_ref.index].origin = admit_i;
                entries_d[admit_i.ftq_ref.index].response.request_id = admit_i.request_id;
            end
        end
    end
    always_ff @(posedge clk_i) begin
        if (!rst_ni) begin
            for (int i = 0; i < FTQ_ENTRIES; i++)
                entries_q[i] <= '0;
            admitted_q <= 0;
            last_admitted_q <= 0;
            accepted_q <= 0;
            completed_q <= 0;
        end else begin
            entries_q <= entries_d;
            accepted_q <= accepted_q + 64'(cache_valid_o && cache_ready_i);
            completed_q <= completed_q + 64'(response_valid_i && response_match);
            assert (accepted_q == completed_q + 64'(outstanding))
            else
                $fatal(1, "request conservation");
            if (admit_valid_i) begin
                assert (!admitted_q || admit_i.request_id > last_admitted_q)
                else
                    $fatal(1, "request ID order");
                last_admitted_q <= admit_i.request_id;
                admitted_q <= 1;
                for (int i = 0; i < FTQ_ENTRIES; i++)
                    assert (!entries_q[i].valid || entries_q[i].stale ||
                            entries_q[i].origin.stream_id != admit_i.stream_id ||
                            block_base(entries_q[i].origin.pc) != block_base(admit_i.pc))
                    else
                        $fatal(1, "duplicate live block admission");
            end
            if (admit_valid_i)
                assert (!entries_q[admit_i.ftq_ref.index].valid && !cancel_i)
                else
                    $fatal(1, "tracking slot reused while owned");
            if (response_valid_i && response_match) begin
                assert ((response_i.data_valid & response_i.access_fault) == 0)
                else
                    $fatal(1, "ambiguous parcel response");
                assert (((response_i.data_valid | response_i.access_fault) &
                         entries_q[response_slot].requested) == entries_q[response_slot].requested)
                else
                    $fatal(1, "incomplete terminal response");
            end
            if (lookup_cancel_i || lookup_valid_i)
                assert (lookup_match)
                else
                    $fatal(1, "unowned predictor response");
        end
    end
    assert property (@(posedge clk_i) disable iff(!rst_ni) cache_valid_o &&
                         !cache_ready_i |=> cancel_i ||
                     !rst_ni || (cache_valid_o && $stable(cache_o)));
endmodule
`default_nettype wire
