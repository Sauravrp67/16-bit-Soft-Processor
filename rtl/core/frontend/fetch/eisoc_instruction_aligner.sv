`default_nettype none
module eisoc_instruction_aligner
    (input logic clk_i, rst_ni,
     input logic recovery_valid_i,
     input eisoc_frontend_pkg::recovery_t recovery_i,
     input logic discard_suffix_i, stop_i,
     input logic block_valid_i,
     input eisoc_fetch_pkg::fetch_ordered_block_t block_i,
     output logic block_done_o,
     output logic candidate_valid_o,
     input logic candidate_ready_i,
     output eisoc_fetch_pkg::fetch_candidate_t candidate_o,
     output logic [eisoc_config_pkg::FTQ_ENTRIES - 1 : 0] owner_mask_o,
     output eisoc_fetch_pkg::fetch_carry_t carry_o);
    import eisoc_config_pkg::*;
    import eisoc_types_pkg::*;
    import eisoc_isa_pkg::*;
    import eisoc_frontend_pkg::*;
    import eisoc_predictor_pkg::*;
    import eisoc_fetch_pkg::*;
    logic unused_recovery;
    assign unused_recovery = ^recovery_i;
    fetch_candidate_t candidate_q, assembled;
    fetch_carry_t carry_q;
    instr_id_t next_id_q;
    logic pending_q, active_q, end_q;
    int cursor_q, cursor, consumed;
    logic make_candidate, make_carry, first_fault, second_fault;
    logic [15 : 0] first, second;
    pc_t current_pc;
    instr_len_e length;

    assign candidate_o = candidate_q;
    assign candidate_valid_o = rst_ni && !recovery_valid_i && pending_q;
    assign carry_o = carry_q;
    always_comb begin
        owner_mask_o = '0;
        if (carry_q.valid)
            owner_mask_o[carry_q.origin_ftq.index] = 1;
        if (pending_q)
            owner_mask_o[candidate_q.instruction.ftq_ref.index] = 1;
        cursor =
            active_q ? cursor_q : int'((block_i.origin.pc & (pc_t'(FETCH_BYTES) - 64'd1)) >> 1);
        if (carry_q.valid)
            cursor = 0;
        first = 0;
        second = 0;
        first_fault = 0;
        second_fault = 0;
        current_pc = block_base(block_i.origin.pc) + pc_t'(2 * cursor);
        if (block_i.misaligned)
            current_pc = block_i.origin.pc;
        if (cursor < FETCH_PARCELS) begin
            first = block_i.response.data[16 * cursor +: 16];
            first_fault =
                block_i.response.access_fault[cursor] || !block_i.response.data_valid[cursor];
        end
        if (cursor + 1 < FETCH_PARCELS) begin
            second = block_i.response.data[16 * (cursor + 1) +: 16];
            second_fault = block_i.response.access_fault[cursor + 1] ||
                           !block_i.response.data_valid[cursor + 1];
        end
        length = first[1 : 0] != 2'b11    ? ILEN_16
                 : first[4 : 2] != 3'b111 ? ILEN_32
                                          : ILEN_UNSUPPORTED;
        consumed = 1;
        assembled = '0;
        assembled.origin_request_id = block_i.origin.request_id;
        assembled.origin_lookup = block_i.lookup;
        assembled.instruction.instr_id = next_id_q;
        assembled.instruction.stream_id = block_i.origin.stream_id;
        assembled.instruction.ftq_ref = block_i.origin.ftq_ref;
        assembled.instruction.pc = current_pc;
        assembled.instruction.length = length;
        assembled.instruction.raw = {16'd0, first};
        assembled.instruction.raw_byte_valid = 4'b0011;
        if (carry_q.valid) begin
            assembled.origin_request_id = carry_q.origin_request_id;
            assembled.origin_lookup = carry_q.origin_lookup;
            assembled.instruction.stream_id = carry_q.stream_id;
            assembled.instruction.ftq_ref = carry_q.origin_ftq;
            assembled.instruction.pc = carry_q.original_pc;
            assembled.instruction.length = ILEN_32;
            assembled.instruction.raw = {first, carry_q.lower_halfword};
            assembled.instruction.raw_byte_valid = 4'b1111;
            if (first_fault) begin
                assembled.instruction.raw = {16'd0, carry_q.lower_halfword};
                assembled.instruction.raw_byte_valid = 4'b0011;
                assembled.instruction.fault = '{1'b1, 64'd1, 1'b1, carry_q.expected_next_pc};
            end
        end else if (first_fault) begin
            assembled.instruction.raw = 0;
            assembled.instruction.raw_byte_valid = 0;
            assembled.instruction.length = ILEN_UNKNOWN;
            assembled.instruction.fault =
                '{1'b1, block_i.misaligned ? 64'd0 : 64'd1, 1'b1, current_pc};
        end else if (length == ILEN_32 && cursor + 1 < FETCH_PARCELS) begin
            consumed = 2;
            if (second_fault)
                assembled.instruction.fault = '{1'b1, 64'd1, 1'b1, current_pc + 64'd2};
            else begin
                assembled.instruction.raw = {second, first};
                assembled.instruction.raw_byte_valid = 4'b1111;
            end
        end
        make_carry = rst_ni && !stop_i && !recovery_valid_i && !discard_suffix_i && !pending_q &&
                     block_valid_i && !carry_q.valid && !first_fault && length == ILEN_32 &&
                     cursor == FETCH_PARCELS - 1;
        make_candidate = rst_ni && !stop_i && !recovery_valid_i && !discard_suffix_i &&
                         !pending_q && block_valid_i && !make_carry &&
                         identity_can_advance(next_id_q);
        block_done_o = !recovery_valid_i && !discard_suffix_i &&
                       (make_carry || (candidate_valid_o && candidate_ready_i && end_q));
    end
    always_ff @(posedge clk_i) begin
        if (!rst_ni) begin
            pending_q <= 0;
            active_q <= 0;
            end_q <= 0;
            cursor_q <= 0;
            carry_q <= '0;
            candidate_q <= '0;
            next_id_q <= 0;
        end else if (recovery_valid_i) begin
            active_q <= 0;
            cursor_q <= 0;
            carry_q.valid <= 0;
            end_q <= 0;
            if (pending_q)
                assert (recovery_kills_instr(recovery_i.scope, recovery_i.boundary_valid,
                                             recovery_i.boundary, recovery_i.boundary_inclusive,
                                             candidate_q.instruction.instr_id, 1'b1))
                else
                    $fatal(1, "recovery preserves unpublished candidate");
            pending_q <= 0;
        end else begin
            if (candidate_valid_o && candidate_ready_i) begin
                pending_q <= 0;
                if (end_q) begin
                    active_q <= 0;
                    cursor_q <= 0;
                end
            end
            if (make_carry) begin
                carry_q <= '{1'b1,
                             first,
                             current_pc,
                             current_pc + 64'd2,
                             block_i.origin.stream_id,
                             block_i.origin.ftq_ref,
                             block_i.origin.request_id,
                             block_i.lookup};
                active_q <= 0;
                cursor_q <= 0;
            end
            if (!stop_i && !discard_suffix_i && !pending_q && block_valid_i && !make_carry)
                assert (identity_can_advance(next_id_q))
                else
                    $fatal(1, "instruction identity exhausted");
            if (make_candidate) begin
                assert (identity_can_advance(next_id_q))
                else
                    $fatal(1, "instruction identity exhausted");
                if (carry_q.valid) begin
                    assert (block_i.origin.pc == carry_q.expected_next_pc &&
                            block_i.origin.stream_id == carry_q.stream_id &&
                            block_i.response.request_id == block_i.origin.request_id)
                    else
                        $fatal(1, "incompatible continuation");
                end
                candidate_q <= assembled;
                pending_q <= 1;
                next_id_q <= identity_successor(next_id_q);
                carry_q.valid <= 0;
                active_q <= 1;
                cursor_q <= cursor + consumed;
                end_q <= cursor + consumed == FETCH_PARCELS;
            end
            if (discard_suffix_i) begin
                active_q <= 0;
                cursor_q <= 0;
                carry_q.valid <= 0;
                end_q <= 0;
            end
        end
    end
    assert property (@(posedge clk_i) disable iff(!rst_ni) candidate_valid_o &&
                         !candidate_ready_i |=> recovery_valid_i ||
                     (candidate_valid_o && $stable(candidate_o)));
endmodule
`default_nettype wire
