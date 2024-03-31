module tb_branch_predecode;
    import eisoc_config_pkg::*;
    import eisoc_types_pkg::*;
    import eisoc_isa_pkg::*;
    import eisoc_frontend_pkg::*;
    import eisoc_decode_pkg::*;
    import eisoc_predictor_pkg::*;
    fetched_instr_t instruction = '0;
    decoded_instr_t decoded;
    decode_correction_t authoritative;
    logic correction, unused_decoded;
    branch_predecode_t result;
    prediction_req_t request = '0;
    prediction_t prediction;
    logic bht = 0, ras_valid = 0;
    pc_t ras_target = 0;
    assign unused_decoded = ^{
      decoded, correction, authoritative
    };
    eisoc_branch_predecode u_predecode(instruction.raw,
                                       instruction.length,
                                       instruction.raw_byte_valid,
                                       result);
    eisoc_decode_lane u_decode(instruction,
                               decoded,
                               correction,
                               authoritative);
    eisoc_prediction_select u_select(request,
                                     result,
                                     bht,
                                     ras_valid,
                                     ras_target,
                                     prediction);
    task automatic compare
        (input raw_instr_t raw,
         input instr_len_e length,
         input logic [3 : 0] bytes_available);
        instruction = '{
            instr_id: 64'd1,
            stream_id: 64'd1,
            pc: 64'h8000003e,
            raw: raw,
            raw_byte_valid: bytes_available,
            length: length,
            ftq_ref: '0,
            prediction: '0,
            fault: '0
        };
        request = '{instruction: instruction, origin_request_id: 64'd9, lookup: '0};
        #1;
        assert (result.cf_type == authoritative.authoritative_cf &&
                result.ras_action == authoritative.authoritative_ras)
        else
            $fatal(1, "predecode mismatch raw=%h", raw);
        assert (!prediction.valid ||
                (prediction.cf_type == result.cf_type && prediction.direction_valid))
        else
            $fatal(1, "direction qualification");
        if (result.cf_type inside {CF_CONDITIONAL, CF_DIRECT_JUMP})
            assert (result.immediate == decoded.immediate)
            else
                $fatal(1, "branch immediate");
    endtask
    task automatic check_ras
        (input int rd,
         input int rs,
         input ras_action_e expected);
        compare(32'h00000067 | (32'(rd) << 7) | (32'(rs) << 15), ILEN_32, 4'b1111);
        assert (result.ras_action == expected)
        else
            $fatal(1, "specified JALR hint");
    endtask
    initial begin
        if ($test$plusargs("TRACE")) begin
            $dumpfile("predecode.fst");
            $dumpvars;
        end
        for (int i = 0; i < 65536; i++)
            compare(32'(i), ILEN_16, 4'b0011);
        for (int fn = 0; fn < 8; fn++) begin
            compare(32'h00000063 | (32'(fn) << 12), ILEN_32, 4'b1111);
            for (int rd = 0; rd < 32; rd++)
                for (int rs = 0; rs < 32; rs++)
                    compare(32'h00000067 | (32'(fn) << 12) | (32'(rd) << 7) | (32'(rs) << 15),
                            ILEN_32, 4'b1111);
        end
        check_ras(2, 3, RAS_NONE);
        check_ras(0, 1, RAS_POP);
        check_ras(1, 2, RAS_PUSH);
        check_ras(1, 5, RAS_POP_PUSH);
        check_ras(1, 1, RAS_PUSH);
        check_ras(5, 5, RAS_PUSH);
        check_ras(5, 1, RAS_POP_PUSH);
        check_ras(2, 5, RAS_POP);
        check_ras(5, 2, RAS_PUSH);
        for (int d = 0; d < 32; d++) begin
            compare(32'h0000006f | (32'(d) << 7), ILEN_32, 4'b1111);
            assert (result.ras_action == ((d == 1 || d == 5) ? RAS_PUSH : RAS_NONE))
            else
                $fatal(1, "specified JAL hint");
        end
        compare(32'hffdff0ef, ILEN_32, 4'b1111);
        assert (prediction.predicted_taken && prediction.target_source == TARGET_DIRECT &&
                prediction.predicted_target == instruction.pc - 4)
        else
            $fatal(1, "direct miss");
        compare(32'h00008067, ILEN_32, 4'b1111);
        assert (prediction.indirect_wait && prediction.resolution_required &&
                !prediction.target_valid)
        else
            $fatal(1, "indirect miss");
        ras_valid = 1;
        ras_target = 64'h80001234;
        #1;
        assert (prediction.target_source == TARGET_RAS && prediction.predicted_target == ras_target)
        else
            $fatal(1, "return target");
        ras_target = 64'h10000000000;
        #1;
        assert (prediction.indirect_wait)
        else
            $fatal(1, "physical upper bits");
        ras_target = 64'h80000001;
        #1;
        assert (prediction.indirect_wait)
        else
            $fatal(1, "unaligned target");
        compare(32'h000100e7, ILEN_32, 4'b1111);
        ras_target = 64'h80001234;
        #1;
        assert (prediction.indirect_wait)
        else
            $fatal(1, "push-only call used RAS");
        request.lookup = '{
            request: '{pc: instruction.pc, request_id: 64'd9, stream_id: 64'd1, ftq_ref: '0},
            candidate: '{
                hit: 1'b1,
                block_pc: instruction.pc & ~(64'(FETCH_BYTES) - 1),
                entry: '{
                    valid: 1'b1,
                    tag: '0,
                    branch_offset: FETCH_OFFSET_W'(instruction.pc),
                    cf_type: CF_INDIRECT_JUMP,
                    length: ILEN_32,
                    target: 64'h80002000
                }
            }
        };
        #1;
        assert (prediction.target_source == TARGET_BTB)
        else
            $fatal(1, "origin candidate");
        request.lookup.candidate.entry.branch_offset = FETCH_OFFSET_W'(instruction.pc + 2);
        #1;
        assert (prediction.indirect_wait)
        else
            $fatal(1, "upper parcel candidate");
        request.lookup.candidate.entry.branch_offset = FETCH_OFFSET_W'(instruction.pc);
        request.lookup.request.request_id = 64'd10;
        #1;
        assert (prediction.indirect_wait)
        else
            $fatal(1, "request identity");
        request.lookup.request.request_id = 64'd9;
        request.lookup.request.ftq_ref.generation = 64'd1;
        #1;
        assert (prediction.indirect_wait)
        else
            $fatal(1, "FTQ reuse");
        compare(32'h0000006f, ILEN_32, 4'b0011);
        assert (!prediction.valid && prediction.ras_action == RAS_NONE)
        else
            $fatal(1, "split unavailable");
        compare(32'h000080e7, ILEN_32, 4'b1111);
        request.instruction.fault.valid = 1;
        #1;
        assert (!prediction.valid && prediction.ras_action == RAS_NONE)
        else
            $fatal(1, "fault precedence");
        compare(32'h0000007f, ILEN_UNSUPPORTED, 4'b1111);
        assert (!prediction.valid)
        else
            $fatal(1, "unsupported length");
        $display("PASS compressed exhaustive and ordinary control-flow, candidate qualification");
        $finish;
    end
endmodule
