`default_nettype none

module eisoc_decode_lane
    (input eisoc_frontend_pkg::fetched_instr_t fetched_i,
     output eisoc_decode_pkg::decoded_instr_t decoded_o,
     output logic correction_valid_o,
     output eisoc_decode_pkg::decode_correction_t correction_o);

    import eisoc_types_pkg::*;
    import eisoc_isa_pkg::*;
    import eisoc_frontend_pkg::*;
    import eisoc_opcode_pkg::*;
    import eisoc_decode_pkg::*;

    logic [31 : 0] expanded, canonical;
    logic compressed, legal, hint, available;
    family_result_t family;
    xlen_t immediate;
    control_flow_e cf;
    ras_action_e ras;
    eisoc_rvc_decompress u_rvc(fetched_i.raw[15 : 0],
                               expanded,
                               compressed,
                               legal,
                               hint);

    assign canonical = fetched_i.length == ILEN_16 ? expanded : fetched_i.raw;
    eisoc_instruction_decoder u_decoder(canonical,
                                        family);
    eisoc_imm_gen u_imm(canonical,
                        family.instruction.immediate_kind,
                        immediate);

    always_comb begin
        available = (fetched_i.length == ILEN_16 && fetched_i.raw_byte_valid[1 : 0] == 2'b11 &&
                     compressed && legal) ||
                    (fetched_i.length == ILEN_32 && fetched_i.raw_byte_valid == 4'b1111 &&
                     fetched_i.raw[1 : 0] == 2'b11 && fetched_i.raw[4 : 2] != 3'b111);
        decoded_o = family.instruction;
        decoded_o.fetched = fetched_i;
        decoded_o.immediate = immediate;
        if (fetched_i.fault.valid || !available || !family.matched ||
            family.instruction.opcode == OP_ECALL || family.instruction.opcode == OP_EBREAK) begin
            decoded_o = '0;
            decoded_o.fetched = fetched_i;
            decoded_o.disposition = DISP_EXCEPTION;
            decoded_o.exception.valid = 1'b1;
            decoded_o.exception.cause =
                fetched_i.fault.valid ? fetched_i.fault.cause
                : (available && family.matched && family.instruction.opcode == OP_ECALL)  ? 64'd11
                : (available && family.matched && family.instruction.opcode == OP_EBREAK) ? 64'd3
                                                                                          : 64'd2;
            decoded_o.exception.raw_valid = |fetched_i.raw_byte_valid;
            decoded_o.exception.raw = fetched_i.raw;
            decoded_o.exception.fault_addr_valid =
                fetched_i.fault.valid && fetched_i.fault.fault_addr_valid;
            decoded_o.exception.fault_addr = fetched_i.fault.fault_addr;
        end else if (fetched_i.length == ILEN_16 && hint) begin
            decoded_o = '0;
            decoded_o.fetched = fetched_i;
            decoded_o.opcode = OP_HINT;
            decoded_o.disposition = DISP_HINT;
        end
        cf = CF_NONE;
        if (decoded_o.disposition == DISP_EXEC) begin
            if (decoded_o.opcode == OP_JAL)
                cf = CF_DIRECT_JUMP;
            else if (decoded_o.opcode == OP_JALR)
                cf = CF_INDIRECT_JUMP;
            else if (decoded_o.fu_class == FU_BRANCH)
                cf = CF_CONDITIONAL;
        end
        ras = classify_ras(cf, canonical[11 : 7], canonical[19 : 15]);
        correction_o = '0;
        correction_o.instr_id = fetched_i.instr_id;
        correction_o.stream_id = fetched_i.stream_id;
        correction_o.pc = fetched_i.pc;
        correction_o.ftq_ref = fetched_i.ftq_ref;
        correction_o.authoritative_cf = cf;
        correction_o.authoritative_ras = ras;
        correction_o.exception_only = decoded_o.disposition == DISP_EXCEPTION;
        correction_o.cancel_indirect_wait = fetched_i.prediction.indirect_wait;
        correction_o.rebuild_ras = fetched_i.prediction.ras_action != ras;
        correction_o.restart_valid = cf == CF_NONE && decoded_o.disposition != DISP_EXCEPTION &&
                                     instr_length_supported(fetched_i.length);
        correction_o.restart_pc = fetched_i.pc + 64'(instr_length_bytes(fetched_i.length));
        correction_o.require_backend_resolution = cf != CF_NONE;
        correction_valid_o =
            (fetched_i.prediction.valid &&
             (fetched_i.prediction.cf_type != cf || fetched_i.prediction.ras_action != ras)) ||
            (!fetched_i.prediction.valid && cf != CF_NONE) ||
            (fetched_i.prediction.indirect_wait && cf != CF_INDIRECT_JUMP) ||
            (!fetched_i.prediction.valid && fetched_i.prediction.ras_action != RAS_NONE);
    end
endmodule
`default_nettype wire
