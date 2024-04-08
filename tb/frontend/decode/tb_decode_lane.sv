module tb_decode_lane;
    import eisoc_types_pkg::*;
    import eisoc_isa_pkg::*;
    import eisoc_frontend_pkg::*;
    import eisoc_opcode_pkg::*;
    import eisoc_decode_pkg::*;
    fetched_instr_t fetched;
    decoded_instr_t decoded;
    logic correction_valid;
    decode_correction_t correction;
    eisoc_decode_lane u_dut(fetched,
                            decoded,
                            correction_valid,
                            correction);
    task automatic word
        (input logic [31 : 0] raw);
        fetched = '0;
        fetched.pc = 64'h80000006;
        fetched.instr_id = 64'd88;
        fetched.stream_id = 64'd9;
        fetched.ftq_ref.generation = 64'd14;
        fetched.raw = raw;
        fetched.length = ILEN_32;
        fetched.raw_byte_valid = 4'hf;
        #1;
        assert (decoded.fetched == fetched)
        else
            $fatal(1, "metadata");
    endtask
    logic unused_records;
    assign unused_records = ^{
      decoded, correction
    };
    initial begin
        word(32'h003100b3);
        assert (decoded.opcode == OP_ADD && decoded.src[0].reg_class == REG_INT &&
                decoded.dst.index == 1)
        else
            $fatal;
        word(32'h203100c3);
        assert (decoded.src[2].valid && decoded.src[2].reg_class == REG_FP &&
                decoded.state_dependencies.fs)
        else
            $fatal(1, "FMA");
        word(32'hc00110d3);
        assert (decoded.dst.reg_class == REG_INT && decoded.src[0].reg_class == REG_FP)
        else
            $fatal(1, "FCVT");
        word(32'h00003007);
        assert (decoded.dst.reg_class == REG_FP && decoded.dst.index == 0 && decoded.dst.valid)
        else
            $fatal(1, "f0");
        word(32'h02010057);
        assert (decoded.vec_ctrl.valid && decoded.dst.reg_class == REG_VEC &&
                decoded.dst.index == 0)
        else
            $fatal(1, "v0");
        word(32'h000170d7);
        assert (decoded.vec_ctrl.configuration && decoded.vec_ctrl.vtype_immediate == 0 &&
                !decoded.state_dependencies.vtype)
        else
            $fatal(1, "vset");
        word(32'h7ff170d7);
        assert (decoded.vec_ctrl.vtype_immediate == 11'h7ff && decoded.disposition == DISP_EXEC)
        else
            $fatal(1, "vtype retention");
        word(32'h401100d3);
        assert (decoded.fp_ctrl.format == 0 && decoded.fp_ctrl.source_format == 1)
        else
            $fatal(1, "FCVT.S.D formats");
        word(32'h420100d3);
        assert (decoded.fp_ctrl.format == 1 && decoded.fp_ctrl.source_format == 0)
        else
            $fatal(1, "FCVT.D.S formats");
        word(32'h182120af);
        assert (decoded.mem_ctrl.sc && !decoded.mem_ctrl.load && decoded.mem_ctrl.store)
        else
            $fatal(1, "SC controls");
        word(32'h100120af);
        assert (decoded.mem_ctrl.lr && decoded.mem_ctrl.load && !decoded.mem_ctrl.store &&
                decoded.mem_ctrl.sign_extend)
        else
            $fatal(1, "LR.W controls");
        word(32'h300020f3);
        assert (!decoded.csr_ctrl.write_intent && decoded.csr_ctrl.read_intent)
        else
            $fatal(1, "CSR x0");
        word(32'h3000a0f3);
        assert (decoded.csr_ctrl.write_intent)
        else
            $fatal(1, "CSR encoded nonzero");
        word(32'h30001073);
        assert (!decoded.csr_ctrl.read_intent && decoded.csr_ctrl.write_intent)
        else
            $fatal(1, "CSRRW rd0");
        word(32'hfff0908f);
        assert (decoded.ordering.fence_i && !decoded.src[0].valid && !decoded.dst.valid)
        else
            $fatal(1, "FENCE.I ignored");
        word(32'h00000073);
        assert (decoded.exception.cause == 11 && decoded.fu_class == FU_NONE)
        else
            $fatal;
        word(32'hffffffff);
        assert (decoded.disposition == DISP_EXCEPTION && !decoded.dst.valid &&
                decoded.fu_class == FU_NONE)
        else
            $fatal;
        fetched.fault.valid = 1;
        fetched.fault.cause = 64'd1;
        fetched.fault.fault_addr_valid = 1;
        fetched.fault.fault_addr = 64'h80000008;
        fetched.raw_byte_valid = 0;
        #1;
        assert (decoded.exception.cause == 1 && decoded.exception.fault_addr == 64'h80000008 &&
                decoded.fetched.pc == 64'h80000006)
        else
            $fatal(1, "fault priority");
        fetched.prediction.valid = 1;
        fetched.prediction.cf_type = CF_INDIRECT_JUMP;
        fetched.prediction.indirect_wait = 1;
        fetched.prediction.ras_action = RAS_POP;
        #1;
        assert (correction_valid && correction.exception_only && correction.cancel_indirect_wait &&
                correction.rebuild_ras && !correction.require_backend_resolution)
        else
            $fatal(1, "fault wait cancellation");
        word(32'h00009082);
        fetched.length = ILEN_16;
        fetched.raw_byte_valid = 4'h3;
        #1;
        assert (decoded.opcode == OP_JALR && decoded.fetched.length == ILEN_16 &&
                correction.authoritative_ras == RAS_PUSH)
        else
            $fatal(1, "compressed link");
        word(32'h00000001);
        fetched.length = ILEN_16;
        fetched.raw_byte_valid = 4'h3;
        #1;
        assert (decoded.disposition == DISP_HINT && !decoded.dst.valid)
        else
            $fatal;
        word(32'h00208263);
        assert (correction_valid && correction.authoritative_cf == CF_CONDITIONAL &&
                correction.require_backend_resolution && !correction.exception_only)
        else
            $fatal(1, "conditional correction needs resolution");
        word(32'h0040006f);
        assert (correction_valid && correction.authoritative_cf == CF_DIRECT_JUMP &&
                correction.require_backend_resolution)
        else
            $fatal(1, "direct correction needs resolution");
        $display("PASS lane corner cases");
        $finish;
    end
endmodule
