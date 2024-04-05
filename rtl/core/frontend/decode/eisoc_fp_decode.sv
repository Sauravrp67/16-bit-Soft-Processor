`default_nettype none

module eisoc_fp_decode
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
        // FCVT.L.D
        if ((instruction_i & 32'hfff0007f) == 32'hc2200053 &&
            (instruction_i[14 : 12] <= 3'd4 || instruction_i[14 : 12] == 3'd7)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_FCVT_L_D;
            result_o.instruction.exec_class = EXEC_FP;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_FP;

            result_o.instruction.dst = operand(REG_INT, instruction_i[11 : 7]);
            result_o.instruction.src[0] = operand(REG_FP, instruction_i[19 : 15]);

            result_o.instruction.fp_ctrl.format = instruction_i[26 : 25];
            result_o.instruction.fp_ctrl.source_format = instruction_i[26 : 25];
            result_o.instruction.fp_ctrl.integer_format = instruction_i[21 : 20];
            result_o.instruction.fp_ctrl.rounding_mode = instruction_i[14 : 12];
            result_o.instruction.fp_ctrl.uses_rounding = 1'b1;
            result_o.instruction.fp_ctrl.writes_fflags = 1'b1;

            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = instruction_i[14 : 12] == 3'd7;
        end
        // FCVT.LU.D
        if ((instruction_i & 32'hfff0007f) == 32'hc2300053 &&
            (instruction_i[14 : 12] <= 3'd4 || instruction_i[14 : 12] == 3'd7)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_FCVT_LU_D;
            result_o.instruction.exec_class = EXEC_FP;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_FP;

            result_o.instruction.dst = operand(REG_INT, instruction_i[11 : 7]);
            result_o.instruction.src[0] = operand(REG_FP, instruction_i[19 : 15]);

            result_o.instruction.fp_ctrl.format = instruction_i[26 : 25];
            result_o.instruction.fp_ctrl.source_format = instruction_i[26 : 25];
            result_o.instruction.fp_ctrl.integer_format = instruction_i[21 : 20];
            result_o.instruction.fp_ctrl.rounding_mode = instruction_i[14 : 12];
            result_o.instruction.fp_ctrl.uses_rounding = 1'b1;
            result_o.instruction.fp_ctrl.writes_fflags = 1'b1;

            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = instruction_i[14 : 12] == 3'd7;
        end
        // FMV.X.D
        if ((instruction_i & 32'hfff0707f) == 32'he2000053) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_FMV_X_D;
            result_o.instruction.exec_class = EXEC_FP;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_FP;

            result_o.instruction.dst = operand(REG_INT, instruction_i[11 : 7]);
            result_o.instruction.src[0] = operand(REG_FP, instruction_i[19 : 15]);

            result_o.instruction.fp_ctrl.format = instruction_i[26 : 25];
            result_o.instruction.fp_ctrl.source_format = instruction_i[26 : 25];
            result_o.instruction.fp_ctrl.integer_format = instruction_i[21 : 20];
            result_o.instruction.fp_ctrl.rounding_mode = instruction_i[14 : 12];
            result_o.instruction.fp_ctrl.uses_rounding = 1'b0;
            result_o.instruction.fp_ctrl.writes_fflags = 1'b0;

            result_o.instruction.state_dependencies.fs = 1'b1;
        end
        // FCVT.D.L
        if ((instruction_i & 32'hfff0007f) == 32'hd2200053 &&
            (instruction_i[14 : 12] <= 3'd4 || instruction_i[14 : 12] == 3'd7)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_FCVT_D_L;
            result_o.instruction.exec_class = EXEC_FP;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_FP;

            result_o.instruction.dst = operand(REG_FP, instruction_i[11 : 7]);
            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);

            result_o.instruction.fp_ctrl.format = instruction_i[26 : 25];
            result_o.instruction.fp_ctrl.source_format = instruction_i[26 : 25];
            result_o.instruction.fp_ctrl.integer_format = instruction_i[21 : 20];
            result_o.instruction.fp_ctrl.rounding_mode = instruction_i[14 : 12];
            result_o.instruction.fp_ctrl.uses_rounding = 1'b1;
            result_o.instruction.fp_ctrl.writes_fflags = 1'b1;

            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = instruction_i[14 : 12] == 3'd7;
        end
        // FCVT.D.LU
        if ((instruction_i & 32'hfff0007f) == 32'hd2300053 &&
            (instruction_i[14 : 12] <= 3'd4 || instruction_i[14 : 12] == 3'd7)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_FCVT_D_LU;
            result_o.instruction.exec_class = EXEC_FP;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_FP;

            result_o.instruction.dst = operand(REG_FP, instruction_i[11 : 7]);
            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);

            result_o.instruction.fp_ctrl.format = instruction_i[26 : 25];
            result_o.instruction.fp_ctrl.source_format = instruction_i[26 : 25];
            result_o.instruction.fp_ctrl.integer_format = instruction_i[21 : 20];
            result_o.instruction.fp_ctrl.rounding_mode = instruction_i[14 : 12];
            result_o.instruction.fp_ctrl.uses_rounding = 1'b1;
            result_o.instruction.fp_ctrl.writes_fflags = 1'b1;

            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = instruction_i[14 : 12] == 3'd7;
        end
        // FMV.D.X
        if ((instruction_i & 32'hfff0707f) == 32'hf2000053) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_FMV_D_X;
            result_o.instruction.exec_class = EXEC_FP;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_FP;

            result_o.instruction.dst = operand(REG_FP, instruction_i[11 : 7]);
            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);

            result_o.instruction.fp_ctrl.format = instruction_i[26 : 25];
            result_o.instruction.fp_ctrl.source_format = instruction_i[26 : 25];
            result_o.instruction.fp_ctrl.integer_format = instruction_i[21 : 20];
            result_o.instruction.fp_ctrl.rounding_mode = instruction_i[14 : 12];
            result_o.instruction.fp_ctrl.uses_rounding = 1'b0;
            result_o.instruction.fp_ctrl.writes_fflags = 1'b0;

            result_o.instruction.state_dependencies.fs = 1'b1;
        end
        // FCVT.L.S
        if ((instruction_i & 32'hfff0007f) == 32'hc0200053 &&
            (instruction_i[14 : 12] <= 3'd4 || instruction_i[14 : 12] == 3'd7)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_FCVT_L_S;
            result_o.instruction.exec_class = EXEC_FP;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_FP;

            result_o.instruction.dst = operand(REG_INT, instruction_i[11 : 7]);
            result_o.instruction.src[0] = operand(REG_FP, instruction_i[19 : 15]);

            result_o.instruction.fp_ctrl.format = instruction_i[26 : 25];
            result_o.instruction.fp_ctrl.source_format = instruction_i[26 : 25];
            result_o.instruction.fp_ctrl.integer_format = instruction_i[21 : 20];
            result_o.instruction.fp_ctrl.rounding_mode = instruction_i[14 : 12];
            result_o.instruction.fp_ctrl.uses_rounding = 1'b1;
            result_o.instruction.fp_ctrl.writes_fflags = 1'b1;

            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = instruction_i[14 : 12] == 3'd7;
        end
        // FCVT.LU.S
        if ((instruction_i & 32'hfff0007f) == 32'hc0300053 &&
            (instruction_i[14 : 12] <= 3'd4 || instruction_i[14 : 12] == 3'd7)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_FCVT_LU_S;
            result_o.instruction.exec_class = EXEC_FP;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_FP;

            result_o.instruction.dst = operand(REG_INT, instruction_i[11 : 7]);
            result_o.instruction.src[0] = operand(REG_FP, instruction_i[19 : 15]);

            result_o.instruction.fp_ctrl.format = instruction_i[26 : 25];
            result_o.instruction.fp_ctrl.source_format = instruction_i[26 : 25];
            result_o.instruction.fp_ctrl.integer_format = instruction_i[21 : 20];
            result_o.instruction.fp_ctrl.rounding_mode = instruction_i[14 : 12];
            result_o.instruction.fp_ctrl.uses_rounding = 1'b1;
            result_o.instruction.fp_ctrl.writes_fflags = 1'b1;

            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = instruction_i[14 : 12] == 3'd7;
        end
        // FCVT.S.L
        if ((instruction_i & 32'hfff0007f) == 32'hd0200053 &&
            (instruction_i[14 : 12] <= 3'd4 || instruction_i[14 : 12] == 3'd7)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_FCVT_S_L;
            result_o.instruction.exec_class = EXEC_FP;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_FP;

            result_o.instruction.dst = operand(REG_FP, instruction_i[11 : 7]);
            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);

            result_o.instruction.fp_ctrl.format = instruction_i[26 : 25];
            result_o.instruction.fp_ctrl.source_format = instruction_i[26 : 25];
            result_o.instruction.fp_ctrl.integer_format = instruction_i[21 : 20];
            result_o.instruction.fp_ctrl.rounding_mode = instruction_i[14 : 12];
            result_o.instruction.fp_ctrl.uses_rounding = 1'b1;
            result_o.instruction.fp_ctrl.writes_fflags = 1'b1;

            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = instruction_i[14 : 12] == 3'd7;
        end
        // FCVT.S.LU
        if ((instruction_i & 32'hfff0007f) == 32'hd0300053 &&
            (instruction_i[14 : 12] <= 3'd4 || instruction_i[14 : 12] == 3'd7)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_FCVT_S_LU;
            result_o.instruction.exec_class = EXEC_FP;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_FP;

            result_o.instruction.dst = operand(REG_FP, instruction_i[11 : 7]);
            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);

            result_o.instruction.fp_ctrl.format = instruction_i[26 : 25];
            result_o.instruction.fp_ctrl.source_format = instruction_i[26 : 25];
            result_o.instruction.fp_ctrl.integer_format = instruction_i[21 : 20];
            result_o.instruction.fp_ctrl.rounding_mode = instruction_i[14 : 12];
            result_o.instruction.fp_ctrl.uses_rounding = 1'b1;
            result_o.instruction.fp_ctrl.writes_fflags = 1'b1;

            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = instruction_i[14 : 12] == 3'd7;
        end
        // FMADD.D
        if ((instruction_i & 32'h0600007f) == 32'h02000043 &&
            (instruction_i[14 : 12] <= 3'd4 || instruction_i[14 : 12] == 3'd7)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_FMADD_D;
            result_o.instruction.exec_class = EXEC_FP;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_FP;

            result_o.instruction.dst = operand(REG_FP, instruction_i[11 : 7]);
            result_o.instruction.src[0] = operand(REG_FP, instruction_i[19 : 15]);
            result_o.instruction.src[1] = operand(REG_FP, instruction_i[24 : 20]);
            result_o.instruction.src[2] = operand(REG_FP, instruction_i[31 : 27]);

            result_o.instruction.fp_ctrl.format = instruction_i[26 : 25];
            result_o.instruction.fp_ctrl.source_format = instruction_i[26 : 25];
            result_o.instruction.fp_ctrl.integer_format = instruction_i[21 : 20];
            result_o.instruction.fp_ctrl.rounding_mode = instruction_i[14 : 12];
            result_o.instruction.fp_ctrl.uses_rounding = 1'b1;
            result_o.instruction.fp_ctrl.writes_fflags = 1'b1;

            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = instruction_i[14 : 12] == 3'd7;
        end
        // FMSUB.D
        if ((instruction_i & 32'h0600007f) == 32'h02000047 &&
            (instruction_i[14 : 12] <= 3'd4 || instruction_i[14 : 12] == 3'd7)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_FMSUB_D;
            result_o.instruction.exec_class = EXEC_FP;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_FP;

            result_o.instruction.dst = operand(REG_FP, instruction_i[11 : 7]);
            result_o.instruction.src[0] = operand(REG_FP, instruction_i[19 : 15]);
            result_o.instruction.src[1] = operand(REG_FP, instruction_i[24 : 20]);
            result_o.instruction.src[2] = operand(REG_FP, instruction_i[31 : 27]);

            result_o.instruction.fp_ctrl.format = instruction_i[26 : 25];
            result_o.instruction.fp_ctrl.source_format = instruction_i[26 : 25];
            result_o.instruction.fp_ctrl.integer_format = instruction_i[21 : 20];
            result_o.instruction.fp_ctrl.rounding_mode = instruction_i[14 : 12];
            result_o.instruction.fp_ctrl.uses_rounding = 1'b1;
            result_o.instruction.fp_ctrl.writes_fflags = 1'b1;

            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = instruction_i[14 : 12] == 3'd7;
        end
        // FNMSUB.D
        if ((instruction_i & 32'h0600007f) == 32'h0200004b &&
            (instruction_i[14 : 12] <= 3'd4 || instruction_i[14 : 12] == 3'd7)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_FNMSUB_D;
            result_o.instruction.exec_class = EXEC_FP;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_FP;

            result_o.instruction.dst = operand(REG_FP, instruction_i[11 : 7]);
            result_o.instruction.src[0] = operand(REG_FP, instruction_i[19 : 15]);
            result_o.instruction.src[1] = operand(REG_FP, instruction_i[24 : 20]);
            result_o.instruction.src[2] = operand(REG_FP, instruction_i[31 : 27]);

            result_o.instruction.fp_ctrl.format = instruction_i[26 : 25];
            result_o.instruction.fp_ctrl.source_format = instruction_i[26 : 25];
            result_o.instruction.fp_ctrl.integer_format = instruction_i[21 : 20];
            result_o.instruction.fp_ctrl.rounding_mode = instruction_i[14 : 12];
            result_o.instruction.fp_ctrl.uses_rounding = 1'b1;
            result_o.instruction.fp_ctrl.writes_fflags = 1'b1;

            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = instruction_i[14 : 12] == 3'd7;
        end
        // FNMADD.D
        if ((instruction_i & 32'h0600007f) == 32'h0200004f &&
            (instruction_i[14 : 12] <= 3'd4 || instruction_i[14 : 12] == 3'd7)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_FNMADD_D;
            result_o.instruction.exec_class = EXEC_FP;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_FP;

            result_o.instruction.dst = operand(REG_FP, instruction_i[11 : 7]);
            result_o.instruction.src[0] = operand(REG_FP, instruction_i[19 : 15]);
            result_o.instruction.src[1] = operand(REG_FP, instruction_i[24 : 20]);
            result_o.instruction.src[2] = operand(REG_FP, instruction_i[31 : 27]);

            result_o.instruction.fp_ctrl.format = instruction_i[26 : 25];
            result_o.instruction.fp_ctrl.source_format = instruction_i[26 : 25];
            result_o.instruction.fp_ctrl.integer_format = instruction_i[21 : 20];
            result_o.instruction.fp_ctrl.rounding_mode = instruction_i[14 : 12];
            result_o.instruction.fp_ctrl.uses_rounding = 1'b1;
            result_o.instruction.fp_ctrl.writes_fflags = 1'b1;

            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = instruction_i[14 : 12] == 3'd7;
        end
        // FADD.D
        if ((instruction_i & 32'hfe00007f) == 32'h02000053 &&
            (instruction_i[14 : 12] <= 3'd4 || instruction_i[14 : 12] == 3'd7)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_FADD_D;
            result_o.instruction.exec_class = EXEC_FP;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_FP;

            result_o.instruction.dst = operand(REG_FP, instruction_i[11 : 7]);
            result_o.instruction.src[0] = operand(REG_FP, instruction_i[19 : 15]);
            result_o.instruction.src[1] = operand(REG_FP, instruction_i[24 : 20]);

            result_o.instruction.fp_ctrl.format = instruction_i[26 : 25];
            result_o.instruction.fp_ctrl.source_format = instruction_i[26 : 25];
            result_o.instruction.fp_ctrl.integer_format = instruction_i[21 : 20];
            result_o.instruction.fp_ctrl.rounding_mode = instruction_i[14 : 12];
            result_o.instruction.fp_ctrl.uses_rounding = 1'b1;
            result_o.instruction.fp_ctrl.writes_fflags = 1'b1;

            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = instruction_i[14 : 12] == 3'd7;
        end
        // FSUB.D
        if ((instruction_i & 32'hfe00007f) == 32'h0a000053 &&
            (instruction_i[14 : 12] <= 3'd4 || instruction_i[14 : 12] == 3'd7)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_FSUB_D;
            result_o.instruction.exec_class = EXEC_FP;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_FP;

            result_o.instruction.dst = operand(REG_FP, instruction_i[11 : 7]);
            result_o.instruction.src[0] = operand(REG_FP, instruction_i[19 : 15]);
            result_o.instruction.src[1] = operand(REG_FP, instruction_i[24 : 20]);

            result_o.instruction.fp_ctrl.format = instruction_i[26 : 25];
            result_o.instruction.fp_ctrl.source_format = instruction_i[26 : 25];
            result_o.instruction.fp_ctrl.integer_format = instruction_i[21 : 20];
            result_o.instruction.fp_ctrl.rounding_mode = instruction_i[14 : 12];
            result_o.instruction.fp_ctrl.uses_rounding = 1'b1;
            result_o.instruction.fp_ctrl.writes_fflags = 1'b1;

            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = instruction_i[14 : 12] == 3'd7;
        end
        // FMUL.D
        if ((instruction_i & 32'hfe00007f) == 32'h12000053 &&
            (instruction_i[14 : 12] <= 3'd4 || instruction_i[14 : 12] == 3'd7)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_FMUL_D;
            result_o.instruction.exec_class = EXEC_FP;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_FP;

            result_o.instruction.dst = operand(REG_FP, instruction_i[11 : 7]);
            result_o.instruction.src[0] = operand(REG_FP, instruction_i[19 : 15]);
            result_o.instruction.src[1] = operand(REG_FP, instruction_i[24 : 20]);

            result_o.instruction.fp_ctrl.format = instruction_i[26 : 25];
            result_o.instruction.fp_ctrl.source_format = instruction_i[26 : 25];
            result_o.instruction.fp_ctrl.integer_format = instruction_i[21 : 20];
            result_o.instruction.fp_ctrl.rounding_mode = instruction_i[14 : 12];
            result_o.instruction.fp_ctrl.uses_rounding = 1'b1;
            result_o.instruction.fp_ctrl.writes_fflags = 1'b1;

            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = instruction_i[14 : 12] == 3'd7;
        end
        // FDIV.D
        if ((instruction_i & 32'hfe00007f) == 32'h1a000053 &&
            (instruction_i[14 : 12] <= 3'd4 || instruction_i[14 : 12] == 3'd7)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_FDIV_D;
            result_o.instruction.exec_class = EXEC_FP;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_FP;

            result_o.instruction.dst = operand(REG_FP, instruction_i[11 : 7]);
            result_o.instruction.src[0] = operand(REG_FP, instruction_i[19 : 15]);
            result_o.instruction.src[1] = operand(REG_FP, instruction_i[24 : 20]);

            result_o.instruction.fp_ctrl.format = instruction_i[26 : 25];
            result_o.instruction.fp_ctrl.source_format = instruction_i[26 : 25];
            result_o.instruction.fp_ctrl.integer_format = instruction_i[21 : 20];
            result_o.instruction.fp_ctrl.rounding_mode = instruction_i[14 : 12];
            result_o.instruction.fp_ctrl.uses_rounding = 1'b1;
            result_o.instruction.fp_ctrl.writes_fflags = 1'b1;

            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = instruction_i[14 : 12] == 3'd7;
        end
        // FSQRT.D
        if ((instruction_i & 32'hfff0007f) == 32'h5a000053 &&
            (instruction_i[14 : 12] <= 3'd4 || instruction_i[14 : 12] == 3'd7)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_FSQRT_D;
            result_o.instruction.exec_class = EXEC_FP;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_FP;

            result_o.instruction.dst = operand(REG_FP, instruction_i[11 : 7]);
            result_o.instruction.src[0] = operand(REG_FP, instruction_i[19 : 15]);

            result_o.instruction.fp_ctrl.format = instruction_i[26 : 25];
            result_o.instruction.fp_ctrl.source_format = instruction_i[26 : 25];
            result_o.instruction.fp_ctrl.integer_format = instruction_i[21 : 20];
            result_o.instruction.fp_ctrl.rounding_mode = instruction_i[14 : 12];
            result_o.instruction.fp_ctrl.uses_rounding = 1'b1;
            result_o.instruction.fp_ctrl.writes_fflags = 1'b1;

            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = instruction_i[14 : 12] == 3'd7;
        end
        // FSGNJ.D
        if ((instruction_i & 32'hfe00707f) == 32'h22000053) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_FSGNJ_D;
            result_o.instruction.exec_class = EXEC_FP;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_FP;

            result_o.instruction.dst = operand(REG_FP, instruction_i[11 : 7]);
            result_o.instruction.src[0] = operand(REG_FP, instruction_i[19 : 15]);
            result_o.instruction.src[1] = operand(REG_FP, instruction_i[24 : 20]);

            result_o.instruction.fp_ctrl.format = instruction_i[26 : 25];
            result_o.instruction.fp_ctrl.source_format = instruction_i[26 : 25];
            result_o.instruction.fp_ctrl.integer_format = instruction_i[21 : 20];
            result_o.instruction.fp_ctrl.rounding_mode = instruction_i[14 : 12];
            result_o.instruction.fp_ctrl.uses_rounding = 1'b0;
            result_o.instruction.fp_ctrl.writes_fflags = 1'b0;

            result_o.instruction.state_dependencies.fs = 1'b1;
        end
        // FSGNJN.D
        if ((instruction_i & 32'hfe00707f) == 32'h22001053) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_FSGNJN_D;
            result_o.instruction.exec_class = EXEC_FP;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_FP;

            result_o.instruction.dst = operand(REG_FP, instruction_i[11 : 7]);
            result_o.instruction.src[0] = operand(REG_FP, instruction_i[19 : 15]);
            result_o.instruction.src[1] = operand(REG_FP, instruction_i[24 : 20]);

            result_o.instruction.fp_ctrl.format = instruction_i[26 : 25];
            result_o.instruction.fp_ctrl.source_format = instruction_i[26 : 25];
            result_o.instruction.fp_ctrl.integer_format = instruction_i[21 : 20];
            result_o.instruction.fp_ctrl.rounding_mode = instruction_i[14 : 12];
            result_o.instruction.fp_ctrl.uses_rounding = 1'b0;
            result_o.instruction.fp_ctrl.writes_fflags = 1'b0;

            result_o.instruction.state_dependencies.fs = 1'b1;
        end
        // FSGNJX.D
        if ((instruction_i & 32'hfe00707f) == 32'h22002053) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_FSGNJX_D;
            result_o.instruction.exec_class = EXEC_FP;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_FP;

            result_o.instruction.dst = operand(REG_FP, instruction_i[11 : 7]);
            result_o.instruction.src[0] = operand(REG_FP, instruction_i[19 : 15]);
            result_o.instruction.src[1] = operand(REG_FP, instruction_i[24 : 20]);

            result_o.instruction.fp_ctrl.format = instruction_i[26 : 25];
            result_o.instruction.fp_ctrl.source_format = instruction_i[26 : 25];
            result_o.instruction.fp_ctrl.integer_format = instruction_i[21 : 20];
            result_o.instruction.fp_ctrl.rounding_mode = instruction_i[14 : 12];
            result_o.instruction.fp_ctrl.uses_rounding = 1'b0;
            result_o.instruction.fp_ctrl.writes_fflags = 1'b0;

            result_o.instruction.state_dependencies.fs = 1'b1;
        end
        // FMIN.D
        if ((instruction_i & 32'hfe00707f) == 32'h2a000053) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_FMIN_D;
            result_o.instruction.exec_class = EXEC_FP;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_FP;

            result_o.instruction.dst = operand(REG_FP, instruction_i[11 : 7]);
            result_o.instruction.src[0] = operand(REG_FP, instruction_i[19 : 15]);
            result_o.instruction.src[1] = operand(REG_FP, instruction_i[24 : 20]);

            result_o.instruction.fp_ctrl.format = instruction_i[26 : 25];
            result_o.instruction.fp_ctrl.source_format = instruction_i[26 : 25];
            result_o.instruction.fp_ctrl.integer_format = instruction_i[21 : 20];
            result_o.instruction.fp_ctrl.rounding_mode = instruction_i[14 : 12];
            result_o.instruction.fp_ctrl.uses_rounding = 1'b0;
            result_o.instruction.fp_ctrl.writes_fflags = 1'b1;

            result_o.instruction.state_dependencies.fs = 1'b1;
        end
        // FMAX.D
        if ((instruction_i & 32'hfe00707f) == 32'h2a001053) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_FMAX_D;
            result_o.instruction.exec_class = EXEC_FP;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_FP;

            result_o.instruction.dst = operand(REG_FP, instruction_i[11 : 7]);
            result_o.instruction.src[0] = operand(REG_FP, instruction_i[19 : 15]);
            result_o.instruction.src[1] = operand(REG_FP, instruction_i[24 : 20]);

            result_o.instruction.fp_ctrl.format = instruction_i[26 : 25];
            result_o.instruction.fp_ctrl.source_format = instruction_i[26 : 25];
            result_o.instruction.fp_ctrl.integer_format = instruction_i[21 : 20];
            result_o.instruction.fp_ctrl.rounding_mode = instruction_i[14 : 12];
            result_o.instruction.fp_ctrl.uses_rounding = 1'b0;
            result_o.instruction.fp_ctrl.writes_fflags = 1'b1;

            result_o.instruction.state_dependencies.fs = 1'b1;
        end
        // FCVT.S.D
        if ((instruction_i & 32'hfff0007f) == 32'h40100053 &&
            (instruction_i[14 : 12] <= 3'd4 || instruction_i[14 : 12] == 3'd7)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_FCVT_S_D;
            result_o.instruction.exec_class = EXEC_FP;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_FP;

            result_o.instruction.dst = operand(REG_FP, instruction_i[11 : 7]);
            result_o.instruction.src[0] = operand(REG_FP, instruction_i[19 : 15]);

            result_o.instruction.fp_ctrl.format = instruction_i[26 : 25];
            result_o.instruction.fp_ctrl.source_format = instruction_i[21 : 20];
            result_o.instruction.fp_ctrl.integer_format = instruction_i[21 : 20];
            result_o.instruction.fp_ctrl.rounding_mode = instruction_i[14 : 12];
            result_o.instruction.fp_ctrl.uses_rounding = 1'b1;
            result_o.instruction.fp_ctrl.writes_fflags = 1'b1;

            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = instruction_i[14 : 12] == 3'd7;
        end
        // FCVT.D.S
        if ((instruction_i & 32'hfff0007f) == 32'h42000053 &&
            (instruction_i[14 : 12] <= 3'd4 || instruction_i[14 : 12] == 3'd7)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_FCVT_D_S;
            result_o.instruction.exec_class = EXEC_FP;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_FP;

            result_o.instruction.dst = operand(REG_FP, instruction_i[11 : 7]);
            result_o.instruction.src[0] = operand(REG_FP, instruction_i[19 : 15]);

            result_o.instruction.fp_ctrl.format = instruction_i[26 : 25];
            result_o.instruction.fp_ctrl.source_format = instruction_i[21 : 20];
            result_o.instruction.fp_ctrl.integer_format = instruction_i[21 : 20];
            result_o.instruction.fp_ctrl.rounding_mode = instruction_i[14 : 12];
            result_o.instruction.fp_ctrl.uses_rounding = 1'b1;
            result_o.instruction.fp_ctrl.writes_fflags = 1'b1;

            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = instruction_i[14 : 12] == 3'd7;
        end
        // FEQ.D
        if ((instruction_i & 32'hfe00707f) == 32'ha2002053) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_FEQ_D;
            result_o.instruction.exec_class = EXEC_FP;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_FP;

            result_o.instruction.dst = operand(REG_INT, instruction_i[11 : 7]);
            result_o.instruction.src[0] = operand(REG_FP, instruction_i[19 : 15]);
            result_o.instruction.src[1] = operand(REG_FP, instruction_i[24 : 20]);

            result_o.instruction.fp_ctrl.format = instruction_i[26 : 25];
            result_o.instruction.fp_ctrl.source_format = instruction_i[26 : 25];
            result_o.instruction.fp_ctrl.integer_format = instruction_i[21 : 20];
            result_o.instruction.fp_ctrl.rounding_mode = instruction_i[14 : 12];
            result_o.instruction.fp_ctrl.uses_rounding = 1'b0;
            result_o.instruction.fp_ctrl.writes_fflags = 1'b1;

            result_o.instruction.state_dependencies.fs = 1'b1;
        end
        // FLT.D
        if ((instruction_i & 32'hfe00707f) == 32'ha2001053) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_FLT_D;
            result_o.instruction.exec_class = EXEC_FP;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_FP;

            result_o.instruction.dst = operand(REG_INT, instruction_i[11 : 7]);
            result_o.instruction.src[0] = operand(REG_FP, instruction_i[19 : 15]);
            result_o.instruction.src[1] = operand(REG_FP, instruction_i[24 : 20]);

            result_o.instruction.fp_ctrl.format = instruction_i[26 : 25];
            result_o.instruction.fp_ctrl.source_format = instruction_i[26 : 25];
            result_o.instruction.fp_ctrl.integer_format = instruction_i[21 : 20];
            result_o.instruction.fp_ctrl.rounding_mode = instruction_i[14 : 12];
            result_o.instruction.fp_ctrl.uses_rounding = 1'b0;
            result_o.instruction.fp_ctrl.writes_fflags = 1'b1;

            result_o.instruction.state_dependencies.fs = 1'b1;
        end
        // FLE.D
        if ((instruction_i & 32'hfe00707f) == 32'ha2000053) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_FLE_D;
            result_o.instruction.exec_class = EXEC_FP;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_FP;

            result_o.instruction.dst = operand(REG_INT, instruction_i[11 : 7]);
            result_o.instruction.src[0] = operand(REG_FP, instruction_i[19 : 15]);
            result_o.instruction.src[1] = operand(REG_FP, instruction_i[24 : 20]);

            result_o.instruction.fp_ctrl.format = instruction_i[26 : 25];
            result_o.instruction.fp_ctrl.source_format = instruction_i[26 : 25];
            result_o.instruction.fp_ctrl.integer_format = instruction_i[21 : 20];
            result_o.instruction.fp_ctrl.rounding_mode = instruction_i[14 : 12];
            result_o.instruction.fp_ctrl.uses_rounding = 1'b0;
            result_o.instruction.fp_ctrl.writes_fflags = 1'b1;

            result_o.instruction.state_dependencies.fs = 1'b1;
        end
        // FCLASS.D
        if ((instruction_i & 32'hfff0707f) == 32'he2001053) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_FCLASS_D;
            result_o.instruction.exec_class = EXEC_FP;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_FP;

            result_o.instruction.dst = operand(REG_INT, instruction_i[11 : 7]);
            result_o.instruction.src[0] = operand(REG_FP, instruction_i[19 : 15]);

            result_o.instruction.fp_ctrl.format = instruction_i[26 : 25];
            result_o.instruction.fp_ctrl.source_format = instruction_i[26 : 25];
            result_o.instruction.fp_ctrl.integer_format = instruction_i[21 : 20];
            result_o.instruction.fp_ctrl.rounding_mode = instruction_i[14 : 12];
            result_o.instruction.fp_ctrl.uses_rounding = 1'b0;
            result_o.instruction.fp_ctrl.writes_fflags = 1'b0;

            result_o.instruction.state_dependencies.fs = 1'b1;
        end
        // FCVT.W.D
        if ((instruction_i & 32'hfff0007f) == 32'hc2000053 &&
            (instruction_i[14 : 12] <= 3'd4 || instruction_i[14 : 12] == 3'd7)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_FCVT_W_D;
            result_o.instruction.exec_class = EXEC_FP;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_FP;

            result_o.instruction.dst = operand(REG_INT, instruction_i[11 : 7]);
            result_o.instruction.src[0] = operand(REG_FP, instruction_i[19 : 15]);

            result_o.instruction.fp_ctrl.format = instruction_i[26 : 25];
            result_o.instruction.fp_ctrl.source_format = instruction_i[26 : 25];
            result_o.instruction.fp_ctrl.integer_format = instruction_i[21 : 20];
            result_o.instruction.fp_ctrl.rounding_mode = instruction_i[14 : 12];
            result_o.instruction.fp_ctrl.uses_rounding = 1'b1;
            result_o.instruction.fp_ctrl.writes_fflags = 1'b1;

            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = instruction_i[14 : 12] == 3'd7;
        end
        // FCVT.WU.D
        if ((instruction_i & 32'hfff0007f) == 32'hc2100053 &&
            (instruction_i[14 : 12] <= 3'd4 || instruction_i[14 : 12] == 3'd7)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_FCVT_WU_D;
            result_o.instruction.exec_class = EXEC_FP;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_FP;

            result_o.instruction.dst = operand(REG_INT, instruction_i[11 : 7]);
            result_o.instruction.src[0] = operand(REG_FP, instruction_i[19 : 15]);

            result_o.instruction.fp_ctrl.format = instruction_i[26 : 25];
            result_o.instruction.fp_ctrl.source_format = instruction_i[26 : 25];
            result_o.instruction.fp_ctrl.integer_format = instruction_i[21 : 20];
            result_o.instruction.fp_ctrl.rounding_mode = instruction_i[14 : 12];
            result_o.instruction.fp_ctrl.uses_rounding = 1'b1;
            result_o.instruction.fp_ctrl.writes_fflags = 1'b1;

            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = instruction_i[14 : 12] == 3'd7;
        end
        // FCVT.D.W
        if ((instruction_i & 32'hfff0007f) == 32'hd2000053 &&
            (instruction_i[14 : 12] <= 3'd4 || instruction_i[14 : 12] == 3'd7)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_FCVT_D_W;
            result_o.instruction.exec_class = EXEC_FP;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_FP;

            result_o.instruction.dst = operand(REG_FP, instruction_i[11 : 7]);
            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);

            result_o.instruction.fp_ctrl.format = instruction_i[26 : 25];
            result_o.instruction.fp_ctrl.source_format = instruction_i[26 : 25];
            result_o.instruction.fp_ctrl.integer_format = instruction_i[21 : 20];
            result_o.instruction.fp_ctrl.rounding_mode = instruction_i[14 : 12];
            result_o.instruction.fp_ctrl.uses_rounding = 1'b1;
            result_o.instruction.fp_ctrl.writes_fflags = 1'b1;

            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = instruction_i[14 : 12] == 3'd7;
        end
        // FCVT.D.WU
        if ((instruction_i & 32'hfff0007f) == 32'hd2100053 &&
            (instruction_i[14 : 12] <= 3'd4 || instruction_i[14 : 12] == 3'd7)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_FCVT_D_WU;
            result_o.instruction.exec_class = EXEC_FP;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_FP;

            result_o.instruction.dst = operand(REG_FP, instruction_i[11 : 7]);
            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);

            result_o.instruction.fp_ctrl.format = instruction_i[26 : 25];
            result_o.instruction.fp_ctrl.source_format = instruction_i[26 : 25];
            result_o.instruction.fp_ctrl.integer_format = instruction_i[21 : 20];
            result_o.instruction.fp_ctrl.rounding_mode = instruction_i[14 : 12];
            result_o.instruction.fp_ctrl.uses_rounding = 1'b1;
            result_o.instruction.fp_ctrl.writes_fflags = 1'b1;

            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = instruction_i[14 : 12] == 3'd7;
        end
        // FMADD.S
        if ((instruction_i & 32'h0600007f) == 32'h00000043 &&
            (instruction_i[14 : 12] <= 3'd4 || instruction_i[14 : 12] == 3'd7)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_FMADD_S;
            result_o.instruction.exec_class = EXEC_FP;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_FP;

            result_o.instruction.dst = operand(REG_FP, instruction_i[11 : 7]);
            result_o.instruction.src[0] = operand(REG_FP, instruction_i[19 : 15]);
            result_o.instruction.src[1] = operand(REG_FP, instruction_i[24 : 20]);
            result_o.instruction.src[2] = operand(REG_FP, instruction_i[31 : 27]);

            result_o.instruction.fp_ctrl.format = instruction_i[26 : 25];
            result_o.instruction.fp_ctrl.source_format = instruction_i[26 : 25];
            result_o.instruction.fp_ctrl.integer_format = instruction_i[21 : 20];
            result_o.instruction.fp_ctrl.rounding_mode = instruction_i[14 : 12];
            result_o.instruction.fp_ctrl.uses_rounding = 1'b1;
            result_o.instruction.fp_ctrl.writes_fflags = 1'b1;

            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = instruction_i[14 : 12] == 3'd7;
        end
        // FMSUB.S
        if ((instruction_i & 32'h0600007f) == 32'h00000047 &&
            (instruction_i[14 : 12] <= 3'd4 || instruction_i[14 : 12] == 3'd7)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_FMSUB_S;
            result_o.instruction.exec_class = EXEC_FP;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_FP;

            result_o.instruction.dst = operand(REG_FP, instruction_i[11 : 7]);
            result_o.instruction.src[0] = operand(REG_FP, instruction_i[19 : 15]);
            result_o.instruction.src[1] = operand(REG_FP, instruction_i[24 : 20]);
            result_o.instruction.src[2] = operand(REG_FP, instruction_i[31 : 27]);

            result_o.instruction.fp_ctrl.format = instruction_i[26 : 25];
            result_o.instruction.fp_ctrl.source_format = instruction_i[26 : 25];
            result_o.instruction.fp_ctrl.integer_format = instruction_i[21 : 20];
            result_o.instruction.fp_ctrl.rounding_mode = instruction_i[14 : 12];
            result_o.instruction.fp_ctrl.uses_rounding = 1'b1;
            result_o.instruction.fp_ctrl.writes_fflags = 1'b1;

            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = instruction_i[14 : 12] == 3'd7;
        end
        // FNMSUB.S
        if ((instruction_i & 32'h0600007f) == 32'h0000004b &&
            (instruction_i[14 : 12] <= 3'd4 || instruction_i[14 : 12] == 3'd7)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_FNMSUB_S;
            result_o.instruction.exec_class = EXEC_FP;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_FP;

            result_o.instruction.dst = operand(REG_FP, instruction_i[11 : 7]);
            result_o.instruction.src[0] = operand(REG_FP, instruction_i[19 : 15]);
            result_o.instruction.src[1] = operand(REG_FP, instruction_i[24 : 20]);
            result_o.instruction.src[2] = operand(REG_FP, instruction_i[31 : 27]);

            result_o.instruction.fp_ctrl.format = instruction_i[26 : 25];
            result_o.instruction.fp_ctrl.source_format = instruction_i[26 : 25];
            result_o.instruction.fp_ctrl.integer_format = instruction_i[21 : 20];
            result_o.instruction.fp_ctrl.rounding_mode = instruction_i[14 : 12];
            result_o.instruction.fp_ctrl.uses_rounding = 1'b1;
            result_o.instruction.fp_ctrl.writes_fflags = 1'b1;

            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = instruction_i[14 : 12] == 3'd7;
        end
        // FNMADD.S
        if ((instruction_i & 32'h0600007f) == 32'h0000004f &&
            (instruction_i[14 : 12] <= 3'd4 || instruction_i[14 : 12] == 3'd7)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_FNMADD_S;
            result_o.instruction.exec_class = EXEC_FP;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_FP;

            result_o.instruction.dst = operand(REG_FP, instruction_i[11 : 7]);
            result_o.instruction.src[0] = operand(REG_FP, instruction_i[19 : 15]);
            result_o.instruction.src[1] = operand(REG_FP, instruction_i[24 : 20]);
            result_o.instruction.src[2] = operand(REG_FP, instruction_i[31 : 27]);

            result_o.instruction.fp_ctrl.format = instruction_i[26 : 25];
            result_o.instruction.fp_ctrl.source_format = instruction_i[26 : 25];
            result_o.instruction.fp_ctrl.integer_format = instruction_i[21 : 20];
            result_o.instruction.fp_ctrl.rounding_mode = instruction_i[14 : 12];
            result_o.instruction.fp_ctrl.uses_rounding = 1'b1;
            result_o.instruction.fp_ctrl.writes_fflags = 1'b1;

            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = instruction_i[14 : 12] == 3'd7;
        end
        // FADD.S
        if ((instruction_i & 32'hfe00007f) == 32'h00000053 &&
            (instruction_i[14 : 12] <= 3'd4 || instruction_i[14 : 12] == 3'd7)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_FADD_S;
            result_o.instruction.exec_class = EXEC_FP;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_FP;

            result_o.instruction.dst = operand(REG_FP, instruction_i[11 : 7]);
            result_o.instruction.src[0] = operand(REG_FP, instruction_i[19 : 15]);
            result_o.instruction.src[1] = operand(REG_FP, instruction_i[24 : 20]);

            result_o.instruction.fp_ctrl.format = instruction_i[26 : 25];
            result_o.instruction.fp_ctrl.source_format = instruction_i[26 : 25];
            result_o.instruction.fp_ctrl.integer_format = instruction_i[21 : 20];
            result_o.instruction.fp_ctrl.rounding_mode = instruction_i[14 : 12];
            result_o.instruction.fp_ctrl.uses_rounding = 1'b1;
            result_o.instruction.fp_ctrl.writes_fflags = 1'b1;

            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = instruction_i[14 : 12] == 3'd7;
        end
        // FSUB.S
        if ((instruction_i & 32'hfe00007f) == 32'h08000053 &&
            (instruction_i[14 : 12] <= 3'd4 || instruction_i[14 : 12] == 3'd7)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_FSUB_S;
            result_o.instruction.exec_class = EXEC_FP;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_FP;

            result_o.instruction.dst = operand(REG_FP, instruction_i[11 : 7]);
            result_o.instruction.src[0] = operand(REG_FP, instruction_i[19 : 15]);
            result_o.instruction.src[1] = operand(REG_FP, instruction_i[24 : 20]);

            result_o.instruction.fp_ctrl.format = instruction_i[26 : 25];
            result_o.instruction.fp_ctrl.source_format = instruction_i[26 : 25];
            result_o.instruction.fp_ctrl.integer_format = instruction_i[21 : 20];
            result_o.instruction.fp_ctrl.rounding_mode = instruction_i[14 : 12];
            result_o.instruction.fp_ctrl.uses_rounding = 1'b1;
            result_o.instruction.fp_ctrl.writes_fflags = 1'b1;

            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = instruction_i[14 : 12] == 3'd7;
        end
        // FMUL.S
        if ((instruction_i & 32'hfe00007f) == 32'h10000053 &&
            (instruction_i[14 : 12] <= 3'd4 || instruction_i[14 : 12] == 3'd7)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_FMUL_S;
            result_o.instruction.exec_class = EXEC_FP;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_FP;

            result_o.instruction.dst = operand(REG_FP, instruction_i[11 : 7]);
            result_o.instruction.src[0] = operand(REG_FP, instruction_i[19 : 15]);
            result_o.instruction.src[1] = operand(REG_FP, instruction_i[24 : 20]);

            result_o.instruction.fp_ctrl.format = instruction_i[26 : 25];
            result_o.instruction.fp_ctrl.source_format = instruction_i[26 : 25];
            result_o.instruction.fp_ctrl.integer_format = instruction_i[21 : 20];
            result_o.instruction.fp_ctrl.rounding_mode = instruction_i[14 : 12];
            result_o.instruction.fp_ctrl.uses_rounding = 1'b1;
            result_o.instruction.fp_ctrl.writes_fflags = 1'b1;

            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = instruction_i[14 : 12] == 3'd7;
        end
        // FDIV.S
        if ((instruction_i & 32'hfe00007f) == 32'h18000053 &&
            (instruction_i[14 : 12] <= 3'd4 || instruction_i[14 : 12] == 3'd7)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_FDIV_S;
            result_o.instruction.exec_class = EXEC_FP;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_FP;

            result_o.instruction.dst = operand(REG_FP, instruction_i[11 : 7]);
            result_o.instruction.src[0] = operand(REG_FP, instruction_i[19 : 15]);
            result_o.instruction.src[1] = operand(REG_FP, instruction_i[24 : 20]);

            result_o.instruction.fp_ctrl.format = instruction_i[26 : 25];
            result_o.instruction.fp_ctrl.source_format = instruction_i[26 : 25];
            result_o.instruction.fp_ctrl.integer_format = instruction_i[21 : 20];
            result_o.instruction.fp_ctrl.rounding_mode = instruction_i[14 : 12];
            result_o.instruction.fp_ctrl.uses_rounding = 1'b1;
            result_o.instruction.fp_ctrl.writes_fflags = 1'b1;

            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = instruction_i[14 : 12] == 3'd7;
        end
        // FSQRT.S
        if ((instruction_i & 32'hfff0007f) == 32'h58000053 &&
            (instruction_i[14 : 12] <= 3'd4 || instruction_i[14 : 12] == 3'd7)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_FSQRT_S;
            result_o.instruction.exec_class = EXEC_FP;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_FP;

            result_o.instruction.dst = operand(REG_FP, instruction_i[11 : 7]);
            result_o.instruction.src[0] = operand(REG_FP, instruction_i[19 : 15]);

            result_o.instruction.fp_ctrl.format = instruction_i[26 : 25];
            result_o.instruction.fp_ctrl.source_format = instruction_i[26 : 25];
            result_o.instruction.fp_ctrl.integer_format = instruction_i[21 : 20];
            result_o.instruction.fp_ctrl.rounding_mode = instruction_i[14 : 12];
            result_o.instruction.fp_ctrl.uses_rounding = 1'b1;
            result_o.instruction.fp_ctrl.writes_fflags = 1'b1;

            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = instruction_i[14 : 12] == 3'd7;
        end
        // FSGNJ.S
        if ((instruction_i & 32'hfe00707f) == 32'h20000053) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_FSGNJ_S;
            result_o.instruction.exec_class = EXEC_FP;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_FP;

            result_o.instruction.dst = operand(REG_FP, instruction_i[11 : 7]);
            result_o.instruction.src[0] = operand(REG_FP, instruction_i[19 : 15]);
            result_o.instruction.src[1] = operand(REG_FP, instruction_i[24 : 20]);

            result_o.instruction.fp_ctrl.format = instruction_i[26 : 25];
            result_o.instruction.fp_ctrl.source_format = instruction_i[26 : 25];
            result_o.instruction.fp_ctrl.integer_format = instruction_i[21 : 20];
            result_o.instruction.fp_ctrl.rounding_mode = instruction_i[14 : 12];
            result_o.instruction.fp_ctrl.uses_rounding = 1'b0;
            result_o.instruction.fp_ctrl.writes_fflags = 1'b0;

            result_o.instruction.state_dependencies.fs = 1'b1;
        end
        // FSGNJN.S
        if ((instruction_i & 32'hfe00707f) == 32'h20001053) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_FSGNJN_S;
            result_o.instruction.exec_class = EXEC_FP;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_FP;

            result_o.instruction.dst = operand(REG_FP, instruction_i[11 : 7]);
            result_o.instruction.src[0] = operand(REG_FP, instruction_i[19 : 15]);
            result_o.instruction.src[1] = operand(REG_FP, instruction_i[24 : 20]);

            result_o.instruction.fp_ctrl.format = instruction_i[26 : 25];
            result_o.instruction.fp_ctrl.source_format = instruction_i[26 : 25];
            result_o.instruction.fp_ctrl.integer_format = instruction_i[21 : 20];
            result_o.instruction.fp_ctrl.rounding_mode = instruction_i[14 : 12];
            result_o.instruction.fp_ctrl.uses_rounding = 1'b0;
            result_o.instruction.fp_ctrl.writes_fflags = 1'b0;

            result_o.instruction.state_dependencies.fs = 1'b1;
        end
        // FSGNJX.S
        if ((instruction_i & 32'hfe00707f) == 32'h20002053) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_FSGNJX_S;
            result_o.instruction.exec_class = EXEC_FP;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_FP;

            result_o.instruction.dst = operand(REG_FP, instruction_i[11 : 7]);
            result_o.instruction.src[0] = operand(REG_FP, instruction_i[19 : 15]);
            result_o.instruction.src[1] = operand(REG_FP, instruction_i[24 : 20]);

            result_o.instruction.fp_ctrl.format = instruction_i[26 : 25];
            result_o.instruction.fp_ctrl.source_format = instruction_i[26 : 25];
            result_o.instruction.fp_ctrl.integer_format = instruction_i[21 : 20];
            result_o.instruction.fp_ctrl.rounding_mode = instruction_i[14 : 12];
            result_o.instruction.fp_ctrl.uses_rounding = 1'b0;
            result_o.instruction.fp_ctrl.writes_fflags = 1'b0;

            result_o.instruction.state_dependencies.fs = 1'b1;
        end
        // FMIN.S
        if ((instruction_i & 32'hfe00707f) == 32'h28000053) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_FMIN_S;
            result_o.instruction.exec_class = EXEC_FP;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_FP;

            result_o.instruction.dst = operand(REG_FP, instruction_i[11 : 7]);
            result_o.instruction.src[0] = operand(REG_FP, instruction_i[19 : 15]);
            result_o.instruction.src[1] = operand(REG_FP, instruction_i[24 : 20]);

            result_o.instruction.fp_ctrl.format = instruction_i[26 : 25];
            result_o.instruction.fp_ctrl.source_format = instruction_i[26 : 25];
            result_o.instruction.fp_ctrl.integer_format = instruction_i[21 : 20];
            result_o.instruction.fp_ctrl.rounding_mode = instruction_i[14 : 12];
            result_o.instruction.fp_ctrl.uses_rounding = 1'b0;
            result_o.instruction.fp_ctrl.writes_fflags = 1'b1;

            result_o.instruction.state_dependencies.fs = 1'b1;
        end
        // FMAX.S
        if ((instruction_i & 32'hfe00707f) == 32'h28001053) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_FMAX_S;
            result_o.instruction.exec_class = EXEC_FP;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_FP;

            result_o.instruction.dst = operand(REG_FP, instruction_i[11 : 7]);
            result_o.instruction.src[0] = operand(REG_FP, instruction_i[19 : 15]);
            result_o.instruction.src[1] = operand(REG_FP, instruction_i[24 : 20]);

            result_o.instruction.fp_ctrl.format = instruction_i[26 : 25];
            result_o.instruction.fp_ctrl.source_format = instruction_i[26 : 25];
            result_o.instruction.fp_ctrl.integer_format = instruction_i[21 : 20];
            result_o.instruction.fp_ctrl.rounding_mode = instruction_i[14 : 12];
            result_o.instruction.fp_ctrl.uses_rounding = 1'b0;
            result_o.instruction.fp_ctrl.writes_fflags = 1'b1;

            result_o.instruction.state_dependencies.fs = 1'b1;
        end
        // FCVT.W.S
        if ((instruction_i & 32'hfff0007f) == 32'hc0000053 &&
            (instruction_i[14 : 12] <= 3'd4 || instruction_i[14 : 12] == 3'd7)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_FCVT_W_S;
            result_o.instruction.exec_class = EXEC_FP;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_FP;

            result_o.instruction.dst = operand(REG_INT, instruction_i[11 : 7]);
            result_o.instruction.src[0] = operand(REG_FP, instruction_i[19 : 15]);

            result_o.instruction.fp_ctrl.format = instruction_i[26 : 25];
            result_o.instruction.fp_ctrl.source_format = instruction_i[26 : 25];
            result_o.instruction.fp_ctrl.integer_format = instruction_i[21 : 20];
            result_o.instruction.fp_ctrl.rounding_mode = instruction_i[14 : 12];
            result_o.instruction.fp_ctrl.uses_rounding = 1'b1;
            result_o.instruction.fp_ctrl.writes_fflags = 1'b1;

            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = instruction_i[14 : 12] == 3'd7;
        end
        // FCVT.WU.S
        if ((instruction_i & 32'hfff0007f) == 32'hc0100053 &&
            (instruction_i[14 : 12] <= 3'd4 || instruction_i[14 : 12] == 3'd7)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_FCVT_WU_S;
            result_o.instruction.exec_class = EXEC_FP;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_FP;

            result_o.instruction.dst = operand(REG_INT, instruction_i[11 : 7]);
            result_o.instruction.src[0] = operand(REG_FP, instruction_i[19 : 15]);

            result_o.instruction.fp_ctrl.format = instruction_i[26 : 25];
            result_o.instruction.fp_ctrl.source_format = instruction_i[26 : 25];
            result_o.instruction.fp_ctrl.integer_format = instruction_i[21 : 20];
            result_o.instruction.fp_ctrl.rounding_mode = instruction_i[14 : 12];
            result_o.instruction.fp_ctrl.uses_rounding = 1'b1;
            result_o.instruction.fp_ctrl.writes_fflags = 1'b1;

            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = instruction_i[14 : 12] == 3'd7;
        end
        // FMV.X.W
        if ((instruction_i & 32'hfff0707f) == 32'he0000053) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_FMV_X_W;
            result_o.instruction.exec_class = EXEC_FP;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_FP;

            result_o.instruction.dst = operand(REG_INT, instruction_i[11 : 7]);
            result_o.instruction.src[0] = operand(REG_FP, instruction_i[19 : 15]);

            result_o.instruction.fp_ctrl.format = instruction_i[26 : 25];
            result_o.instruction.fp_ctrl.source_format = instruction_i[26 : 25];
            result_o.instruction.fp_ctrl.integer_format = instruction_i[21 : 20];
            result_o.instruction.fp_ctrl.rounding_mode = instruction_i[14 : 12];
            result_o.instruction.fp_ctrl.uses_rounding = 1'b0;
            result_o.instruction.fp_ctrl.writes_fflags = 1'b0;

            result_o.instruction.state_dependencies.fs = 1'b1;
        end
        // FEQ.S
        if ((instruction_i & 32'hfe00707f) == 32'ha0002053) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_FEQ_S;
            result_o.instruction.exec_class = EXEC_FP;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_FP;

            result_o.instruction.dst = operand(REG_INT, instruction_i[11 : 7]);
            result_o.instruction.src[0] = operand(REG_FP, instruction_i[19 : 15]);
            result_o.instruction.src[1] = operand(REG_FP, instruction_i[24 : 20]);

            result_o.instruction.fp_ctrl.format = instruction_i[26 : 25];
            result_o.instruction.fp_ctrl.source_format = instruction_i[26 : 25];
            result_o.instruction.fp_ctrl.integer_format = instruction_i[21 : 20];
            result_o.instruction.fp_ctrl.rounding_mode = instruction_i[14 : 12];
            result_o.instruction.fp_ctrl.uses_rounding = 1'b0;
            result_o.instruction.fp_ctrl.writes_fflags = 1'b1;

            result_o.instruction.state_dependencies.fs = 1'b1;
        end
        // FLT.S
        if ((instruction_i & 32'hfe00707f) == 32'ha0001053) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_FLT_S;
            result_o.instruction.exec_class = EXEC_FP;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_FP;

            result_o.instruction.dst = operand(REG_INT, instruction_i[11 : 7]);
            result_o.instruction.src[0] = operand(REG_FP, instruction_i[19 : 15]);
            result_o.instruction.src[1] = operand(REG_FP, instruction_i[24 : 20]);

            result_o.instruction.fp_ctrl.format = instruction_i[26 : 25];
            result_o.instruction.fp_ctrl.source_format = instruction_i[26 : 25];
            result_o.instruction.fp_ctrl.integer_format = instruction_i[21 : 20];
            result_o.instruction.fp_ctrl.rounding_mode = instruction_i[14 : 12];
            result_o.instruction.fp_ctrl.uses_rounding = 1'b0;
            result_o.instruction.fp_ctrl.writes_fflags = 1'b1;

            result_o.instruction.state_dependencies.fs = 1'b1;
        end
        // FLE.S
        if ((instruction_i & 32'hfe00707f) == 32'ha0000053) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_FLE_S;
            result_o.instruction.exec_class = EXEC_FP;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_FP;

            result_o.instruction.dst = operand(REG_INT, instruction_i[11 : 7]);
            result_o.instruction.src[0] = operand(REG_FP, instruction_i[19 : 15]);
            result_o.instruction.src[1] = operand(REG_FP, instruction_i[24 : 20]);

            result_o.instruction.fp_ctrl.format = instruction_i[26 : 25];
            result_o.instruction.fp_ctrl.source_format = instruction_i[26 : 25];
            result_o.instruction.fp_ctrl.integer_format = instruction_i[21 : 20];
            result_o.instruction.fp_ctrl.rounding_mode = instruction_i[14 : 12];
            result_o.instruction.fp_ctrl.uses_rounding = 1'b0;
            result_o.instruction.fp_ctrl.writes_fflags = 1'b1;

            result_o.instruction.state_dependencies.fs = 1'b1;
        end
        // FCLASS.S
        if ((instruction_i & 32'hfff0707f) == 32'he0001053) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_FCLASS_S;
            result_o.instruction.exec_class = EXEC_FP;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_FP;

            result_o.instruction.dst = operand(REG_INT, instruction_i[11 : 7]);
            result_o.instruction.src[0] = operand(REG_FP, instruction_i[19 : 15]);

            result_o.instruction.fp_ctrl.format = instruction_i[26 : 25];
            result_o.instruction.fp_ctrl.source_format = instruction_i[26 : 25];
            result_o.instruction.fp_ctrl.integer_format = instruction_i[21 : 20];
            result_o.instruction.fp_ctrl.rounding_mode = instruction_i[14 : 12];
            result_o.instruction.fp_ctrl.uses_rounding = 1'b0;
            result_o.instruction.fp_ctrl.writes_fflags = 1'b0;

            result_o.instruction.state_dependencies.fs = 1'b1;
        end
        // FCVT.S.W
        if ((instruction_i & 32'hfff0007f) == 32'hd0000053 &&
            (instruction_i[14 : 12] <= 3'd4 || instruction_i[14 : 12] == 3'd7)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_FCVT_S_W;
            result_o.instruction.exec_class = EXEC_FP;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_FP;

            result_o.instruction.dst = operand(REG_FP, instruction_i[11 : 7]);
            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);

            result_o.instruction.fp_ctrl.format = instruction_i[26 : 25];
            result_o.instruction.fp_ctrl.source_format = instruction_i[26 : 25];
            result_o.instruction.fp_ctrl.integer_format = instruction_i[21 : 20];
            result_o.instruction.fp_ctrl.rounding_mode = instruction_i[14 : 12];
            result_o.instruction.fp_ctrl.uses_rounding = 1'b1;
            result_o.instruction.fp_ctrl.writes_fflags = 1'b1;

            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = instruction_i[14 : 12] == 3'd7;
        end
        // FCVT.S.WU
        if ((instruction_i & 32'hfff0007f) == 32'hd0100053 &&
            (instruction_i[14 : 12] <= 3'd4 || instruction_i[14 : 12] == 3'd7)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_FCVT_S_WU;
            result_o.instruction.exec_class = EXEC_FP;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_FP;

            result_o.instruction.dst = operand(REG_FP, instruction_i[11 : 7]);
            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);

            result_o.instruction.fp_ctrl.format = instruction_i[26 : 25];
            result_o.instruction.fp_ctrl.source_format = instruction_i[26 : 25];
            result_o.instruction.fp_ctrl.integer_format = instruction_i[21 : 20];
            result_o.instruction.fp_ctrl.rounding_mode = instruction_i[14 : 12];
            result_o.instruction.fp_ctrl.uses_rounding = 1'b1;
            result_o.instruction.fp_ctrl.writes_fflags = 1'b1;

            result_o.instruction.state_dependencies.fs = 1'b1;
            result_o.instruction.state_dependencies.frm = instruction_i[14 : 12] == 3'd7;
        end
        // FMV.W.X
        if ((instruction_i & 32'hfff0707f) == 32'hf0000053) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_FMV_W_X;
            result_o.instruction.exec_class = EXEC_FP;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_FP;

            result_o.instruction.dst = operand(REG_FP, instruction_i[11 : 7]);
            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);

            result_o.instruction.fp_ctrl.format = instruction_i[26 : 25];
            result_o.instruction.fp_ctrl.source_format = instruction_i[26 : 25];
            result_o.instruction.fp_ctrl.integer_format = instruction_i[21 : 20];
            result_o.instruction.fp_ctrl.rounding_mode = instruction_i[14 : 12];
            result_o.instruction.fp_ctrl.uses_rounding = 1'b0;
            result_o.instruction.fp_ctrl.writes_fflags = 1'b0;

            result_o.instruction.state_dependencies.fs = 1'b1;
        end
    end
endmodule
`default_nettype wire
