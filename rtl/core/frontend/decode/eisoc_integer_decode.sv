`default_nettype none

module eisoc_integer_decode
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
        // SLLI
        if ((instruction_i & 32'hfc00707f) == 32'h00001013) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_SLLI;
            result_o.instruction.exec_class = EXEC_INT;
            result_o.instruction.immediate_kind = IMM_SHAMT;
            result_o.instruction.fu_class = FU_ALU;

            result_o.instruction.dst = operand(REG_INT, instruction_i[11 : 7]);
            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);

            result_o.instruction.int_ctrl.word_op = 1'b0;
            result_o.instruction.int_ctrl.unsigned_op = 1'b0;
        end
        // SRLI
        if ((instruction_i & 32'hfc00707f) == 32'h00005013) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_SRLI;
            result_o.instruction.exec_class = EXEC_INT;
            result_o.instruction.immediate_kind = IMM_SHAMT;
            result_o.instruction.fu_class = FU_ALU;

            result_o.instruction.dst = operand(REG_INT, instruction_i[11 : 7]);
            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);

            result_o.instruction.int_ctrl.word_op = 1'b0;
            result_o.instruction.int_ctrl.unsigned_op = 1'b0;
        end
        // SRAI
        if ((instruction_i & 32'hfc00707f) == 32'h40005013) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_SRAI;
            result_o.instruction.exec_class = EXEC_INT;
            result_o.instruction.immediate_kind = IMM_SHAMT;
            result_o.instruction.fu_class = FU_ALU;

            result_o.instruction.dst = operand(REG_INT, instruction_i[11 : 7]);
            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);

            result_o.instruction.int_ctrl.word_op = 1'b0;
            result_o.instruction.int_ctrl.unsigned_op = 1'b0;
        end
        // ADDIW
        if ((instruction_i & 32'h0000707f) == 32'h0000001b) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_ADDIW;
            result_o.instruction.exec_class = EXEC_INT;
            result_o.instruction.immediate_kind = IMM_I;
            result_o.instruction.fu_class = FU_ALU;

            result_o.instruction.dst = operand(REG_INT, instruction_i[11 : 7]);
            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);

            result_o.instruction.int_ctrl.word_op = 1'b1;
            result_o.instruction.int_ctrl.unsigned_op = 1'b0;
        end
        // SLLIW
        if ((instruction_i & 32'hfe00707f) == 32'h0000101b) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_SLLIW;
            result_o.instruction.exec_class = EXEC_INT;
            result_o.instruction.immediate_kind = IMM_SHAMT;
            result_o.instruction.fu_class = FU_ALU;

            result_o.instruction.dst = operand(REG_INT, instruction_i[11 : 7]);
            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);

            result_o.instruction.int_ctrl.word_op = 1'b1;
            result_o.instruction.int_ctrl.unsigned_op = 1'b0;
        end
        // SRLIW
        if ((instruction_i & 32'hfe00707f) == 32'h0000501b) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_SRLIW;
            result_o.instruction.exec_class = EXEC_INT;
            result_o.instruction.immediate_kind = IMM_SHAMT;
            result_o.instruction.fu_class = FU_ALU;

            result_o.instruction.dst = operand(REG_INT, instruction_i[11 : 7]);
            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);

            result_o.instruction.int_ctrl.word_op = 1'b1;
            result_o.instruction.int_ctrl.unsigned_op = 1'b0;
        end
        // SRAIW
        if ((instruction_i & 32'hfe00707f) == 32'h4000501b) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_SRAIW;
            result_o.instruction.exec_class = EXEC_INT;
            result_o.instruction.immediate_kind = IMM_SHAMT;
            result_o.instruction.fu_class = FU_ALU;

            result_o.instruction.dst = operand(REG_INT, instruction_i[11 : 7]);
            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);

            result_o.instruction.int_ctrl.word_op = 1'b1;
            result_o.instruction.int_ctrl.unsigned_op = 1'b0;
        end
        // ADDW
        if ((instruction_i & 32'hfe00707f) == 32'h0000003b) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_ADDW;
            result_o.instruction.exec_class = EXEC_INT;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_ALU;

            result_o.instruction.dst = operand(REG_INT, instruction_i[11 : 7]);
            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[24 : 20]);

            result_o.instruction.int_ctrl.word_op = 1'b1;
            result_o.instruction.int_ctrl.unsigned_op = 1'b0;
        end
        // SUBW
        if ((instruction_i & 32'hfe00707f) == 32'h4000003b) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_SUBW;
            result_o.instruction.exec_class = EXEC_INT;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_ALU;

            result_o.instruction.dst = operand(REG_INT, instruction_i[11 : 7]);
            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[24 : 20]);

            result_o.instruction.int_ctrl.word_op = 1'b1;
            result_o.instruction.int_ctrl.unsigned_op = 1'b0;
        end
        // SLLW
        if ((instruction_i & 32'hfe00707f) == 32'h0000103b) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_SLLW;
            result_o.instruction.exec_class = EXEC_INT;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_ALU;

            result_o.instruction.dst = operand(REG_INT, instruction_i[11 : 7]);
            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[24 : 20]);

            result_o.instruction.int_ctrl.word_op = 1'b1;
            result_o.instruction.int_ctrl.unsigned_op = 1'b0;
        end
        // SRLW
        if ((instruction_i & 32'hfe00707f) == 32'h0000503b) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_SRLW;
            result_o.instruction.exec_class = EXEC_INT;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_ALU;

            result_o.instruction.dst = operand(REG_INT, instruction_i[11 : 7]);
            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[24 : 20]);

            result_o.instruction.int_ctrl.word_op = 1'b1;
            result_o.instruction.int_ctrl.unsigned_op = 1'b0;
        end
        // SRAW
        if ((instruction_i & 32'hfe00707f) == 32'h4000503b) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_SRAW;
            result_o.instruction.exec_class = EXEC_INT;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_ALU;

            result_o.instruction.dst = operand(REG_INT, instruction_i[11 : 7]);
            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[24 : 20]);

            result_o.instruction.int_ctrl.word_op = 1'b1;
            result_o.instruction.int_ctrl.unsigned_op = 1'b0;
        end
        // MULW
        if ((instruction_i & 32'hfe00707f) == 32'h0200003b) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_MULW;
            result_o.instruction.exec_class = EXEC_INT;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_MUL;

            result_o.instruction.dst = operand(REG_INT, instruction_i[11 : 7]);
            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[24 : 20]);

            result_o.instruction.int_ctrl.word_op = 1'b1;
            result_o.instruction.int_ctrl.unsigned_op = 1'b0;
        end
        // DIVW
        if ((instruction_i & 32'hfe00707f) == 32'h0200403b) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_DIVW;
            result_o.instruction.exec_class = EXEC_INT;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_DIV;

            result_o.instruction.dst = operand(REG_INT, instruction_i[11 : 7]);
            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[24 : 20]);

            result_o.instruction.int_ctrl.word_op = 1'b1;
            result_o.instruction.int_ctrl.unsigned_op = 1'b0;
        end
        // DIVUW
        if ((instruction_i & 32'hfe00707f) == 32'h0200503b) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_DIVUW;
            result_o.instruction.exec_class = EXEC_INT;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_DIV;

            result_o.instruction.dst = operand(REG_INT, instruction_i[11 : 7]);
            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[24 : 20]);

            result_o.instruction.int_ctrl.word_op = 1'b1;
            result_o.instruction.int_ctrl.unsigned_op = 1'b1;
        end
        // REMW
        if ((instruction_i & 32'hfe00707f) == 32'h0200603b) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_REMW;
            result_o.instruction.exec_class = EXEC_INT;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_DIV;

            result_o.instruction.dst = operand(REG_INT, instruction_i[11 : 7]);
            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[24 : 20]);

            result_o.instruction.int_ctrl.word_op = 1'b1;
            result_o.instruction.int_ctrl.unsigned_op = 1'b0;
        end
        // REMUW
        if ((instruction_i & 32'hfe00707f) == 32'h0200703b) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_REMUW;
            result_o.instruction.exec_class = EXEC_INT;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_DIV;

            result_o.instruction.dst = operand(REG_INT, instruction_i[11 : 7]);
            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[24 : 20]);

            result_o.instruction.int_ctrl.word_op = 1'b1;
            result_o.instruction.int_ctrl.unsigned_op = 1'b1;
        end
        // LUI
        if ((instruction_i & 32'h0000007f) == 32'h00000037) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_LUI;
            result_o.instruction.exec_class = EXEC_INT;
            result_o.instruction.immediate_kind = IMM_U;
            result_o.instruction.fu_class = FU_ALU;

            result_o.instruction.dst = operand(REG_INT, instruction_i[11 : 7]);

            result_o.instruction.int_ctrl.word_op = 1'b0;
            result_o.instruction.int_ctrl.unsigned_op = 1'b0;
        end
        // AUIPC
        if ((instruction_i & 32'h0000007f) == 32'h00000017) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_AUIPC;
            result_o.instruction.exec_class = EXEC_INT;
            result_o.instruction.immediate_kind = IMM_U;
            result_o.instruction.fu_class = FU_ALU;

            result_o.instruction.dst = operand(REG_INT, instruction_i[11 : 7]);

            result_o.instruction.int_ctrl.word_op = 1'b0;
            result_o.instruction.int_ctrl.unsigned_op = 1'b0;
        end
        // JAL
        if ((instruction_i & 32'h0000007f) == 32'h0000006f) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_JAL;
            result_o.instruction.exec_class = EXEC_INT;
            result_o.instruction.immediate_kind = IMM_J;
            result_o.instruction.fu_class = FU_BRANCH;

            result_o.instruction.dst = operand(REG_INT, instruction_i[11 : 7]);

            result_o.instruction.int_ctrl.word_op = 1'b0;
            result_o.instruction.int_ctrl.unsigned_op = 1'b0;
        end
        // JALR
        if ((instruction_i & 32'h0000707f) == 32'h00000067) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_JALR;
            result_o.instruction.exec_class = EXEC_INT;
            result_o.instruction.immediate_kind = IMM_I;
            result_o.instruction.fu_class = FU_BRANCH;

            result_o.instruction.dst = operand(REG_INT, instruction_i[11 : 7]);
            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);

            result_o.instruction.int_ctrl.word_op = 1'b0;
            result_o.instruction.int_ctrl.unsigned_op = 1'b0;
        end
        // BEQ
        if ((instruction_i & 32'h0000707f) == 32'h00000063) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_BEQ;
            result_o.instruction.exec_class = EXEC_INT;
            result_o.instruction.immediate_kind = IMM_B;
            result_o.instruction.fu_class = FU_BRANCH;

            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[24 : 20]);

            result_o.instruction.int_ctrl.word_op = 1'b0;
            result_o.instruction.int_ctrl.unsigned_op = 1'b0;
        end
        // BNE
        if ((instruction_i & 32'h0000707f) == 32'h00001063) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_BNE;
            result_o.instruction.exec_class = EXEC_INT;
            result_o.instruction.immediate_kind = IMM_B;
            result_o.instruction.fu_class = FU_BRANCH;

            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[24 : 20]);

            result_o.instruction.int_ctrl.word_op = 1'b0;
            result_o.instruction.int_ctrl.unsigned_op = 1'b0;
        end
        // BLT
        if ((instruction_i & 32'h0000707f) == 32'h00004063) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_BLT;
            result_o.instruction.exec_class = EXEC_INT;
            result_o.instruction.immediate_kind = IMM_B;
            result_o.instruction.fu_class = FU_BRANCH;

            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[24 : 20]);

            result_o.instruction.int_ctrl.word_op = 1'b0;
            result_o.instruction.int_ctrl.unsigned_op = 1'b0;
        end
        // BGE
        if ((instruction_i & 32'h0000707f) == 32'h00005063) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_BGE;
            result_o.instruction.exec_class = EXEC_INT;
            result_o.instruction.immediate_kind = IMM_B;
            result_o.instruction.fu_class = FU_BRANCH;

            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[24 : 20]);

            result_o.instruction.int_ctrl.word_op = 1'b0;
            result_o.instruction.int_ctrl.unsigned_op = 1'b0;
        end
        // BLTU
        if ((instruction_i & 32'h0000707f) == 32'h00006063) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_BLTU;
            result_o.instruction.exec_class = EXEC_INT;
            result_o.instruction.immediate_kind = IMM_B;
            result_o.instruction.fu_class = FU_BRANCH;

            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[24 : 20]);

            result_o.instruction.int_ctrl.word_op = 1'b0;
            result_o.instruction.int_ctrl.unsigned_op = 1'b1;
        end
        // BGEU
        if ((instruction_i & 32'h0000707f) == 32'h00007063) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_BGEU;
            result_o.instruction.exec_class = EXEC_INT;
            result_o.instruction.immediate_kind = IMM_B;
            result_o.instruction.fu_class = FU_BRANCH;

            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[24 : 20]);

            result_o.instruction.int_ctrl.word_op = 1'b0;
            result_o.instruction.int_ctrl.unsigned_op = 1'b1;
        end
        // ADDI
        if ((instruction_i & 32'h0000707f) == 32'h00000013) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_ADDI;
            result_o.instruction.exec_class = EXEC_INT;
            result_o.instruction.immediate_kind = IMM_I;
            result_o.instruction.fu_class = FU_ALU;

            result_o.instruction.dst = operand(REG_INT, instruction_i[11 : 7]);
            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);

            result_o.instruction.int_ctrl.word_op = 1'b0;
            result_o.instruction.int_ctrl.unsigned_op = 1'b0;
        end
        // SLTI
        if ((instruction_i & 32'h0000707f) == 32'h00002013) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_SLTI;
            result_o.instruction.exec_class = EXEC_INT;
            result_o.instruction.immediate_kind = IMM_I;
            result_o.instruction.fu_class = FU_ALU;

            result_o.instruction.dst = operand(REG_INT, instruction_i[11 : 7]);
            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);

            result_o.instruction.int_ctrl.word_op = 1'b0;
            result_o.instruction.int_ctrl.unsigned_op = 1'b0;
        end
        // SLTIU
        if ((instruction_i & 32'h0000707f) == 32'h00003013) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_SLTIU;
            result_o.instruction.exec_class = EXEC_INT;
            result_o.instruction.immediate_kind = IMM_I;
            result_o.instruction.fu_class = FU_ALU;

            result_o.instruction.dst = operand(REG_INT, instruction_i[11 : 7]);
            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);

            result_o.instruction.int_ctrl.word_op = 1'b0;
            result_o.instruction.int_ctrl.unsigned_op = 1'b1;
        end
        // XORI
        if ((instruction_i & 32'h0000707f) == 32'h00004013) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_XORI;
            result_o.instruction.exec_class = EXEC_INT;
            result_o.instruction.immediate_kind = IMM_I;
            result_o.instruction.fu_class = FU_ALU;

            result_o.instruction.dst = operand(REG_INT, instruction_i[11 : 7]);
            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);

            result_o.instruction.int_ctrl.word_op = 1'b0;
            result_o.instruction.int_ctrl.unsigned_op = 1'b0;
        end
        // ORI
        if ((instruction_i & 32'h0000707f) == 32'h00006013) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_ORI;
            result_o.instruction.exec_class = EXEC_INT;
            result_o.instruction.immediate_kind = IMM_I;
            result_o.instruction.fu_class = FU_ALU;

            result_o.instruction.dst = operand(REG_INT, instruction_i[11 : 7]);
            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);

            result_o.instruction.int_ctrl.word_op = 1'b0;
            result_o.instruction.int_ctrl.unsigned_op = 1'b0;
        end
        // ANDI
        if ((instruction_i & 32'h0000707f) == 32'h00007013) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_ANDI;
            result_o.instruction.exec_class = EXEC_INT;
            result_o.instruction.immediate_kind = IMM_I;
            result_o.instruction.fu_class = FU_ALU;

            result_o.instruction.dst = operand(REG_INT, instruction_i[11 : 7]);
            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);

            result_o.instruction.int_ctrl.word_op = 1'b0;
            result_o.instruction.int_ctrl.unsigned_op = 1'b0;
        end
        // ADD
        if ((instruction_i & 32'hfe00707f) == 32'h00000033) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_ADD;
            result_o.instruction.exec_class = EXEC_INT;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_ALU;

            result_o.instruction.dst = operand(REG_INT, instruction_i[11 : 7]);
            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[24 : 20]);

            result_o.instruction.int_ctrl.word_op = 1'b0;
            result_o.instruction.int_ctrl.unsigned_op = 1'b0;
        end
        // SUB
        if ((instruction_i & 32'hfe00707f) == 32'h40000033) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_SUB;
            result_o.instruction.exec_class = EXEC_INT;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_ALU;

            result_o.instruction.dst = operand(REG_INT, instruction_i[11 : 7]);
            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[24 : 20]);

            result_o.instruction.int_ctrl.word_op = 1'b0;
            result_o.instruction.int_ctrl.unsigned_op = 1'b0;
        end
        // SLL
        if ((instruction_i & 32'hfe00707f) == 32'h00001033) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_SLL;
            result_o.instruction.exec_class = EXEC_INT;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_ALU;

            result_o.instruction.dst = operand(REG_INT, instruction_i[11 : 7]);
            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[24 : 20]);

            result_o.instruction.int_ctrl.word_op = 1'b0;
            result_o.instruction.int_ctrl.unsigned_op = 1'b0;
        end
        // SLT
        if ((instruction_i & 32'hfe00707f) == 32'h00002033) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_SLT;
            result_o.instruction.exec_class = EXEC_INT;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_ALU;

            result_o.instruction.dst = operand(REG_INT, instruction_i[11 : 7]);
            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[24 : 20]);

            result_o.instruction.int_ctrl.word_op = 1'b0;
            result_o.instruction.int_ctrl.unsigned_op = 1'b0;
        end
        // SLTU
        if ((instruction_i & 32'hfe00707f) == 32'h00003033) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_SLTU;
            result_o.instruction.exec_class = EXEC_INT;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_ALU;

            result_o.instruction.dst = operand(REG_INT, instruction_i[11 : 7]);
            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[24 : 20]);

            result_o.instruction.int_ctrl.word_op = 1'b0;
            result_o.instruction.int_ctrl.unsigned_op = 1'b1;
        end
        // XOR
        if ((instruction_i & 32'hfe00707f) == 32'h00004033) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_XOR;
            result_o.instruction.exec_class = EXEC_INT;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_ALU;

            result_o.instruction.dst = operand(REG_INT, instruction_i[11 : 7]);
            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[24 : 20]);

            result_o.instruction.int_ctrl.word_op = 1'b0;
            result_o.instruction.int_ctrl.unsigned_op = 1'b0;
        end
        // SRL
        if ((instruction_i & 32'hfe00707f) == 32'h00005033) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_SRL;
            result_o.instruction.exec_class = EXEC_INT;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_ALU;

            result_o.instruction.dst = operand(REG_INT, instruction_i[11 : 7]);
            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[24 : 20]);

            result_o.instruction.int_ctrl.word_op = 1'b0;
            result_o.instruction.int_ctrl.unsigned_op = 1'b0;
        end
        // SRA
        if ((instruction_i & 32'hfe00707f) == 32'h40005033) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_SRA;
            result_o.instruction.exec_class = EXEC_INT;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_ALU;

            result_o.instruction.dst = operand(REG_INT, instruction_i[11 : 7]);
            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[24 : 20]);

            result_o.instruction.int_ctrl.word_op = 1'b0;
            result_o.instruction.int_ctrl.unsigned_op = 1'b0;
        end
        // OR
        if ((instruction_i & 32'hfe00707f) == 32'h00006033) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_OR;
            result_o.instruction.exec_class = EXEC_INT;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_ALU;

            result_o.instruction.dst = operand(REG_INT, instruction_i[11 : 7]);
            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[24 : 20]);

            result_o.instruction.int_ctrl.word_op = 1'b0;
            result_o.instruction.int_ctrl.unsigned_op = 1'b0;
        end
        // AND
        if ((instruction_i & 32'hfe00707f) == 32'h00007033) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_AND;
            result_o.instruction.exec_class = EXEC_INT;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_ALU;

            result_o.instruction.dst = operand(REG_INT, instruction_i[11 : 7]);
            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[24 : 20]);

            result_o.instruction.int_ctrl.word_op = 1'b0;
            result_o.instruction.int_ctrl.unsigned_op = 1'b0;
        end
        // MUL
        if ((instruction_i & 32'hfe00707f) == 32'h02000033) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_MUL;
            result_o.instruction.exec_class = EXEC_INT;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_MUL;

            result_o.instruction.dst = operand(REG_INT, instruction_i[11 : 7]);
            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[24 : 20]);

            result_o.instruction.int_ctrl.word_op = 1'b0;
            result_o.instruction.int_ctrl.unsigned_op = 1'b0;
        end
        // MULH
        if ((instruction_i & 32'hfe00707f) == 32'h02001033) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_MULH;
            result_o.instruction.exec_class = EXEC_INT;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_MUL;

            result_o.instruction.dst = operand(REG_INT, instruction_i[11 : 7]);
            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[24 : 20]);

            result_o.instruction.int_ctrl.word_op = 1'b0;
            result_o.instruction.int_ctrl.unsigned_op = 1'b0;
        end
        // MULHSU
        if ((instruction_i & 32'hfe00707f) == 32'h02002033) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_MULHSU;
            result_o.instruction.exec_class = EXEC_INT;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_MUL;

            result_o.instruction.dst = operand(REG_INT, instruction_i[11 : 7]);
            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[24 : 20]);

            result_o.instruction.int_ctrl.word_op = 1'b0;
            result_o.instruction.int_ctrl.unsigned_op = 1'b1;
        end
        // MULHU
        if ((instruction_i & 32'hfe00707f) == 32'h02003033) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_MULHU;
            result_o.instruction.exec_class = EXEC_INT;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_MUL;

            result_o.instruction.dst = operand(REG_INT, instruction_i[11 : 7]);
            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[24 : 20]);

            result_o.instruction.int_ctrl.word_op = 1'b0;
            result_o.instruction.int_ctrl.unsigned_op = 1'b1;
        end
        // DIV
        if ((instruction_i & 32'hfe00707f) == 32'h02004033) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_DIV;
            result_o.instruction.exec_class = EXEC_INT;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_DIV;

            result_o.instruction.dst = operand(REG_INT, instruction_i[11 : 7]);
            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[24 : 20]);

            result_o.instruction.int_ctrl.word_op = 1'b0;
            result_o.instruction.int_ctrl.unsigned_op = 1'b0;
        end
        // DIVU
        if ((instruction_i & 32'hfe00707f) == 32'h02005033) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_DIVU;
            result_o.instruction.exec_class = EXEC_INT;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_DIV;

            result_o.instruction.dst = operand(REG_INT, instruction_i[11 : 7]);
            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[24 : 20]);

            result_o.instruction.int_ctrl.word_op = 1'b0;
            result_o.instruction.int_ctrl.unsigned_op = 1'b1;
        end
        // REM
        if ((instruction_i & 32'hfe00707f) == 32'h02006033) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_REM;
            result_o.instruction.exec_class = EXEC_INT;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_DIV;

            result_o.instruction.dst = operand(REG_INT, instruction_i[11 : 7]);
            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[24 : 20]);

            result_o.instruction.int_ctrl.word_op = 1'b0;
            result_o.instruction.int_ctrl.unsigned_op = 1'b0;
        end
        // REMU
        if ((instruction_i & 32'hfe00707f) == 32'h02007033) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_REMU;
            result_o.instruction.exec_class = EXEC_INT;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_DIV;

            result_o.instruction.dst = operand(REG_INT, instruction_i[11 : 7]);
            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[24 : 20]);

            result_o.instruction.int_ctrl.word_op = 1'b0;
            result_o.instruction.int_ctrl.unsigned_op = 1'b1;
        end
    end
endmodule
`default_nettype wire
