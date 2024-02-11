`default_nettype none

module tb_types;
    import eisoc_config_pkg::*;
    import eisoc_types_pkg::*;
    import eisoc_isa_pkg::*;
    import eisoc_frontend_pkg::*;
    timeunit 1ns;
    timeprecision 1ps;
    fetched_instr_t original, restored;
    logic [$bits(fetched_instr_t) - 1 : 0] packed_record;
    arch_operand_t operand;
    ftq_ref_t old_ref, new_ref;
    fetched_bundle_t bundle;
    recovery_t recovery;
    instr_disposition_e disposition;
    exec_class_e execution_class;
    int exhaustion_domain;
    logic [63 : 0] successor;
    initial begin

        // Each production allocator uses this same checked helper, in its own domain.
        if ($value$plusargs("EXHAUST=%d", exhaustion_domain)) begin
            case (exhaustion_domain)
                0:
                    successor = identity_successor(fetch_req_id_t'('1));
                1:
                    successor = identity_successor(stream_id_t'('1));
                2:
                    successor = identity_successor(instr_id_t'('1));
                3:
                    successor = identity_successor(generation_t'('1));
                default:
                    $fatal(1, "invalid exhaustion test domain");
            endcase
            $fatal(1, "exhaustion failed to terminate: %h", successor);
        end
        assert ($bits(fetch_req_id_t) == 64 && $bits(instr_id_t) == 64 &&
                $bits(stream_id_t) == 64 && $bits(generation_t) == 64)
        else
            $fatal(1, "identity widths");
        assert (!identity_can_advance('1) && identity_can_advance(64'd0) &&
                identity_successor(64'd41) == 64'd42 &&
                identity_successor(64'hffff_ffff_ffff_fffe) == 64'hffff_ffff_ffff_ffff)
        else
            $fatal(1, "identity boundaries");
        assert ($bits(arch_operand_t) == 8 && $bits(raw_instr_t) == 32 &&
                $bits(arch_reg_idx_t) == 5)
        else
            $fatal(1, "operand/raw widths");
        assert ($bits(prediction_t) == 76 && $bits(fetch_fault_t) == XLEN + 66 &&
                $bits(ftq_ref_t) == 64 + index_width(FTQ_ENTRIES))
        else
            $fatal(1, "record widths");
        assert ($bits(fetched_instr_t) == 500 + index_width(FTQ_ENTRIES))
        else
            $fatal(1, "fetched width");
        assert ($bits(prefix_count_t) == count_width(DECODE_WIDTH))
        else
            $fatal(1, "prefix width");
        for (int i = 0; i < 4; i++) begin
            assert (instr_length_supported(instr_len_e'(i)) == (i == 1 || i == 2))
            else
                $fatal(1, "length validity");
            assert (instr_length_bytes(instr_len_e'(i)) == (i == 1 ? 3'd2 : i == 2 ? 3'd4 : 3'd0))
            else
                $fatal(1, "unknown/unsupported length advanced PC");
        end
        for (int i = 0; i < 4; i++) begin
            operand = '{valid: 1'b1, reg_class: reg_class_e'(i), index: 5'd0};
            assert (operand.valid && int'(operand.reg_class) == i && operand.index == 0)
            else
                $fatal(1, "register class retention including f0/v0");
            disposition = instr_disposition_e'(i);
            assert (int'(disposition) == i)
            else
                $fatal(1, "disposition enum");
        end
        for (int i = 0; i < 6; i++) begin
            execution_class = exec_class_e'(i);
            assert (int'(execution_class) == i)
            else
                $fatal(1, "execution class enum");
        end

        // Walk every packed bit, then inspect named fields independently.
        for (int i = 0; i < $bits(fetched_instr_t); i++) begin
            packed_record = '0;
            packed_record[i] = 1'b1;
            restored = fetched_instr_t'(packed_record);
            assert (restored == packed_record)
            else
                $fatal(1, "packed round-trip bit %0d", i);
        end
        original = '0;
        original.instr_id = 64'hfedc_ba98_7654_3210;
        original.stream_id = 64'h1122_3344_5566_7788;
        original.pc = 64'h8000_003e;
        original.raw = 32'h89ab_cdef;
        original.raw_byte_valid = 4'b0011;
        original.length = ILEN_32; // Split continuation fault: only first parcel exists.
        original.ftq_ref = '{index: ftq_idx_t'(FTQ_ENTRIES - 1), generation: 64'd9};
        original.prediction = '{
            valid: 1'b1,
            cf_type: CF_INDIRECT_JUMP,
            direction_valid: 1'b1,
            predicted_taken: 1'b1,
            target_valid: 1'b0,
            predicted_target: 64'h8877_6655_4433_2211,
            target_source: TARGET_NONE,
            indirect_wait: 1'b1,
            resolution_required: 1'b1,
            ras_action: RAS_POP_PUSH
        };
        original.fault =
            '{valid: 1'b1, cause: xlen_t'(1), fault_addr_valid: 1'b1, fault_addr: 64'h8000_0040};
        packed_record = original;
        restored = fetched_instr_t'(packed_record);
        assert (restored == original && restored.pc != restored.fault.fault_addr &&
                restored.raw_byte_valid == 4'b0011 && restored.prediction.indirect_wait)
        else
            $fatal(1, "split fault/prediction retention");
        old_ref = original.ftq_ref;
        new_ref = old_ref;
        new_ref.generation = identity_successor(old_ref.generation);
        assert (new_ref.index == old_ref.index && new_ref != old_ref)
        else
            $fatal(1, "FTQ reuse");
        for (int i = 0; i < DECODE_WIDTH; i++) begin
            bundle[i] = original;
            bundle[i].instr_id = instr_id_t'(i);
        end

        // Model a partial prefix transfer; keep full payloads and relative order.
        for (int i = 0; i < DECODE_WIDTH - 1; i++)
            bundle[i] = bundle[i + 1];
        for (int i = 0; i < DECODE_WIDTH - 1; i++) begin
            assert (bundle[i].instr_id == (instr_id_t'(i) + 64'd1) && bundle[i].pc == original.pc)
            else
                $fatal(1, "prefix compaction");
        end
        for (int offered = 0; offered < (1 << $bits(prefix_count_t)); offered++)
            for (int accepted = 0; accepted < (1 << $bits(prefix_count_t)); accepted++)
                assert (prefix_counts_valid(prefix_count_t'(offered), prefix_count_t'(accepted)) ==
                        (accepted <= offered && offered <= DECODE_WIDTH))
                else
                    $fatal(1, "prefix limits");
        recovery = '{
            cause: REC_DECODE_CORRECTION,
            scope: REC_FRONTEND_ONLY,
            boundary_valid: 1'b1,
            boundary: 64'd10,
            boundary_inclusive: 1'b0,
            redirect_valid: 1'b1,
            redirect_pc: 64'h8000_0080
        };
        assert (recovery.cause == REC_DECODE_CORRECTION && recovery.redirect_valid &&
                recovery.scope == REC_FRONTEND_ONLY && recovery.boundary_valid &&
                !recovery.boundary_inclusive && recovery.redirect_pc == 64'h8000_0080)
        else
            $fatal(1, "recovery payload");
        for (int scope = 0; scope < 2; scope++)
            for (int front = 0; front < 2; front++)
                for (int inclusive = 0; inclusive < 2; inclusive++)
                    for (int boundary_valid = 0; boundary_valid < 2; boundary_valid++)
                        for (int id = 9; id <= 11; id++) begin
                            assert (
                                recovery_kills_instr(recovery_scope_e'(scope), 1'(boundary_valid),
                                                     recovery.boundary, 1'(inclusive),
                                                     instr_id_t'(id), 1'(front)) ==
                                ((scope != 0 || front != 0) &&
                                 (boundary_valid == 0 || id > 10 || (inclusive != 0 && id == 10))))
                            else
                                $fatal(1, "recovery age/scope predicate");
                        end
        $display(
            {"PASS tb_types: packed fields, prefixes, scoped recovery and safe-reuse ", "helpers"});
        $finish;
    end
endmodule
`default_nettype wire
