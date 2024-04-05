`default_nettype none

module eisoc_vector_decode
    (input logic [31 : 0] instruction_i,
     output eisoc_decode_pkg::family_result_t result_o);

    import eisoc_types_pkg::*;
    import eisoc_isa_pkg::*;
    import eisoc_opcode_pkg::*;
    import eisoc_decode_pkg::*;

    logic unused_bits;
    assign unused_bits = ^instruction_i;

    always_comb begin
        result_o = '0;
        // VSETIVLI
        if ((instruction_i & 32'hc000707f) == 32'hc0007057) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VSETIVLI;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_VTYPE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.dst = operand(REG_INT, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_CONFIG;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b1;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b0;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.avl_immediate = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.config_immediate_avl = 1'b1;
            result_o.instruction.vec_ctrl.config_register = 1'b0;
            result_o.instruction.vec_ctrl.vtype_immediate = {1'b0, instruction_i[29 : 20]};

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
        end
        // VSETVLI
        if ((instruction_i & 32'h8000707f) == 32'h00007057) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VSETVLI;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_VTYPE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_INT, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_CONFIG;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b1;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b0;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.avl_immediate = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.config_immediate_avl = 1'b0;
            result_o.instruction.vec_ctrl.config_register = 1'b0;
            result_o.instruction.vec_ctrl.vtype_immediate = instruction_i[30 : 20];

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vl =
                instruction_i[11 : 7] == 5'd0 && instruction_i[19 : 15] == 5'd0;
            result_o.instruction.state_dependencies.vtype =
                instruction_i[11 : 7] == 5'd0 && instruction_i[19 : 15] == 5'd0;
        end
        // VSETVL
        if ((instruction_i & 32'hfe00707f) == 32'h80007057) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VSETVL;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_INT, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_INT, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_CONFIG;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b1;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b0;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.avl_immediate = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.config_immediate_avl = 1'b0;
            result_o.instruction.vec_ctrl.config_register = 1'b1;
            result_o.instruction.vec_ctrl.vtype_immediate = instruction_i[30 : 20];

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vl =
                instruction_i[11 : 7] == 5'd0 && instruction_i[19 : 15] == 5'd0;
            result_o.instruction.state_dependencies.vtype =
                instruction_i[11 : 7] == 5'd0 && instruction_i[19 : 15] == 5'd0;
        end
        // VFADD.VF
        if ((instruction_i & 32'hfc00707f) == 32'h00005057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VFADD;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_FP, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VF;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = 1'b1;
            result_o.instruction.state_dependencies.fflags = 1'b1;
        end
        // VFSUB.VF
        if ((instruction_i & 32'hfc00707f) == 32'h08005057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VFSUB;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_FP, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VF;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = 1'b1;
            result_o.instruction.state_dependencies.fflags = 1'b1;
        end
        // VFMIN.VF
        if ((instruction_i & 32'hfc00707f) == 32'h10005057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VFMIN;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_FP, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VF;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = 1'b1;
            result_o.instruction.state_dependencies.fflags = 1'b1;
        end
        // VFMAX.VF
        if ((instruction_i & 32'hfc00707f) == 32'h18005057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VFMAX;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_FP, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VF;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = 1'b1;
            result_o.instruction.state_dependencies.fflags = 1'b1;
        end
        // VFSGNJ.VF
        if ((instruction_i & 32'hfc00707f) == 32'h20005057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VFSGNJ;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_FP, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VF;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = 1'b1;
            result_o.instruction.state_dependencies.fflags = 1'b1;
        end
        // VFSGNJN.VF
        if ((instruction_i & 32'hfc00707f) == 32'h24005057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VFSGNJN;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_FP, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VF;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = 1'b1;
            result_o.instruction.state_dependencies.fflags = 1'b1;
        end
        // VFSGNJX.VF
        if ((instruction_i & 32'hfc00707f) == 32'h28005057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VFSGNJX;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_FP, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VF;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = 1'b1;
            result_o.instruction.state_dependencies.fflags = 1'b1;
        end
        // VFSLIDE1UP.VF
        if ((instruction_i & 32'hfc00707f) == 32'h38005057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0) &&
            instruction_i[11 : 7] != instruction_i[24 : 20]) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VFSLIDE1UP;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_FP, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VF;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = 1'b1;
            result_o.instruction.state_dependencies.fflags = 1'b1;
        end
        // VFSLIDE1DOWN.VF
        if ((instruction_i & 32'hfc00707f) == 32'h3c005057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VFSLIDE1DOWN;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_FP, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VF;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = 1'b1;
            result_o.instruction.state_dependencies.fflags = 1'b1;
        end
        // VFMV.S.F
        if ((instruction_i & 32'hfff0707f) == 32'h42005057) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VFMV_S_F;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_FP, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_SCALAR;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = 1'b1;
            result_o.instruction.state_dependencies.fflags = 1'b1;
        end
        // VFMERGE.VFM
        if ((instruction_i & 32'hfe00707f) == 32'h5c005057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VFMERGE;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_FP, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VF;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind = VMASK_EXPLICIT;

            result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = 1'b1;
            result_o.instruction.state_dependencies.fflags = 1'b1;
        end
        // VFMV.V.F
        if ((instruction_i & 32'hfff0707f) == 32'h5e005057) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VFMV_V_F;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_FP, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VF;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = 1'b1;
            result_o.instruction.state_dependencies.fflags = 1'b1;
        end
        // VMFEQ.VF
        if ((instruction_i & 32'hfc00707f) == 32'h60005057) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VMFEQ;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_FP, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VF;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b1;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = 1'b1;
            result_o.instruction.state_dependencies.fflags = 1'b1;
        end
        // VMFLE.VF
        if ((instruction_i & 32'hfc00707f) == 32'h64005057) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VMFLE;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_FP, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VF;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b1;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = 1'b1;
            result_o.instruction.state_dependencies.fflags = 1'b1;
        end
        // VMFLT.VF
        if ((instruction_i & 32'hfc00707f) == 32'h6c005057) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VMFLT;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_FP, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VF;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b1;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = 1'b1;
            result_o.instruction.state_dependencies.fflags = 1'b1;
        end
        // VMFNE.VF
        if ((instruction_i & 32'hfc00707f) == 32'h70005057) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VMFNE;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_FP, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VF;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b1;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = 1'b1;
            result_o.instruction.state_dependencies.fflags = 1'b1;
        end
        // VMFGT.VF
        if ((instruction_i & 32'hfc00707f) == 32'h74005057) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VMFGT;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_FP, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VF;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b1;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = 1'b1;
            result_o.instruction.state_dependencies.fflags = 1'b1;
        end
        // VMFGE.VF
        if ((instruction_i & 32'hfc00707f) == 32'h7c005057) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VMFGE;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_FP, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VF;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b1;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = 1'b1;
            result_o.instruction.state_dependencies.fflags = 1'b1;
        end
        // VFDIV.VF
        if ((instruction_i & 32'hfc00707f) == 32'h80005057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VFDIV;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_FP, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VF;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = 1'b1;
            result_o.instruction.state_dependencies.fflags = 1'b1;
        end
        // VFRDIV.VF
        if ((instruction_i & 32'hfc00707f) == 32'h84005057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VFRDIV;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_FP, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VF;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = 1'b1;
            result_o.instruction.state_dependencies.fflags = 1'b1;
        end
        // VFMUL.VF
        if ((instruction_i & 32'hfc00707f) == 32'h90005057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VFMUL;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_FP, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VF;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = 1'b1;
            result_o.instruction.state_dependencies.fflags = 1'b1;
        end
        // VFRSUB.VF
        if ((instruction_i & 32'hfc00707f) == 32'h9c005057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VFRSUB;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_FP, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VF;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = 1'b1;
            result_o.instruction.state_dependencies.fflags = 1'b1;
        end
        // VFMADD.VF
        if ((instruction_i & 32'hfc00707f) == 32'ha0005057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VFMADD;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_FP, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VF;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b1;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = 1'b1;
            result_o.instruction.state_dependencies.fflags = 1'b1;
        end
        // VFNMADD.VF
        if ((instruction_i & 32'hfc00707f) == 32'ha4005057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VFNMADD;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_FP, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VF;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b1;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = 1'b1;
            result_o.instruction.state_dependencies.fflags = 1'b1;
        end
        // VFMSUB.VF
        if ((instruction_i & 32'hfc00707f) == 32'ha8005057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VFMSUB;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_FP, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VF;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b1;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = 1'b1;
            result_o.instruction.state_dependencies.fflags = 1'b1;
        end
        // VFNMSUB.VF
        if ((instruction_i & 32'hfc00707f) == 32'hac005057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VFNMSUB;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_FP, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VF;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b1;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = 1'b1;
            result_o.instruction.state_dependencies.fflags = 1'b1;
        end
        // VFMACC.VF
        if ((instruction_i & 32'hfc00707f) == 32'hb0005057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VFMACC;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_FP, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VF;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b1;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = 1'b1;
            result_o.instruction.state_dependencies.fflags = 1'b1;
        end
        // VFNMACC.VF
        if ((instruction_i & 32'hfc00707f) == 32'hb4005057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VFNMACC;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_FP, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VF;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b1;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = 1'b1;
            result_o.instruction.state_dependencies.fflags = 1'b1;
        end
        // VFMSAC.VF
        if ((instruction_i & 32'hfc00707f) == 32'hb8005057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VFMSAC;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_FP, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VF;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b1;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = 1'b1;
            result_o.instruction.state_dependencies.fflags = 1'b1;
        end
        // VFNMSAC.VF
        if ((instruction_i & 32'hfc00707f) == 32'hbc005057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VFNMSAC;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_FP, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VF;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b1;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = 1'b1;
            result_o.instruction.state_dependencies.fflags = 1'b1;
        end
        // VFWADD.VF
        if ((instruction_i & 32'hfc00707f) == 32'hc0005057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VFWADD;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_FP, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VF;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b1;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = 1'b1;
            result_o.instruction.state_dependencies.fflags = 1'b1;
        end
        // VFWSUB.VF
        if ((instruction_i & 32'hfc00707f) == 32'hc8005057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VFWSUB;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_FP, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VF;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b1;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = 1'b1;
            result_o.instruction.state_dependencies.fflags = 1'b1;
        end
        // VFWADD.WF
        if ((instruction_i & 32'hfc00707f) == 32'hd0005057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VFWADD;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_FP, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VF;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b1;
            result_o.instruction.vec_ctrl.widening = 1'b1;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = 1'b1;
            result_o.instruction.state_dependencies.fflags = 1'b1;
        end
        // VFWSUB.WF
        if ((instruction_i & 32'hfc00707f) == 32'hd8005057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VFWSUB;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_FP, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VF;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b1;
            result_o.instruction.vec_ctrl.widening = 1'b1;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = 1'b1;
            result_o.instruction.state_dependencies.fflags = 1'b1;
        end
        // VFWMUL.VF
        if ((instruction_i & 32'hfc00707f) == 32'he0005057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VFWMUL;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_FP, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VF;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b1;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = 1'b1;
            result_o.instruction.state_dependencies.fflags = 1'b1;
        end
        // VFWMACC.VF
        if ((instruction_i & 32'hfc00707f) == 32'hf0005057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VFWMACC;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_FP, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VF;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b1;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b1;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = 1'b1;
            result_o.instruction.state_dependencies.fflags = 1'b1;
        end
        // VFWNMACC.VF
        if ((instruction_i & 32'hfc00707f) == 32'hf4005057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VFWNMACC;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_FP, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VF;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b1;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b1;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = 1'b1;
            result_o.instruction.state_dependencies.fflags = 1'b1;
        end
        // VFWMSAC.VF
        if ((instruction_i & 32'hfc00707f) == 32'hf8005057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VFWMSAC;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_FP, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VF;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b1;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b1;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = 1'b1;
            result_o.instruction.state_dependencies.fflags = 1'b1;
        end
        // VFWNMSAC.VF
        if ((instruction_i & 32'hfc00707f) == 32'hfc005057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VFWNMSAC;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_FP, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VF;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b1;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b1;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = 1'b1;
            result_o.instruction.state_dependencies.fflags = 1'b1;
        end
        // VFADD.VV
        if ((instruction_i & 32'hfc00707f) == 32'h00001057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VFADD;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_VEC, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = 1'b1;
            result_o.instruction.state_dependencies.fflags = 1'b1;
        end
        // VFREDUSUM.VS
        if ((instruction_i & 32'hfc00707f) == 32'h04001057) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VFREDUSUM;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_VEC, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b1;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = 1'b1;
            result_o.instruction.state_dependencies.fflags = 1'b1;
        end
        // VFSUB.VV
        if ((instruction_i & 32'hfc00707f) == 32'h08001057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VFSUB;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_VEC, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = 1'b1;
            result_o.instruction.state_dependencies.fflags = 1'b1;
        end
        // VFREDOSUM.VS
        if ((instruction_i & 32'hfc00707f) == 32'h0c001057) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VFREDOSUM;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_VEC, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b1;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = 1'b1;
            result_o.instruction.state_dependencies.fflags = 1'b1;
        end
        // VFMIN.VV
        if ((instruction_i & 32'hfc00707f) == 32'h10001057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VFMIN;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_VEC, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = 1'b1;
            result_o.instruction.state_dependencies.fflags = 1'b1;
        end
        // VFREDMIN.VS
        if ((instruction_i & 32'hfc00707f) == 32'h14001057) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VFREDMIN;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_VEC, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b1;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = 1'b1;
            result_o.instruction.state_dependencies.fflags = 1'b1;
        end
        // VFMAX.VV
        if ((instruction_i & 32'hfc00707f) == 32'h18001057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VFMAX;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_VEC, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = 1'b1;
            result_o.instruction.state_dependencies.fflags = 1'b1;
        end
        // VFREDMAX.VS
        if ((instruction_i & 32'hfc00707f) == 32'h1c001057) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VFREDMAX;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_VEC, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b1;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = 1'b1;
            result_o.instruction.state_dependencies.fflags = 1'b1;
        end
        // VFSGNJ.VV
        if ((instruction_i & 32'hfc00707f) == 32'h20001057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VFSGNJ;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_VEC, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = 1'b1;
            result_o.instruction.state_dependencies.fflags = 1'b1;
        end
        // VFSGNJN.VV
        if ((instruction_i & 32'hfc00707f) == 32'h24001057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VFSGNJN;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_VEC, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = 1'b1;
            result_o.instruction.state_dependencies.fflags = 1'b1;
        end
        // VFSGNJX.VV
        if ((instruction_i & 32'hfc00707f) == 32'h28001057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VFSGNJX;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_VEC, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = 1'b1;
            result_o.instruction.state_dependencies.fflags = 1'b1;
        end
        // VFMV.F.S
        if ((instruction_i & 32'hfe0ff07f) == 32'h42001057) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VFMV_F_S;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.dst = operand(REG_FP, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_SCALAR;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b1;

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = 1'b1;
            result_o.instruction.state_dependencies.fflags = 1'b1;
        end
        // VMFEQ.VV
        if ((instruction_i & 32'hfc00707f) == 32'h60001057) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VMFEQ;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_VEC, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b1;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = 1'b1;
            result_o.instruction.state_dependencies.fflags = 1'b1;
        end
        // VMFLE.VV
        if ((instruction_i & 32'hfc00707f) == 32'h64001057) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VMFLE;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_VEC, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b1;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = 1'b1;
            result_o.instruction.state_dependencies.fflags = 1'b1;
        end
        // VMFLT.VV
        if ((instruction_i & 32'hfc00707f) == 32'h6c001057) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VMFLT;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_VEC, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b1;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = 1'b1;
            result_o.instruction.state_dependencies.fflags = 1'b1;
        end
        // VMFNE.VV
        if ((instruction_i & 32'hfc00707f) == 32'h70001057) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VMFNE;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_VEC, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b1;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = 1'b1;
            result_o.instruction.state_dependencies.fflags = 1'b1;
        end
        // VFDIV.VV
        if ((instruction_i & 32'hfc00707f) == 32'h80001057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VFDIV;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_VEC, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = 1'b1;
            result_o.instruction.state_dependencies.fflags = 1'b1;
        end
        // VFMUL.VV
        if ((instruction_i & 32'hfc00707f) == 32'h90001057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VFMUL;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_VEC, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = 1'b1;
            result_o.instruction.state_dependencies.fflags = 1'b1;
        end
        // VFMADD.VV
        if ((instruction_i & 32'hfc00707f) == 32'ha0001057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VFMADD;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_VEC, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b1;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = 1'b1;
            result_o.instruction.state_dependencies.fflags = 1'b1;
        end
        // VFNMADD.VV
        if ((instruction_i & 32'hfc00707f) == 32'ha4001057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VFNMADD;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_VEC, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b1;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = 1'b1;
            result_o.instruction.state_dependencies.fflags = 1'b1;
        end
        // VFMSUB.VV
        if ((instruction_i & 32'hfc00707f) == 32'ha8001057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VFMSUB;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_VEC, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b1;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = 1'b1;
            result_o.instruction.state_dependencies.fflags = 1'b1;
        end
        // VFNMSUB.VV
        if ((instruction_i & 32'hfc00707f) == 32'hac001057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VFNMSUB;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_VEC, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b1;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = 1'b1;
            result_o.instruction.state_dependencies.fflags = 1'b1;
        end
        // VFMACC.VV
        if ((instruction_i & 32'hfc00707f) == 32'hb0001057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VFMACC;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_VEC, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b1;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = 1'b1;
            result_o.instruction.state_dependencies.fflags = 1'b1;
        end
        // VFNMACC.VV
        if ((instruction_i & 32'hfc00707f) == 32'hb4001057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VFNMACC;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_VEC, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b1;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = 1'b1;
            result_o.instruction.state_dependencies.fflags = 1'b1;
        end
        // VFMSAC.VV
        if ((instruction_i & 32'hfc00707f) == 32'hb8001057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VFMSAC;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_VEC, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b1;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = 1'b1;
            result_o.instruction.state_dependencies.fflags = 1'b1;
        end
        // VFNMSAC.VV
        if ((instruction_i & 32'hfc00707f) == 32'hbc001057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VFNMSAC;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_VEC, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b1;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = 1'b1;
            result_o.instruction.state_dependencies.fflags = 1'b1;
        end
        // VFCVT.XU.F.V
        if ((instruction_i & 32'hfc0ff07f) == 32'h48001057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VFCVT;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = 1'b1;
            result_o.instruction.state_dependencies.fflags = 1'b1;
        end
        // VFCVT.X.F.V
        if ((instruction_i & 32'hfc0ff07f) == 32'h48009057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VFCVT;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = 1'b1;
            result_o.instruction.state_dependencies.fflags = 1'b1;
        end
        // VFCVT.F.XU.V
        if ((instruction_i & 32'hfc0ff07f) == 32'h48011057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VFCVT;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = 1'b1;
            result_o.instruction.state_dependencies.fflags = 1'b1;
        end
        // VFCVT.F.X.V
        if ((instruction_i & 32'hfc0ff07f) == 32'h48019057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VFCVT;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = 1'b1;
            result_o.instruction.state_dependencies.fflags = 1'b1;
        end
        // VFCVT.RTZ.XU.F.V
        if ((instruction_i & 32'hfc0ff07f) == 32'h48031057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VFCVT;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = 1'b1;
            result_o.instruction.state_dependencies.fflags = 1'b1;
        end
        // VFCVT.RTZ.X.F.V
        if ((instruction_i & 32'hfc0ff07f) == 32'h48039057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VFCVT;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = 1'b1;
            result_o.instruction.state_dependencies.fflags = 1'b1;
        end
        // VFWCVT.XU.F.V
        if ((instruction_i & 32'hfc0ff07f) == 32'h48041057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VFWCVT;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b1;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = 1'b1;
            result_o.instruction.state_dependencies.fflags = 1'b1;
        end
        // VFWCVT.X.F.V
        if ((instruction_i & 32'hfc0ff07f) == 32'h48049057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VFWCVT;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b1;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = 1'b1;
            result_o.instruction.state_dependencies.fflags = 1'b1;
        end
        // VFWCVT.F.XU.V
        if ((instruction_i & 32'hfc0ff07f) == 32'h48051057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VFWCVT;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b1;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = 1'b1;
            result_o.instruction.state_dependencies.fflags = 1'b1;
        end
        // VFWCVT.F.X.V
        if ((instruction_i & 32'hfc0ff07f) == 32'h48059057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VFWCVT;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b1;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = 1'b1;
            result_o.instruction.state_dependencies.fflags = 1'b1;
        end
        // VFWCVT.F.F.V
        if ((instruction_i & 32'hfc0ff07f) == 32'h48061057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VFWCVT;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b1;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = 1'b1;
            result_o.instruction.state_dependencies.fflags = 1'b1;
        end
        // VFWCVT.RTZ.XU.F.V
        if ((instruction_i & 32'hfc0ff07f) == 32'h48071057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VFWCVT;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b1;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = 1'b1;
            result_o.instruction.state_dependencies.fflags = 1'b1;
        end
        // VFWCVT.RTZ.X.F.V
        if ((instruction_i & 32'hfc0ff07f) == 32'h48079057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VFWCVT;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b1;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = 1'b1;
            result_o.instruction.state_dependencies.fflags = 1'b1;
        end
        // VFNCVT.XU.F.W
        if ((instruction_i & 32'hfc0ff07f) == 32'h48081057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VFNCVT;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b1;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b1;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = 1'b1;
            result_o.instruction.state_dependencies.fflags = 1'b1;
        end
        // VFNCVT.X.F.W
        if ((instruction_i & 32'hfc0ff07f) == 32'h48089057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VFNCVT;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b1;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b1;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = 1'b1;
            result_o.instruction.state_dependencies.fflags = 1'b1;
        end
        // VFNCVT.F.XU.W
        if ((instruction_i & 32'hfc0ff07f) == 32'h48091057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VFNCVT;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b1;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b1;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = 1'b1;
            result_o.instruction.state_dependencies.fflags = 1'b1;
        end
        // VFNCVT.F.X.W
        if ((instruction_i & 32'hfc0ff07f) == 32'h48099057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VFNCVT;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b1;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b1;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = 1'b1;
            result_o.instruction.state_dependencies.fflags = 1'b1;
        end
        // VFNCVT.F.F.W
        if ((instruction_i & 32'hfc0ff07f) == 32'h480a1057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VFNCVT;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b1;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b1;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = 1'b1;
            result_o.instruction.state_dependencies.fflags = 1'b1;
        end
        // VFNCVT.ROD.F.F.W
        if ((instruction_i & 32'hfc0ff07f) == 32'h480a9057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VFNCVT;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b1;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b1;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = 1'b1;
            result_o.instruction.state_dependencies.fflags = 1'b1;
        end
        // VFNCVT.RTZ.XU.F.W
        if ((instruction_i & 32'hfc0ff07f) == 32'h480b1057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VFNCVT;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b1;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b1;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = 1'b1;
            result_o.instruction.state_dependencies.fflags = 1'b1;
        end
        // VFNCVT.RTZ.X.F.W
        if ((instruction_i & 32'hfc0ff07f) == 32'h480b9057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VFNCVT;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b1;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b1;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = 1'b1;
            result_o.instruction.state_dependencies.fflags = 1'b1;
        end
        // VFSQRT.V
        if ((instruction_i & 32'hfc0ff07f) == 32'h4c001057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VFSQRT;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = 1'b1;
            result_o.instruction.state_dependencies.fflags = 1'b1;
        end
        // VFRSQRT7.V
        if ((instruction_i & 32'hfc0ff07f) == 32'h4c021057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VFRSQRT7;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = 1'b1;
            result_o.instruction.state_dependencies.fflags = 1'b1;
        end
        // VFREC7.V
        if ((instruction_i & 32'hfc0ff07f) == 32'h4c029057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VFREC7;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = 1'b1;
            result_o.instruction.state_dependencies.fflags = 1'b1;
        end
        // VFCLASS.V
        if ((instruction_i & 32'hfc0ff07f) == 32'h4c081057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VFCLASS;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = 1'b1;
            result_o.instruction.state_dependencies.fflags = 1'b1;
        end
        // VFWADD.VV
        if ((instruction_i & 32'hfc00707f) == 32'hc0001057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VFWADD;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_VEC, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b1;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = 1'b1;
            result_o.instruction.state_dependencies.fflags = 1'b1;
        end
        // VFWREDUSUM.VS
        if ((instruction_i & 32'hfc00707f) == 32'hc4001057) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VFWREDUSUM;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_VEC, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b1;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b1;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = 1'b1;
            result_o.instruction.state_dependencies.fflags = 1'b1;
        end
        // VFWSUB.VV
        if ((instruction_i & 32'hfc00707f) == 32'hc8001057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VFWSUB;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_VEC, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b1;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = 1'b1;
            result_o.instruction.state_dependencies.fflags = 1'b1;
        end
        // VFWREDOSUM.VS
        if ((instruction_i & 32'hfc00707f) == 32'hcc001057) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VFWREDOSUM;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_VEC, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b1;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b1;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = 1'b1;
            result_o.instruction.state_dependencies.fflags = 1'b1;
        end
        // VFWADD.WV
        if ((instruction_i & 32'hfc00707f) == 32'hd0001057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VFWADD;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_VEC, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b1;
            result_o.instruction.vec_ctrl.widening = 1'b1;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = 1'b1;
            result_o.instruction.state_dependencies.fflags = 1'b1;
        end
        // VFWSUB.WV
        if ((instruction_i & 32'hfc00707f) == 32'hd8001057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VFWSUB;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_VEC, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b1;
            result_o.instruction.vec_ctrl.widening = 1'b1;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = 1'b1;
            result_o.instruction.state_dependencies.fflags = 1'b1;
        end
        // VFWMUL.VV
        if ((instruction_i & 32'hfc00707f) == 32'he0001057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VFWMUL;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_VEC, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b1;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = 1'b1;
            result_o.instruction.state_dependencies.fflags = 1'b1;
        end
        // VFWMACC.VV
        if ((instruction_i & 32'hfc00707f) == 32'hf0001057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VFWMACC;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_VEC, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b1;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b1;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = 1'b1;
            result_o.instruction.state_dependencies.fflags = 1'b1;
        end
        // VFWNMACC.VV
        if ((instruction_i & 32'hfc00707f) == 32'hf4001057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VFWNMACC;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_VEC, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b1;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b1;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = 1'b1;
            result_o.instruction.state_dependencies.fflags = 1'b1;
        end
        // VFWMSAC.VV
        if ((instruction_i & 32'hfc00707f) == 32'hf8001057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VFWMSAC;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_VEC, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b1;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b1;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = 1'b1;
            result_o.instruction.state_dependencies.fflags = 1'b1;
        end
        // VFWNMSAC.VV
        if ((instruction_i & 32'hfc00707f) == 32'hfc001057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VFWNMSAC;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_VEC, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b1;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b1;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = 1'b1;
            result_o.instruction.state_dependencies.fflags = 1'b1;
        end
        // VADD.VX
        if ((instruction_i & 32'hfc00707f) == 32'h00004057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VADD;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VX;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VSUB.VX
        if ((instruction_i & 32'hfc00707f) == 32'h08004057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VSUB;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VX;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VRSUB.VX
        if ((instruction_i & 32'hfc00707f) == 32'h0c004057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VRSUB;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VX;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VMINU.VX
        if ((instruction_i & 32'hfc00707f) == 32'h10004057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VMINU;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VX;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VMIN.VX
        if ((instruction_i & 32'hfc00707f) == 32'h14004057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VMIN;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VX;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VMAXU.VX
        if ((instruction_i & 32'hfc00707f) == 32'h18004057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VMAXU;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VX;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VMAX.VX
        if ((instruction_i & 32'hfc00707f) == 32'h1c004057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VMAX;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VX;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VAND.VX
        if ((instruction_i & 32'hfc00707f) == 32'h24004057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VAND;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VX;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VOR.VX
        if ((instruction_i & 32'hfc00707f) == 32'h28004057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VOR;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VX;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VXOR.VX
        if ((instruction_i & 32'hfc00707f) == 32'h2c004057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VXOR;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VX;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VRGATHER.VX
        if ((instruction_i & 32'hfc00707f) == 32'h30004057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0) &&
            instruction_i[11 : 7] != instruction_i[24 : 20]) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VRGATHER;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VX;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VSLIDEUP.VX
        if ((instruction_i & 32'hfc00707f) == 32'h38004057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0) &&
            instruction_i[11 : 7] != instruction_i[24 : 20]) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VSLIDEUP;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VX;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VSLIDEDOWN.VX
        if ((instruction_i & 32'hfc00707f) == 32'h3c004057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VSLIDEDOWN;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VX;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VADC.VXM
        if ((instruction_i & 32'hfe00707f) == 32'h40004057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VADC;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VX;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind = VMASK_CARRY;

            result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VMADC.VXM
        if ((instruction_i & 32'hfe00707f) == 32'h44004057) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VMADC;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VX;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b1;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind = VMASK_CARRY;

            result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VMADC.VX
        if ((instruction_i & 32'hfe00707f) == 32'h46004057) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VMADC;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VX;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b1;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VSBC.VXM
        if ((instruction_i & 32'hfe00707f) == 32'h48004057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VSBC;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VX;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind = VMASK_CARRY;

            result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VMSBC.VXM
        if ((instruction_i & 32'hfe00707f) == 32'h4c004057) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VMSBC;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VX;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b1;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind = VMASK_CARRY;

            result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VMSBC.VX
        if ((instruction_i & 32'hfe00707f) == 32'h4e004057) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VMSBC;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VX;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b1;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VMERGE.VXM
        if ((instruction_i & 32'hfe00707f) == 32'h5c004057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VMERGE;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VX;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind = VMASK_EXPLICIT;

            result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VMV.V.X
        if ((instruction_i & 32'hfff0707f) == 32'h5e004057) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VMV_V_X;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VX;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VMSEQ.VX
        if ((instruction_i & 32'hfc00707f) == 32'h60004057) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VMSEQ;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VX;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b1;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VMSNE.VX
        if ((instruction_i & 32'hfc00707f) == 32'h64004057) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VMSNE;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VX;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b1;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VMSLTU.VX
        if ((instruction_i & 32'hfc00707f) == 32'h68004057) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VMSLTU;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VX;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b1;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VMSLT.VX
        if ((instruction_i & 32'hfc00707f) == 32'h6c004057) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VMSLT;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VX;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b1;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VMSLEU.VX
        if ((instruction_i & 32'hfc00707f) == 32'h70004057) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VMSLEU;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VX;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b1;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VMSLE.VX
        if ((instruction_i & 32'hfc00707f) == 32'h74004057) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VMSLE;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VX;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b1;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VMSGTU.VX
        if ((instruction_i & 32'hfc00707f) == 32'h78004057) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VMSGTU;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VX;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b1;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VMSGT.VX
        if ((instruction_i & 32'hfc00707f) == 32'h7c004057) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VMSGT;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VX;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b1;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VSADDU.VX
        if ((instruction_i & 32'hfc00707f) == 32'h80004057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VSADDU;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VX;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
            result_o.instruction.state_dependencies.vxsat = 1'b1;
        end
        // VSADD.VX
        if ((instruction_i & 32'hfc00707f) == 32'h84004057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VSADD;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VX;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
            result_o.instruction.state_dependencies.vxsat = 1'b1;
        end
        // VSSUBU.VX
        if ((instruction_i & 32'hfc00707f) == 32'h88004057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VSSUBU;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VX;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
            result_o.instruction.state_dependencies.vxsat = 1'b1;
        end
        // VSSUB.VX
        if ((instruction_i & 32'hfc00707f) == 32'h8c004057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VSSUB;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VX;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
            result_o.instruction.state_dependencies.vxsat = 1'b1;
        end
        // VSLL.VX
        if ((instruction_i & 32'hfc00707f) == 32'h94004057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VSLL;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VX;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VSMUL.VX
        if ((instruction_i & 32'hfc00707f) == 32'h9c004057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VSMUL;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VX;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
            result_o.instruction.state_dependencies.vxrm = 1'b1;
            result_o.instruction.state_dependencies.vxsat = 1'b1;
        end
        // VSRL.VX
        if ((instruction_i & 32'hfc00707f) == 32'ha0004057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VSRL;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VX;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VSRA.VX
        if ((instruction_i & 32'hfc00707f) == 32'ha4004057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VSRA;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VX;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VSSRL.VX
        if ((instruction_i & 32'hfc00707f) == 32'ha8004057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VSSRL;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VX;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
            result_o.instruction.state_dependencies.vxrm = 1'b1;
        end
        // VSSRA.VX
        if ((instruction_i & 32'hfc00707f) == 32'hac004057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VSSRA;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VX;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
            result_o.instruction.state_dependencies.vxrm = 1'b1;
        end
        // VNSRL.WX
        if ((instruction_i & 32'hfc00707f) == 32'hb0004057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VNSRL;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VX;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b1;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b1;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VNSRA.WX
        if ((instruction_i & 32'hfc00707f) == 32'hb4004057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VNSRA;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VX;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b1;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b1;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VNCLIPU.WX
        if ((instruction_i & 32'hfc00707f) == 32'hb8004057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VNCLIPU;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VX;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b1;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b1;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
            result_o.instruction.state_dependencies.vxrm = 1'b1;
            result_o.instruction.state_dependencies.vxsat = 1'b1;
        end
        // VNCLIP.WX
        if ((instruction_i & 32'hfc00707f) == 32'hbc004057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VNCLIP;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VX;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b1;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b1;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
            result_o.instruction.state_dependencies.vxrm = 1'b1;
            result_o.instruction.state_dependencies.vxsat = 1'b1;
        end
        // VADD.VV
        if ((instruction_i & 32'hfc00707f) == 32'h00000057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VADD;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_VEC, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VSUB.VV
        if ((instruction_i & 32'hfc00707f) == 32'h08000057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VSUB;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_VEC, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VMINU.VV
        if ((instruction_i & 32'hfc00707f) == 32'h10000057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VMINU;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_VEC, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VMIN.VV
        if ((instruction_i & 32'hfc00707f) == 32'h14000057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VMIN;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_VEC, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VMAXU.VV
        if ((instruction_i & 32'hfc00707f) == 32'h18000057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VMAXU;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_VEC, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VMAX.VV
        if ((instruction_i & 32'hfc00707f) == 32'h1c000057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VMAX;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_VEC, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VAND.VV
        if ((instruction_i & 32'hfc00707f) == 32'h24000057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VAND;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_VEC, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VOR.VV
        if ((instruction_i & 32'hfc00707f) == 32'h28000057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VOR;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_VEC, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VXOR.VV
        if ((instruction_i & 32'hfc00707f) == 32'h2c000057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VXOR;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_VEC, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VRGATHER.VV
        if ((instruction_i & 32'hfc00707f) == 32'h30000057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0) &&
            instruction_i[11 : 7] != instruction_i[24 : 20] &&
            instruction_i[11 : 7] != instruction_i[19 : 15]) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VRGATHER;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_VEC, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VRGATHEREI16.VV
        if ((instruction_i & 32'hfc00707f) == 32'h38000057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0) &&
            instruction_i[11 : 7] != instruction_i[24 : 20] &&
            instruction_i[11 : 7] != instruction_i[19 : 15]) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VRGATHEREI16;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_VEC, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VADC.VVM
        if ((instruction_i & 32'hfe00707f) == 32'h40000057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VADC;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_VEC, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind = VMASK_CARRY;

            result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VMADC.VVM
        if ((instruction_i & 32'hfe00707f) == 32'h44000057) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VMADC;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_VEC, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b1;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind = VMASK_CARRY;

            result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VMADC.VV
        if ((instruction_i & 32'hfe00707f) == 32'h46000057) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VMADC;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_VEC, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b1;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VSBC.VVM
        if ((instruction_i & 32'hfe00707f) == 32'h48000057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VSBC;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_VEC, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind = VMASK_CARRY;

            result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VMSBC.VVM
        if ((instruction_i & 32'hfe00707f) == 32'h4c000057) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VMSBC;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_VEC, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b1;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind = VMASK_CARRY;

            result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VMSBC.VV
        if ((instruction_i & 32'hfe00707f) == 32'h4e000057) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VMSBC;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_VEC, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b1;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VMERGE.VVM
        if ((instruction_i & 32'hfe00707f) == 32'h5c000057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VMERGE;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_VEC, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind = VMASK_EXPLICIT;

            result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VMV.V.V
        if ((instruction_i & 32'hfff0707f) == 32'h5e000057) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VMV_V_V;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VMSEQ.VV
        if ((instruction_i & 32'hfc00707f) == 32'h60000057) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VMSEQ;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_VEC, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b1;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VMSNE.VV
        if ((instruction_i & 32'hfc00707f) == 32'h64000057) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VMSNE;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_VEC, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b1;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VMSLTU.VV
        if ((instruction_i & 32'hfc00707f) == 32'h68000057) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VMSLTU;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_VEC, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b1;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VMSLT.VV
        if ((instruction_i & 32'hfc00707f) == 32'h6c000057) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VMSLT;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_VEC, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b1;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VMSLEU.VV
        if ((instruction_i & 32'hfc00707f) == 32'h70000057) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VMSLEU;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_VEC, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b1;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VMSLE.VV
        if ((instruction_i & 32'hfc00707f) == 32'h74000057) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VMSLE;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_VEC, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b1;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VSADDU.VV
        if ((instruction_i & 32'hfc00707f) == 32'h80000057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VSADDU;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_VEC, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
            result_o.instruction.state_dependencies.vxsat = 1'b1;
        end
        // VSADD.VV
        if ((instruction_i & 32'hfc00707f) == 32'h84000057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VSADD;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_VEC, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
            result_o.instruction.state_dependencies.vxsat = 1'b1;
        end
        // VSSUBU.VV
        if ((instruction_i & 32'hfc00707f) == 32'h88000057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VSSUBU;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_VEC, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
            result_o.instruction.state_dependencies.vxsat = 1'b1;
        end
        // VSSUB.VV
        if ((instruction_i & 32'hfc00707f) == 32'h8c000057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VSSUB;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_VEC, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
            result_o.instruction.state_dependencies.vxsat = 1'b1;
        end
        // VSLL.VV
        if ((instruction_i & 32'hfc00707f) == 32'h94000057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VSLL;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_VEC, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VSMUL.VV
        if ((instruction_i & 32'hfc00707f) == 32'h9c000057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VSMUL;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_VEC, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
            result_o.instruction.state_dependencies.vxrm = 1'b1;
            result_o.instruction.state_dependencies.vxsat = 1'b1;
        end
        // VSRL.VV
        if ((instruction_i & 32'hfc00707f) == 32'ha0000057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VSRL;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_VEC, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VSRA.VV
        if ((instruction_i & 32'hfc00707f) == 32'ha4000057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VSRA;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_VEC, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VSSRL.VV
        if ((instruction_i & 32'hfc00707f) == 32'ha8000057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VSSRL;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_VEC, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
            result_o.instruction.state_dependencies.vxrm = 1'b1;
        end
        // VSSRA.VV
        if ((instruction_i & 32'hfc00707f) == 32'hac000057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VSSRA;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_VEC, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
            result_o.instruction.state_dependencies.vxrm = 1'b1;
        end
        // VNSRL.WV
        if ((instruction_i & 32'hfc00707f) == 32'hb0000057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VNSRL;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_VEC, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b1;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b1;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VNSRA.WV
        if ((instruction_i & 32'hfc00707f) == 32'hb4000057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VNSRA;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_VEC, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b1;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b1;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VNCLIPU.WV
        if ((instruction_i & 32'hfc00707f) == 32'hb8000057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VNCLIPU;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_VEC, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b1;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b1;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
            result_o.instruction.state_dependencies.vxrm = 1'b1;
            result_o.instruction.state_dependencies.vxsat = 1'b1;
        end
        // VNCLIP.WV
        if ((instruction_i & 32'hfc00707f) == 32'hbc000057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VNCLIP;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_VEC, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b1;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b1;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
            result_o.instruction.state_dependencies.vxrm = 1'b1;
            result_o.instruction.state_dependencies.vxsat = 1'b1;
        end
        // VWREDSUMU.VS
        if ((instruction_i & 32'hfc00707f) == 32'hc0000057) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VWREDSUMU;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_VEC, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b1;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b1;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VWREDSUM.VS
        if ((instruction_i & 32'hfc00707f) == 32'hc4000057) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VWREDSUM;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_VEC, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b1;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b1;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VADD.VI
        if ((instruction_i & 32'hfc00707f) == 32'h00003057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VADD;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_VI_SIGNED;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VI;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VRSUB.VI
        if ((instruction_i & 32'hfc00707f) == 32'h0c003057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VRSUB;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_VI_SIGNED;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VI;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VAND.VI
        if ((instruction_i & 32'hfc00707f) == 32'h24003057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VAND;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_VI_SIGNED;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VI;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VOR.VI
        if ((instruction_i & 32'hfc00707f) == 32'h28003057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VOR;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_VI_SIGNED;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VI;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VXOR.VI
        if ((instruction_i & 32'hfc00707f) == 32'h2c003057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VXOR;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_VI_SIGNED;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VI;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VRGATHER.VI
        if ((instruction_i & 32'hfc00707f) == 32'h30003057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0) &&
            instruction_i[11 : 7] != instruction_i[24 : 20]) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VRGATHER;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_UIMM5;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VI;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VSLIDEUP.VI
        if ((instruction_i & 32'hfc00707f) == 32'h38003057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0) &&
            instruction_i[11 : 7] != instruction_i[24 : 20]) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VSLIDEUP;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_UIMM5;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VI;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VSLIDEDOWN.VI
        if ((instruction_i & 32'hfc00707f) == 32'h3c003057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VSLIDEDOWN;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_UIMM5;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VI;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VADC.VIM
        if ((instruction_i & 32'hfe00707f) == 32'h40003057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VADC;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_VI_SIGNED;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VI;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind = VMASK_CARRY;

            result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VMADC.VIM
        if ((instruction_i & 32'hfe00707f) == 32'h44003057) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VMADC;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_VI_SIGNED;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VI;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b1;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind = VMASK_CARRY;

            result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VMADC.VI
        if ((instruction_i & 32'hfe00707f) == 32'h46003057) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VMADC;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_VI_SIGNED;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VI;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b1;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VMERGE.VIM
        if ((instruction_i & 32'hfe00707f) == 32'h5c003057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VMERGE;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_VI_SIGNED;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VI;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind = VMASK_EXPLICIT;

            result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VMV.V.I
        if ((instruction_i & 32'hfff0707f) == 32'h5e003057) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VMV_V_I;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_VI_SIGNED;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VI;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VMSEQ.VI
        if ((instruction_i & 32'hfc00707f) == 32'h60003057) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VMSEQ;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_VI_SIGNED;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VI;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b1;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VMSNE.VI
        if ((instruction_i & 32'hfc00707f) == 32'h64003057) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VMSNE;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_VI_SIGNED;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VI;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b1;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VMSLEU.VI
        if ((instruction_i & 32'hfc00707f) == 32'h70003057) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VMSLEU;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_VI_SIGNED;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VI;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b1;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VMSLE.VI
        if ((instruction_i & 32'hfc00707f) == 32'h74003057) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VMSLE;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_VI_SIGNED;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VI;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b1;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VMSGTU.VI
        if ((instruction_i & 32'hfc00707f) == 32'h78003057) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VMSGTU;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_VI_SIGNED;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VI;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b1;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VMSGT.VI
        if ((instruction_i & 32'hfc00707f) == 32'h7c003057) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VMSGT;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_VI_SIGNED;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VI;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b1;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VSADDU.VI
        if ((instruction_i & 32'hfc00707f) == 32'h80003057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VSADDU;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_VI_SIGNED;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VI;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
            result_o.instruction.state_dependencies.vxsat = 1'b1;
        end
        // VSADD.VI
        if ((instruction_i & 32'hfc00707f) == 32'h84003057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VSADD;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_VI_SIGNED;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VI;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
            result_o.instruction.state_dependencies.vxsat = 1'b1;
        end
        // VSLL.VI
        if ((instruction_i & 32'hfc00707f) == 32'h94003057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VSLL;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_UIMM5;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VI;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VMV1R.V
        if ((instruction_i & 32'hfe0ff07f) == 32'h9e003057 &&
            ((instruction_i[11 : 7] & 5'd0) == 5'd0) && ((instruction_i[24 : 20] & 5'd0) == 5'd0))
        begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VMVR;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b1;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.register_count = 4'd1;

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
        end
        // VMV2R.V
        if ((instruction_i & 32'hfe0ff07f) == 32'h9e00b057 &&
            ((instruction_i[11 : 7] & 5'd1) == 5'd0) && ((instruction_i[24 : 20] & 5'd1) == 5'd0))
        begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VMVR;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b1;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.register_count = 4'd2;

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
        end
        // VMV4R.V
        if ((instruction_i & 32'hfe0ff07f) == 32'h9e01b057 &&
            ((instruction_i[11 : 7] & 5'd3) == 5'd0) && ((instruction_i[24 : 20] & 5'd3) == 5'd0))
        begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VMVR;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b1;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.register_count = 4'd4;

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
        end
        // VMV8R.V
        if ((instruction_i & 32'hfe0ff07f) == 32'h9e03b057 &&
            ((instruction_i[11 : 7] & 5'd7) == 5'd0) && ((instruction_i[24 : 20] & 5'd7) == 5'd0))
        begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VMVR;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b1;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.register_count = 4'd8;

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
        end
        // VSRL.VI
        if ((instruction_i & 32'hfc00707f) == 32'ha0003057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VSRL;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_UIMM5;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VI;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VSRA.VI
        if ((instruction_i & 32'hfc00707f) == 32'ha4003057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VSRA;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_UIMM5;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VI;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VSSRL.VI
        if ((instruction_i & 32'hfc00707f) == 32'ha8003057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VSSRL;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_UIMM5;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VI;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
            result_o.instruction.state_dependencies.vxrm = 1'b1;
        end
        // VSSRA.VI
        if ((instruction_i & 32'hfc00707f) == 32'hac003057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VSSRA;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_UIMM5;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VI;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
            result_o.instruction.state_dependencies.vxrm = 1'b1;
        end
        // VNSRL.WI
        if ((instruction_i & 32'hfc00707f) == 32'hb0003057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VNSRL;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_UIMM5;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VI;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b1;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b1;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VNSRA.WI
        if ((instruction_i & 32'hfc00707f) == 32'hb4003057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VNSRA;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_UIMM5;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VI;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b1;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b1;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VNCLIPU.WI
        if ((instruction_i & 32'hfc00707f) == 32'hb8003057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VNCLIPU;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_UIMM5;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VI;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b1;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b1;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
            result_o.instruction.state_dependencies.vxrm = 1'b1;
            result_o.instruction.state_dependencies.vxsat = 1'b1;
        end
        // VNCLIP.WI
        if ((instruction_i & 32'hfc00707f) == 32'hbc003057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VNCLIP;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_UIMM5;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VI;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b1;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b1;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
            result_o.instruction.state_dependencies.vxrm = 1'b1;
            result_o.instruction.state_dependencies.vxsat = 1'b1;
        end
        // VREDSUM.VS
        if ((instruction_i & 32'hfc00707f) == 32'h00002057) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VREDSUM;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_VEC, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b1;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VREDAND.VS
        if ((instruction_i & 32'hfc00707f) == 32'h04002057) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VREDAND;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_VEC, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b1;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VREDOR.VS
        if ((instruction_i & 32'hfc00707f) == 32'h08002057) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VREDOR;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_VEC, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b1;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VREDXOR.VS
        if ((instruction_i & 32'hfc00707f) == 32'h0c002057) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VREDXOR;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_VEC, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b1;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VREDMINU.VS
        if ((instruction_i & 32'hfc00707f) == 32'h10002057) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VREDMINU;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_VEC, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b1;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VREDMIN.VS
        if ((instruction_i & 32'hfc00707f) == 32'h14002057) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VREDMIN;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_VEC, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b1;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VREDMAXU.VS
        if ((instruction_i & 32'hfc00707f) == 32'h18002057) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VREDMAXU;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_VEC, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b1;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VREDMAX.VS
        if ((instruction_i & 32'hfc00707f) == 32'h1c002057) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VREDMAX;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_VEC, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b1;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VAADDU.VV
        if ((instruction_i & 32'hfc00707f) == 32'h20002057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VAADDU;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_VEC, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
            result_o.instruction.state_dependencies.vxrm = 1'b1;
        end
        // VAADD.VV
        if ((instruction_i & 32'hfc00707f) == 32'h24002057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VAADD;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_VEC, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
            result_o.instruction.state_dependencies.vxrm = 1'b1;
        end
        // VASUBU.VV
        if ((instruction_i & 32'hfc00707f) == 32'h28002057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VASUBU;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_VEC, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
            result_o.instruction.state_dependencies.vxrm = 1'b1;
        end
        // VASUB.VV
        if ((instruction_i & 32'hfc00707f) == 32'h2c002057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VASUB;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_VEC, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
            result_o.instruction.state_dependencies.vxrm = 1'b1;
        end
        // VMV.X.S
        if ((instruction_i & 32'hfe0ff07f) == 32'h42002057) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VMV_X_S;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.dst = operand(REG_INT, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_SCALAR;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b1;

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VZEXT.VF8
        if ((instruction_i & 32'hfc0ff07f) == 32'h48012057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VZEXT;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd3;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VSEXT.VF8
        if ((instruction_i & 32'hfc0ff07f) == 32'h4801a057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VSEXT;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd3;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VZEXT.VF4
        if ((instruction_i & 32'hfc0ff07f) == 32'h48022057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VZEXT;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd2;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VSEXT.VF4
        if ((instruction_i & 32'hfc0ff07f) == 32'h4802a057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VSEXT;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd2;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VZEXT.VF2
        if ((instruction_i & 32'hfc0ff07f) == 32'h48032057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VZEXT;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd1;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VSEXT.VF2
        if ((instruction_i & 32'hfc0ff07f) == 32'h4803a057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VSEXT;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd1;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VCOMPRESS.VM
        if ((instruction_i & 32'hfe00707f) == 32'h5e002057 &&
            instruction_i[11 : 7] != instruction_i[24 : 20] &&
            instruction_i[11 : 7] != instruction_i[19 : 15]) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VCOMPRESS;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_VEC, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_MASK;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b1;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VMANDN.MM
        if ((instruction_i & 32'hfe00707f) == 32'h62002057) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VMANDN;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_VEC, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_MASK;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b1;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b1;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VMAND.MM
        if ((instruction_i & 32'hfe00707f) == 32'h66002057) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VMAND;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_VEC, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_MASK;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b1;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b1;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VMOR.MM
        if ((instruction_i & 32'hfe00707f) == 32'h6a002057) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VMOR;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_VEC, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_MASK;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b1;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b1;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VMXOR.MM
        if ((instruction_i & 32'hfe00707f) == 32'h6e002057) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VMXOR;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_VEC, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_MASK;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b1;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b1;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VMORN.MM
        if ((instruction_i & 32'hfe00707f) == 32'h72002057) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VMORN;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_VEC, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_MASK;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b1;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b1;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VMNAND.MM
        if ((instruction_i & 32'hfe00707f) == 32'h76002057) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VMNAND;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_VEC, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_MASK;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b1;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b1;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VMNOR.MM
        if ((instruction_i & 32'hfe00707f) == 32'h7a002057) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VMNOR;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_VEC, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_MASK;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b1;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b1;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VMXNOR.MM
        if ((instruction_i & 32'hfe00707f) == 32'h7e002057) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VMXNOR;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_VEC, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_MASK;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b1;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b1;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VMSBF.M
        if ((instruction_i & 32'hfc0ff07f) == 32'h5000a057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0) &&
            instruction_i[11 : 7] != instruction_i[24 : 20]) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VMSBF;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_MASK;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b1;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b1;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VMSOF.M
        if ((instruction_i & 32'hfc0ff07f) == 32'h50012057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0) &&
            instruction_i[11 : 7] != instruction_i[24 : 20]) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VMSOF;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_MASK;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b1;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b1;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VMSIF.M
        if ((instruction_i & 32'hfc0ff07f) == 32'h5001a057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0) &&
            instruction_i[11 : 7] != instruction_i[24 : 20]) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VMSIF;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_MASK;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b1;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b1;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VIOTA.M
        if ((instruction_i & 32'hfc0ff07f) == 32'h50082057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0) &&
            instruction_i[11 : 7] != instruction_i[24 : 20]) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VIOTA;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_MASK;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b1;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VID.V
        if ((instruction_i & 32'hfdfff07f) == 32'h5008a057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VID;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VCPOP.M
        if ((instruction_i & 32'hfc0ff07f) == 32'h40082057) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VCPOP;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.dst = operand(REG_INT, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_MASK;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b1;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b1;
            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VFIRST.M
        if ((instruction_i & 32'hfc0ff07f) == 32'h4008a057) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VFIRST;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.dst = operand(REG_INT, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_MASK;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b1;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b1;
            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VDIVU.VV
        if ((instruction_i & 32'hfc00707f) == 32'h80002057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VDIVU;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_VEC, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VDIV.VV
        if ((instruction_i & 32'hfc00707f) == 32'h84002057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VDIV;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_VEC, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VREMU.VV
        if ((instruction_i & 32'hfc00707f) == 32'h88002057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VREMU;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_VEC, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VREM.VV
        if ((instruction_i & 32'hfc00707f) == 32'h8c002057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VREM;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_VEC, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VMULHU.VV
        if ((instruction_i & 32'hfc00707f) == 32'h90002057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VMULHU;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_VEC, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VMUL.VV
        if ((instruction_i & 32'hfc00707f) == 32'h94002057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VMUL;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_VEC, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VMULHSU.VV
        if ((instruction_i & 32'hfc00707f) == 32'h98002057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VMULHSU;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_VEC, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VMULH.VV
        if ((instruction_i & 32'hfc00707f) == 32'h9c002057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VMULH;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_VEC, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VMADD.VV
        if ((instruction_i & 32'hfc00707f) == 32'ha4002057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VMADD;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_VEC, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b1;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VNMSUB.VV
        if ((instruction_i & 32'hfc00707f) == 32'hac002057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VNMSUB;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_VEC, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b1;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VMACC.VV
        if ((instruction_i & 32'hfc00707f) == 32'hb4002057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VMACC;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_VEC, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b1;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VNMSAC.VV
        if ((instruction_i & 32'hfc00707f) == 32'hbc002057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VNMSAC;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_VEC, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b1;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VWADDU.VV
        if ((instruction_i & 32'hfc00707f) == 32'hc0002057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VWADDU;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_VEC, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b1;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VWADD.VV
        if ((instruction_i & 32'hfc00707f) == 32'hc4002057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VWADD;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_VEC, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b1;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VWSUBU.VV
        if ((instruction_i & 32'hfc00707f) == 32'hc8002057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VWSUBU;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_VEC, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b1;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VWSUB.VV
        if ((instruction_i & 32'hfc00707f) == 32'hcc002057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VWSUB;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_VEC, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b1;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VWADDU.WV
        if ((instruction_i & 32'hfc00707f) == 32'hd0002057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VWADDU;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_VEC, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b1;
            result_o.instruction.vec_ctrl.widening = 1'b1;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VWADD.WV
        if ((instruction_i & 32'hfc00707f) == 32'hd4002057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VWADD;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_VEC, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b1;
            result_o.instruction.vec_ctrl.widening = 1'b1;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VWSUBU.WV
        if ((instruction_i & 32'hfc00707f) == 32'hd8002057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VWSUBU;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_VEC, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b1;
            result_o.instruction.vec_ctrl.widening = 1'b1;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VWSUB.WV
        if ((instruction_i & 32'hfc00707f) == 32'hdc002057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VWSUB;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_VEC, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b1;
            result_o.instruction.vec_ctrl.widening = 1'b1;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VWMULU.VV
        if ((instruction_i & 32'hfc00707f) == 32'he0002057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VWMULU;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_VEC, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b1;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VWMULSU.VV
        if ((instruction_i & 32'hfc00707f) == 32'he8002057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VWMULSU;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_VEC, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b1;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VWMUL.VV
        if ((instruction_i & 32'hfc00707f) == 32'hec002057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VWMUL;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_VEC, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b1;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VWMACCU.VV
        if ((instruction_i & 32'hfc00707f) == 32'hf0002057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VWMACCU;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_VEC, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b1;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b1;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VWMACC.VV
        if ((instruction_i & 32'hfc00707f) == 32'hf4002057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VWMACC;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_VEC, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b1;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b1;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VWMACCSU.VV
        if ((instruction_i & 32'hfc00707f) == 32'hfc002057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VWMACCSU;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_VEC, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VV;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b1;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b1;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VAADDU.VX
        if ((instruction_i & 32'hfc00707f) == 32'h20006057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VAADDU;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VX;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
            result_o.instruction.state_dependencies.vxrm = 1'b1;
        end
        // VAADD.VX
        if ((instruction_i & 32'hfc00707f) == 32'h24006057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VAADD;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VX;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
            result_o.instruction.state_dependencies.vxrm = 1'b1;
        end
        // VASUBU.VX
        if ((instruction_i & 32'hfc00707f) == 32'h28006057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VASUBU;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VX;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
            result_o.instruction.state_dependencies.vxrm = 1'b1;
        end
        // VASUB.VX
        if ((instruction_i & 32'hfc00707f) == 32'h2c006057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VASUB;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VX;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
            result_o.instruction.state_dependencies.vxrm = 1'b1;
        end
        // VMV.S.X
        if ((instruction_i & 32'hfff0707f) == 32'h42006057) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VMV_S_X;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_SCALAR;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VSLIDE1UP.VX
        if ((instruction_i & 32'hfc00707f) == 32'h38006057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0) &&
            instruction_i[11 : 7] != instruction_i[24 : 20]) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VSLIDE1UP;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VX;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VSLIDE1DOWN.VX
        if ((instruction_i & 32'hfc00707f) == 32'h3c006057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VSLIDE1DOWN;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VX;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VDIVU.VX
        if ((instruction_i & 32'hfc00707f) == 32'h80006057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VDIVU;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VX;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VDIV.VX
        if ((instruction_i & 32'hfc00707f) == 32'h84006057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VDIV;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VX;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VREMU.VX
        if ((instruction_i & 32'hfc00707f) == 32'h88006057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VREMU;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VX;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VREM.VX
        if ((instruction_i & 32'hfc00707f) == 32'h8c006057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VREM;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VX;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VMULHU.VX
        if ((instruction_i & 32'hfc00707f) == 32'h90006057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VMULHU;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VX;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VMUL.VX
        if ((instruction_i & 32'hfc00707f) == 32'h94006057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VMUL;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VX;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VMULHSU.VX
        if ((instruction_i & 32'hfc00707f) == 32'h98006057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VMULHSU;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VX;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VMULH.VX
        if ((instruction_i & 32'hfc00707f) == 32'h9c006057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VMULH;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VX;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VMADD.VX
        if ((instruction_i & 32'hfc00707f) == 32'ha4006057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VMADD;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VX;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b1;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VNMSUB.VX
        if ((instruction_i & 32'hfc00707f) == 32'hac006057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VNMSUB;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VX;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b1;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VMACC.VX
        if ((instruction_i & 32'hfc00707f) == 32'hb4006057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VMACC;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VX;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b1;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VNMSAC.VX
        if ((instruction_i & 32'hfc00707f) == 32'hbc006057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VNMSAC;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VX;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b0;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b1;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VWADDU.VX
        if ((instruction_i & 32'hfc00707f) == 32'hc0006057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VWADDU;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VX;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b1;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VWADD.VX
        if ((instruction_i & 32'hfc00707f) == 32'hc4006057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VWADD;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VX;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b1;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VWSUBU.VX
        if ((instruction_i & 32'hfc00707f) == 32'hc8006057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VWSUBU;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VX;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b1;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VWSUB.VX
        if ((instruction_i & 32'hfc00707f) == 32'hcc006057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VWSUB;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VX;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b1;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VWADDU.WX
        if ((instruction_i & 32'hfc00707f) == 32'hd0006057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VWADDU;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VX;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b1;
            result_o.instruction.vec_ctrl.widening = 1'b1;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VWADD.WX
        if ((instruction_i & 32'hfc00707f) == 32'hd4006057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VWADD;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VX;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b1;
            result_o.instruction.vec_ctrl.widening = 1'b1;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VWSUBU.WX
        if ((instruction_i & 32'hfc00707f) == 32'hd8006057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VWSUBU;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VX;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b1;
            result_o.instruction.vec_ctrl.widening = 1'b1;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VWSUB.WX
        if ((instruction_i & 32'hfc00707f) == 32'hdc006057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VWSUB;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VX;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b1;
            result_o.instruction.vec_ctrl.widening = 1'b1;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VWMULU.VX
        if ((instruction_i & 32'hfc00707f) == 32'he0006057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VWMULU;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VX;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b1;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VWMULSU.VX
        if ((instruction_i & 32'hfc00707f) == 32'he8006057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VWMULSU;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VX;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b1;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VWMUL.VX
        if ((instruction_i & 32'hfc00707f) == 32'hec006057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VWMUL;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VX;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b1;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b0;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VWMACCU.VX
        if ((instruction_i & 32'hfc00707f) == 32'hf0006057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VWMACCU;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VX;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b1;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b1;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VWMACC.VX
        if ((instruction_i & 32'hfc00707f) == 32'hf4006057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VWMACC;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VX;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b1;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b1;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VWMACCUS.VX
        if ((instruction_i & 32'hfc00707f) == 32'hf8006057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VWMACCUS;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VX;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b1;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b1;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VWMACCSU.VX
        if ((instruction_i & 32'hfc00707f) == 32'hfc006057 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VWMACCSU;
            result_o.instruction.exec_class = EXEC_VEC;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_VECTOR;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_VX;
            result_o.instruction.vec_ctrl.explicit_mask_operands = 1'b0;
            result_o.instruction.vec_ctrl.whole_register = 1'b0;
            result_o.instruction.vec_ctrl.configuration = 1'b0;
            result_o.instruction.vec_ctrl.symbolic_group = 1'b1;
            result_o.instruction.vec_ctrl.wide_source = 1'b0;
            result_o.instruction.vec_ctrl.widening = 1'b1;
            result_o.instruction.vec_ctrl.narrowing = 1'b0;
            result_o.instruction.vec_ctrl.extension_factor = 3'd0;
            result_o.instruction.vec_ctrl.mask_result = 1'b0;
            result_o.instruction.vec_ctrl.reduction = 1'b0;
            result_o.instruction.vec_ctrl.accumulator = 1'b1;
            result_o.instruction.vec_ctrl.scalar_result = 1'b0;
            result_o.instruction.vec_ctrl.preserve_old = 1'b1;

            result_o.instruction.old_dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
    end
endmodule
`default_nettype wire
