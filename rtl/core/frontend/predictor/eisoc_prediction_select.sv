`default_nettype none
module eisoc_prediction_select
    (input eisoc_predictor_pkg::prediction_req_t request_i,
     input eisoc_predictor_pkg::branch_predecode_t predecode_i,
     input logic bht_taken_i,
     input logic ras_valid_i,
     input eisoc_types_pkg::pc_t ras_target_i,
     output eisoc_frontend_pkg::prediction_t prediction_o);
    import eisoc_config_pkg::*;
    import eisoc_types_pkg::*;
    import eisoc_isa_pkg::*;
    import eisoc_frontend_pkg::*;
    import eisoc_predictor_pkg::*;
    logic candidate_valid, unused_fields;
    pc_t block_pc;
    assign unused_fields = ^{
      request_i, predecode_i
    };
    function automatic logic usable
        (input pc_t target);
        return target < (64'd1 << PADDR_WIDTH) && !target[0];
    endfunction
    assign block_pc = request_i.instruction.pc & ~(64'(FETCH_BYTES) - 1);
    assign candidate_valid =
               request_i.lookup.candidate.hit && request_i.lookup.candidate.entry.valid &&
               request_i.lookup.request.request_id == request_i.origin_request_id &&
               request_i.lookup.request.ftq_ref == request_i.instruction.ftq_ref &&
               request_i.lookup.request.stream_id == request_i.instruction.stream_id &&
               (request_i.lookup.request.pc & ~(64'(FETCH_BYTES) - 1)) == block_pc &&
               request_i.lookup.candidate.block_pc == block_pc &&
               request_i.lookup.candidate.entry.branch_offset ==
                   FETCH_OFFSET_W'(request_i.instruction.pc) &&
               request_i.lookup.candidate.entry.length == request_i.instruction.length &&
               request_i.lookup.candidate.entry.cf_type == predecode_i.cf_type &&
               usable(request_i.lookup.candidate.entry.target);
    always_comb begin
        prediction_o = '0;
        if (predecode_i.valid && !request_i.instruction.fault.valid) begin
            prediction_o.valid = 1;
            prediction_o.cf_type = predecode_i.cf_type;
            prediction_o.ras_action = predecode_i.ras_action;
            prediction_o.direction_valid = 1;
            prediction_o.predicted_taken = predecode_i.cf_type != CF_NONE &&
                                           (predecode_i.cf_type != CF_CONDITIONAL || bht_taken_i);
            prediction_o.target_valid = 1;
            prediction_o.predicted_target =
                request_i.instruction.pc + 64'(instr_length_bytes(request_i.instruction.length));
            case (predecode_i.cf_type)
                CF_CONDITIONAL, CF_DIRECT_JUMP: begin
                    prediction_o.predicted_target =
                        request_i.instruction.pc + predecode_i.immediate;
                    prediction_o.target_source = TARGET_DIRECT;
                end
                CF_INDIRECT_JUMP: begin
                    prediction_o.target_valid = 0;
                    prediction_o.predicted_target = '0;
                    if ((predecode_i.ras_action inside {RAS_POP, RAS_POP_PUSH}) && ras_valid_i &&
                        usable(ras_target_i)) begin
                        prediction_o.target_valid = 1;
                        prediction_o.predicted_target = ras_target_i;
                        prediction_o.target_source = TARGET_RAS;
                    end else if (candidate_valid) begin
                        prediction_o.target_valid = 1;
                        prediction_o.predicted_target = request_i.lookup.candidate.entry.target;
                        prediction_o.target_source = TARGET_BTB;
                    end
                    prediction_o.indirect_wait = !prediction_o.target_valid;
                    prediction_o.resolution_required = !prediction_o.target_valid;
                end
                default:
                    ;
            endcase
        end
    end
endmodule
`default_nettype wire
