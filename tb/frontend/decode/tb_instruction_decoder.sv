module tb_instruction_decoder;
    import eisoc_decode_pkg::*;
    import eisoc_isa_pkg::*;
    logic [31 : 0] instruction;
    family_result_t result;
    logic [31 : 0] input_word, expected_operands, expected_vector, actual_vector;

    assign actual_vector = {result.instruction.vec_ctrl.form,
                            result.instruction.vec_ctrl.mask_kind,
                            result.instruction.mask_src.valid,
                            result.instruction.old_dst.valid,
                            result.instruction.vec_ctrl.scalar_result,
                            result.instruction.vec_ctrl.whole_register,
                            result.instruction.vec_ctrl.widening,
                            result.instruction.vec_ctrl.narrowing,
                            result.instruction.vec_ctrl.fault_only_first,
                            result.instruction.vec_ctrl.mask_transfer,
                            result.instruction.vec_ctrl.eew_is_index,
                            result.instruction.vec_ctrl.memory_mode,
                            result.instruction.vec_ctrl.nf,
                            result.instruction.vec_ctrl.eew,
                            result.instruction.vec_ctrl.valid,
                            result.instruction.vec_ctrl.explicit_mask_operands,
                            result.instruction.vec_ctrl.configuration,
                            result.instruction.vec_ctrl.config_immediate_avl,
                            result.instruction.vec_ctrl.config_register,
                            result.instruction.vec_ctrl.register_count};
    logic [63 : 0] expected_extra, actual_extra;
    logic [12 : 0] expected_state;
    assign actual_extra = {8'b0,
                           result.instruction.vec_ctrl.wide_source,
                           result.instruction.vec_ctrl.extension_factor,
                           result.instruction.vec_ctrl.symbolic_group,
                           result.instruction.vec_ctrl.mask_result,
                           result.instruction.vec_ctrl.reduction,
                           result.instruction.vec_ctrl.accumulator,
                           result.instruction.vec_ctrl.preserve_old,
                           result.instruction.vec_ctrl.vm,
                           result.instruction.vec_ctrl.vtype_immediate,
                           result.instruction.vec_ctrl.avl_immediate,
                           result.instruction.vec_ctrl.funct6,
                           result.instruction.vec_ctrl.funct3,
                           result.instruction.vec_ctrl.suboperation,
                           result.instruction.mask_src,
                           result.instruction.old_dst};
    integer fd, n, valid_expected, opcode_expected, count, semantic_count;
    integer cls, fu, mem, fp, ic, csr, ordering;
    string path, field;
    logic [63 : 0] expected_field, actual_field;
    eisoc_instruction_decoder u_dut(instruction,
                                    result);
    logic unused_result;
    assign unused_result = ^result;
    initial begin
        if (!$value$plusargs("VECTORS=%s", path))
            $fatal;
        fd = $fopen({path, "/encodings.txt"}, "r");
        if (fd == 0)
            $fatal;
        count = 0;
        while (!$feof(fd)) begin
            n = $fscanf(fd, "%h %d %d %h %h %h %h %h %h %h %h %h %h %h\n", input_word,
                        valid_expected, opcode_expected, expected_operands, cls, fu, mem, fp, ic,
                        csr, ordering, expected_vector, expected_extra, expected_state);
            if (n != 14)
                $fatal;
            instruction = input_word;
            #1;
            assert (int'(result.matched) == valid_expected)
            else
                $fatal(1, "match %h", instruction);
            if (result.matched)
                assert (int'(result.instruction.opcode) == opcode_expected)
                else
                    $fatal(1, "opcode %h", instruction);
            if (result.matched)
                assert ({result.instruction.dst, result.instruction.src} == expected_operands)
                else
                    $fatal(1, "typed operands %h got %h expected %h", instruction,
                           {result.instruction.dst, result.instruction.src}, expected_operands);
            if (result.matched) begin
                assert (int'(result.instruction.exec_class) == cls &&
                        int'(result.instruction.fu_class) == fu)
                else
                    $fatal(1, "execution class %h", instruction);
                assert (actual_vector == expected_vector)
                else
                    $fatal(1, "vector controls %h got %h expected %h", instruction, actual_vector,
                           expected_vector, expected_extra, expected_state);
                assert (actual_extra == expected_extra &&
                        result.instruction.state_dependencies == expected_state)
                else
                    $fatal(1, "vector/dependency fields %h extra %h/%h state %h/%h", instruction,
                           actual_extra, expected_extra, result.instruction.state_dependencies,
                           expected_state);
                assert (int'(result.instruction.mem_ctrl) == mem)
                else
                    $fatal(1, "memory controls %h", instruction);
                assert (int'(result.instruction.fp_ctrl) == fp)
                else
                    $fatal(1, "FP controls %h", instruction);
                assert (int'(result.instruction.int_ctrl) == ic)
                else
                    $fatal(1, "integer controls %h", instruction);
                assert (int'(result.instruction.csr_ctrl) == csr &&
                        int'(result.instruction.ordering) == ordering)
                else
                    $fatal(1, "CSR/order controls %h", instruction);
            end
            if (!result.matched)
                assert (result.instruction.disposition == DISP_EXCEPTION &&
                        result.instruction.exception.valid &&
                        result.instruction.exception.cause == 64'd2 &&
                        result.instruction.fu_class == FU_NONE && !result.instruction.dst.valid)
                else
                    $fatal(1, "exception-only default");
            count++;
        end
        $fclose(fd);
        semantic_count = 0;
        fd = $fopen({path, "/semantics.txt"}, "r");
        if (fd == 0)
            $fatal(1, "missing directed semantic cases");
        while (!$feof(fd)) begin
            n = $fscanf(fd, "%h %s %h\n", input_word, field, expected_field);
            if (n != 3)
                $fatal(1, "malformed semantic case");
            instruction = input_word;
            #1;
            semantic_count++;
            case (field)
                "fault_only_first":
                    actual_field = 64'(result.instruction.vec_ctrl.fault_only_first);
                "dst":
                    actual_field = 64'(result.instruction.dst);
                "src0":
                    actual_field = 64'(result.instruction.src[0]);
                "src1":
                    actual_field = 64'(result.instruction.src[1]);
                "src2":
                    actual_field = 64'(result.instruction.src[2]);
                "state":
                    actual_field = 64'(result.instruction.state_dependencies);
                "mask_src":
                    actual_field = 64'(result.instruction.mask_src);
                "old_dst":
                    actual_field = 64'(result.instruction.old_dst);
                "wide_source":
                    actual_field = 64'(result.instruction.vec_ctrl.wide_source);
                "widening":
                    actual_field = 64'(result.instruction.vec_ctrl.widening);
                "narrowing":
                    actual_field = 64'(result.instruction.vec_ctrl.narrowing);
                "extension_factor":
                    actual_field = 64'(result.instruction.vec_ctrl.extension_factor);
                "mask_result":
                    actual_field = 64'(result.instruction.vec_ctrl.mask_result);
                "reduction":
                    actual_field = 64'(result.instruction.vec_ctrl.reduction);
                "accumulator":
                    actual_field = 64'(result.instruction.vec_ctrl.accumulator);
                "preserve_old":
                    actual_field = 64'(result.instruction.vec_ctrl.preserve_old);
                "whole_register":
                    actual_field = 64'(result.instruction.vec_ctrl.whole_register);
                "register_count":
                    actual_field = 64'(result.instruction.vec_ctrl.register_count);
                "eew":
                    actual_field = 64'(result.instruction.vec_ctrl.eew);
                "eew_is_index":
                    actual_field = 64'(result.instruction.vec_ctrl.eew_is_index);
                "nf":
                    actual_field = 64'(result.instruction.vec_ctrl.nf);
                "scalar_result":
                    actual_field = 64'(result.instruction.vec_ctrl.scalar_result);
                "configuration":
                    actual_field = 64'(result.instruction.vec_ctrl.configuration);
                "vtype_immediate":
                    actual_field = 64'(result.instruction.vec_ctrl.vtype_immediate);
                "avl_immediate":
                    actual_field = 64'(result.instruction.vec_ctrl.avl_immediate);
                default:
                    $fatal(1, "unknown semantic field %s", field);
            endcase
            assert (result.matched && actual_field == expected_field)
            else
                $fatal(1, "spec semantic %h %s got %h expected %h", instruction, field,
                       actual_field, expected_field);
        end
        $fclose(fd);
        assert (semantic_count > 0)
        else
            $fatal(1, "empty directed semantic suite");
        $display("PASS directed semantic assertions %0d", semantic_count);
        $display("PASS membership/opcode %0d vectors", count);
        $finish;
    end
endmodule
