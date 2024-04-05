`default_nettype none

module eisoc_memory_decode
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
        // LR.D
        if ((instruction_i & 32'hf9f0707f) == 32'h1000302f) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_LR_D;
            result_o.instruction.exec_class = EXEC_MEM;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_LSU;

            result_o.instruction.dst = operand(REG_INT, instruction_i[11 : 7]);
            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);

            result_o.instruction.mem_ctrl.load = 1'b1;
            result_o.instruction.mem_ctrl.store = 1'b0;
            result_o.instruction.mem_ctrl.size_log2 = instruction_i[14 : 12] & 3'b011;
            result_o.instruction.mem_ctrl.sign_extend = 1'b0;
            result_o.instruction.mem_ctrl.atomic = 1'b1;
            result_o.instruction.mem_ctrl.lr = 1'b1;
            result_o.instruction.mem_ctrl.sc = 1'b0;
            result_o.instruction.mem_ctrl.aq = instruction_i[26];
            result_o.instruction.mem_ctrl.rl = instruction_i[25];
            result_o.instruction.mem_ctrl.atomic_op = instruction_i[31 : 27];
        end
        // SC.D
        if ((instruction_i & 32'hf800707f) == 32'h1800302f) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_SC_D;
            result_o.instruction.exec_class = EXEC_MEM;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_LSU;

            result_o.instruction.dst = operand(REG_INT, instruction_i[11 : 7]);
            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[24 : 20]);

            result_o.instruction.mem_ctrl.load = 1'b0;
            result_o.instruction.mem_ctrl.store = 1'b1;
            result_o.instruction.mem_ctrl.size_log2 = instruction_i[14 : 12] & 3'b011;
            result_o.instruction.mem_ctrl.sign_extend = 1'b0;
            result_o.instruction.mem_ctrl.atomic = 1'b1;
            result_o.instruction.mem_ctrl.lr = 1'b0;
            result_o.instruction.mem_ctrl.sc = 1'b1;
            result_o.instruction.mem_ctrl.aq = instruction_i[26];
            result_o.instruction.mem_ctrl.rl = instruction_i[25];
            result_o.instruction.mem_ctrl.atomic_op = instruction_i[31 : 27];
        end
        // AMOSWAP.D
        if ((instruction_i & 32'hf800707f) == 32'h0800302f) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_AMOSWAP_D;
            result_o.instruction.exec_class = EXEC_MEM;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_LSU;

            result_o.instruction.dst = operand(REG_INT, instruction_i[11 : 7]);
            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[24 : 20]);

            result_o.instruction.mem_ctrl.load = 1'b1;
            result_o.instruction.mem_ctrl.store = 1'b1;
            result_o.instruction.mem_ctrl.size_log2 = instruction_i[14 : 12] & 3'b011;
            result_o.instruction.mem_ctrl.sign_extend = 1'b0;
            result_o.instruction.mem_ctrl.atomic = 1'b1;
            result_o.instruction.mem_ctrl.lr = 1'b0;
            result_o.instruction.mem_ctrl.sc = 1'b0;
            result_o.instruction.mem_ctrl.aq = instruction_i[26];
            result_o.instruction.mem_ctrl.rl = instruction_i[25];
            result_o.instruction.mem_ctrl.atomic_op = instruction_i[31 : 27];
        end
        // AMOADD.D
        if ((instruction_i & 32'hf800707f) == 32'h0000302f) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_AMOADD_D;
            result_o.instruction.exec_class = EXEC_MEM;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_LSU;

            result_o.instruction.dst = operand(REG_INT, instruction_i[11 : 7]);
            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[24 : 20]);

            result_o.instruction.mem_ctrl.load = 1'b1;
            result_o.instruction.mem_ctrl.store = 1'b1;
            result_o.instruction.mem_ctrl.size_log2 = instruction_i[14 : 12] & 3'b011;
            result_o.instruction.mem_ctrl.sign_extend = 1'b0;
            result_o.instruction.mem_ctrl.atomic = 1'b1;
            result_o.instruction.mem_ctrl.lr = 1'b0;
            result_o.instruction.mem_ctrl.sc = 1'b0;
            result_o.instruction.mem_ctrl.aq = instruction_i[26];
            result_o.instruction.mem_ctrl.rl = instruction_i[25];
            result_o.instruction.mem_ctrl.atomic_op = instruction_i[31 : 27];
        end
        // AMOXOR.D
        if ((instruction_i & 32'hf800707f) == 32'h2000302f) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_AMOXOR_D;
            result_o.instruction.exec_class = EXEC_MEM;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_LSU;

            result_o.instruction.dst = operand(REG_INT, instruction_i[11 : 7]);
            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[24 : 20]);

            result_o.instruction.mem_ctrl.load = 1'b1;
            result_o.instruction.mem_ctrl.store = 1'b1;
            result_o.instruction.mem_ctrl.size_log2 = instruction_i[14 : 12] & 3'b011;
            result_o.instruction.mem_ctrl.sign_extend = 1'b0;
            result_o.instruction.mem_ctrl.atomic = 1'b1;
            result_o.instruction.mem_ctrl.lr = 1'b0;
            result_o.instruction.mem_ctrl.sc = 1'b0;
            result_o.instruction.mem_ctrl.aq = instruction_i[26];
            result_o.instruction.mem_ctrl.rl = instruction_i[25];
            result_o.instruction.mem_ctrl.atomic_op = instruction_i[31 : 27];
        end
        // AMOAND.D
        if ((instruction_i & 32'hf800707f) == 32'h6000302f) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_AMOAND_D;
            result_o.instruction.exec_class = EXEC_MEM;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_LSU;

            result_o.instruction.dst = operand(REG_INT, instruction_i[11 : 7]);
            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[24 : 20]);

            result_o.instruction.mem_ctrl.load = 1'b1;
            result_o.instruction.mem_ctrl.store = 1'b1;
            result_o.instruction.mem_ctrl.size_log2 = instruction_i[14 : 12] & 3'b011;
            result_o.instruction.mem_ctrl.sign_extend = 1'b0;
            result_o.instruction.mem_ctrl.atomic = 1'b1;
            result_o.instruction.mem_ctrl.lr = 1'b0;
            result_o.instruction.mem_ctrl.sc = 1'b0;
            result_o.instruction.mem_ctrl.aq = instruction_i[26];
            result_o.instruction.mem_ctrl.rl = instruction_i[25];
            result_o.instruction.mem_ctrl.atomic_op = instruction_i[31 : 27];
        end
        // AMOOR.D
        if ((instruction_i & 32'hf800707f) == 32'h4000302f) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_AMOOR_D;
            result_o.instruction.exec_class = EXEC_MEM;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_LSU;

            result_o.instruction.dst = operand(REG_INT, instruction_i[11 : 7]);
            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[24 : 20]);

            result_o.instruction.mem_ctrl.load = 1'b1;
            result_o.instruction.mem_ctrl.store = 1'b1;
            result_o.instruction.mem_ctrl.size_log2 = instruction_i[14 : 12] & 3'b011;
            result_o.instruction.mem_ctrl.sign_extend = 1'b0;
            result_o.instruction.mem_ctrl.atomic = 1'b1;
            result_o.instruction.mem_ctrl.lr = 1'b0;
            result_o.instruction.mem_ctrl.sc = 1'b0;
            result_o.instruction.mem_ctrl.aq = instruction_i[26];
            result_o.instruction.mem_ctrl.rl = instruction_i[25];
            result_o.instruction.mem_ctrl.atomic_op = instruction_i[31 : 27];
        end
        // AMOMIN.D
        if ((instruction_i & 32'hf800707f) == 32'h8000302f) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_AMOMIN_D;
            result_o.instruction.exec_class = EXEC_MEM;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_LSU;

            result_o.instruction.dst = operand(REG_INT, instruction_i[11 : 7]);
            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[24 : 20]);

            result_o.instruction.mem_ctrl.load = 1'b1;
            result_o.instruction.mem_ctrl.store = 1'b1;
            result_o.instruction.mem_ctrl.size_log2 = instruction_i[14 : 12] & 3'b011;
            result_o.instruction.mem_ctrl.sign_extend = 1'b0;
            result_o.instruction.mem_ctrl.atomic = 1'b1;
            result_o.instruction.mem_ctrl.lr = 1'b0;
            result_o.instruction.mem_ctrl.sc = 1'b0;
            result_o.instruction.mem_ctrl.aq = instruction_i[26];
            result_o.instruction.mem_ctrl.rl = instruction_i[25];
            result_o.instruction.mem_ctrl.atomic_op = instruction_i[31 : 27];
        end
        // AMOMAX.D
        if ((instruction_i & 32'hf800707f) == 32'ha000302f) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_AMOMAX_D;
            result_o.instruction.exec_class = EXEC_MEM;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_LSU;

            result_o.instruction.dst = operand(REG_INT, instruction_i[11 : 7]);
            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[24 : 20]);

            result_o.instruction.mem_ctrl.load = 1'b1;
            result_o.instruction.mem_ctrl.store = 1'b1;
            result_o.instruction.mem_ctrl.size_log2 = instruction_i[14 : 12] & 3'b011;
            result_o.instruction.mem_ctrl.sign_extend = 1'b0;
            result_o.instruction.mem_ctrl.atomic = 1'b1;
            result_o.instruction.mem_ctrl.lr = 1'b0;
            result_o.instruction.mem_ctrl.sc = 1'b0;
            result_o.instruction.mem_ctrl.aq = instruction_i[26];
            result_o.instruction.mem_ctrl.rl = instruction_i[25];
            result_o.instruction.mem_ctrl.atomic_op = instruction_i[31 : 27];
        end
        // AMOMINU.D
        if ((instruction_i & 32'hf800707f) == 32'hc000302f) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_AMOMINU_D;
            result_o.instruction.exec_class = EXEC_MEM;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_LSU;

            result_o.instruction.dst = operand(REG_INT, instruction_i[11 : 7]);
            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[24 : 20]);

            result_o.instruction.mem_ctrl.load = 1'b1;
            result_o.instruction.mem_ctrl.store = 1'b1;
            result_o.instruction.mem_ctrl.size_log2 = instruction_i[14 : 12] & 3'b011;
            result_o.instruction.mem_ctrl.sign_extend = 1'b0;
            result_o.instruction.mem_ctrl.atomic = 1'b1;
            result_o.instruction.mem_ctrl.lr = 1'b0;
            result_o.instruction.mem_ctrl.sc = 1'b0;
            result_o.instruction.mem_ctrl.aq = instruction_i[26];
            result_o.instruction.mem_ctrl.rl = instruction_i[25];
            result_o.instruction.mem_ctrl.atomic_op = instruction_i[31 : 27];
        end
        // AMOMAXU.D
        if ((instruction_i & 32'hf800707f) == 32'he000302f) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_AMOMAXU_D;
            result_o.instruction.exec_class = EXEC_MEM;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_LSU;

            result_o.instruction.dst = operand(REG_INT, instruction_i[11 : 7]);
            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[24 : 20]);

            result_o.instruction.mem_ctrl.load = 1'b1;
            result_o.instruction.mem_ctrl.store = 1'b1;
            result_o.instruction.mem_ctrl.size_log2 = instruction_i[14 : 12] & 3'b011;
            result_o.instruction.mem_ctrl.sign_extend = 1'b0;
            result_o.instruction.mem_ctrl.atomic = 1'b1;
            result_o.instruction.mem_ctrl.lr = 1'b0;
            result_o.instruction.mem_ctrl.sc = 1'b0;
            result_o.instruction.mem_ctrl.aq = instruction_i[26];
            result_o.instruction.mem_ctrl.rl = instruction_i[25];
            result_o.instruction.mem_ctrl.atomic_op = instruction_i[31 : 27];
        end
        // LWU
        if ((instruction_i & 32'h0000707f) == 32'h00006003) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_LWU;
            result_o.instruction.exec_class = EXEC_MEM;
            result_o.instruction.immediate_kind = IMM_I;
            result_o.instruction.fu_class = FU_LSU;

            result_o.instruction.dst = operand(REG_INT, instruction_i[11 : 7]);
            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);

            result_o.instruction.int_ctrl.word_op = 1'b0;
            result_o.instruction.int_ctrl.unsigned_op = 1'b1;

            result_o.instruction.mem_ctrl.load = 1'b1;
            result_o.instruction.mem_ctrl.store = 1'b0;
            result_o.instruction.mem_ctrl.size_log2 = instruction_i[14 : 12] & 3'b011;
            result_o.instruction.mem_ctrl.sign_extend = 1'b0;
        end
        // LD
        if ((instruction_i & 32'h0000707f) == 32'h00003003) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_LD;
            result_o.instruction.exec_class = EXEC_MEM;
            result_o.instruction.immediate_kind = IMM_I;
            result_o.instruction.fu_class = FU_LSU;

            result_o.instruction.dst = operand(REG_INT, instruction_i[11 : 7]);
            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);

            result_o.instruction.int_ctrl.word_op = 1'b0;
            result_o.instruction.int_ctrl.unsigned_op = 1'b0;

            result_o.instruction.mem_ctrl.load = 1'b1;
            result_o.instruction.mem_ctrl.store = 1'b0;
            result_o.instruction.mem_ctrl.size_log2 = instruction_i[14 : 12] & 3'b011;
            result_o.instruction.mem_ctrl.sign_extend = 1'b1;
        end
        // SD
        if ((instruction_i & 32'h0000707f) == 32'h00003023) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_SD;
            result_o.instruction.exec_class = EXEC_MEM;
            result_o.instruction.immediate_kind = IMM_S;
            result_o.instruction.fu_class = FU_LSU;

            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[24 : 20]);

            result_o.instruction.int_ctrl.word_op = 1'b0;
            result_o.instruction.int_ctrl.unsigned_op = 1'b0;

            result_o.instruction.mem_ctrl.load = 1'b0;
            result_o.instruction.mem_ctrl.store = 1'b1;
            result_o.instruction.mem_ctrl.size_log2 = instruction_i[14 : 12] & 3'b011;
            result_o.instruction.mem_ctrl.sign_extend = 1'b0;
        end
        // LR.W
        if ((instruction_i & 32'hf9f0707f) == 32'h1000202f) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_LR_W;
            result_o.instruction.exec_class = EXEC_MEM;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_LSU;

            result_o.instruction.dst = operand(REG_INT, instruction_i[11 : 7]);
            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);

            result_o.instruction.mem_ctrl.load = 1'b1;
            result_o.instruction.mem_ctrl.store = 1'b0;
            result_o.instruction.mem_ctrl.size_log2 = instruction_i[14 : 12] & 3'b011;
            result_o.instruction.mem_ctrl.sign_extend = 1'b1;
            result_o.instruction.mem_ctrl.atomic = 1'b1;
            result_o.instruction.mem_ctrl.lr = 1'b1;
            result_o.instruction.mem_ctrl.sc = 1'b0;
            result_o.instruction.mem_ctrl.aq = instruction_i[26];
            result_o.instruction.mem_ctrl.rl = instruction_i[25];
            result_o.instruction.mem_ctrl.atomic_op = instruction_i[31 : 27];
        end
        // SC.W
        if ((instruction_i & 32'hf800707f) == 32'h1800202f) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_SC_W;
            result_o.instruction.exec_class = EXEC_MEM;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_LSU;

            result_o.instruction.dst = operand(REG_INT, instruction_i[11 : 7]);
            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[24 : 20]);

            result_o.instruction.mem_ctrl.load = 1'b0;
            result_o.instruction.mem_ctrl.store = 1'b1;
            result_o.instruction.mem_ctrl.size_log2 = instruction_i[14 : 12] & 3'b011;
            result_o.instruction.mem_ctrl.sign_extend = 1'b0;
            result_o.instruction.mem_ctrl.atomic = 1'b1;
            result_o.instruction.mem_ctrl.lr = 1'b0;
            result_o.instruction.mem_ctrl.sc = 1'b1;
            result_o.instruction.mem_ctrl.aq = instruction_i[26];
            result_o.instruction.mem_ctrl.rl = instruction_i[25];
            result_o.instruction.mem_ctrl.atomic_op = instruction_i[31 : 27];
        end
        // AMOSWAP.W
        if ((instruction_i & 32'hf800707f) == 32'h0800202f) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_AMOSWAP_W;
            result_o.instruction.exec_class = EXEC_MEM;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_LSU;

            result_o.instruction.dst = operand(REG_INT, instruction_i[11 : 7]);
            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[24 : 20]);

            result_o.instruction.mem_ctrl.load = 1'b1;
            result_o.instruction.mem_ctrl.store = 1'b1;
            result_o.instruction.mem_ctrl.size_log2 = instruction_i[14 : 12] & 3'b011;
            result_o.instruction.mem_ctrl.sign_extend = 1'b1;
            result_o.instruction.mem_ctrl.atomic = 1'b1;
            result_o.instruction.mem_ctrl.lr = 1'b0;
            result_o.instruction.mem_ctrl.sc = 1'b0;
            result_o.instruction.mem_ctrl.aq = instruction_i[26];
            result_o.instruction.mem_ctrl.rl = instruction_i[25];
            result_o.instruction.mem_ctrl.atomic_op = instruction_i[31 : 27];
        end
        // AMOADD.W
        if ((instruction_i & 32'hf800707f) == 32'h0000202f) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_AMOADD_W;
            result_o.instruction.exec_class = EXEC_MEM;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_LSU;

            result_o.instruction.dst = operand(REG_INT, instruction_i[11 : 7]);
            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[24 : 20]);

            result_o.instruction.mem_ctrl.load = 1'b1;
            result_o.instruction.mem_ctrl.store = 1'b1;
            result_o.instruction.mem_ctrl.size_log2 = instruction_i[14 : 12] & 3'b011;
            result_o.instruction.mem_ctrl.sign_extend = 1'b1;
            result_o.instruction.mem_ctrl.atomic = 1'b1;
            result_o.instruction.mem_ctrl.lr = 1'b0;
            result_o.instruction.mem_ctrl.sc = 1'b0;
            result_o.instruction.mem_ctrl.aq = instruction_i[26];
            result_o.instruction.mem_ctrl.rl = instruction_i[25];
            result_o.instruction.mem_ctrl.atomic_op = instruction_i[31 : 27];
        end
        // AMOXOR.W
        if ((instruction_i & 32'hf800707f) == 32'h2000202f) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_AMOXOR_W;
            result_o.instruction.exec_class = EXEC_MEM;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_LSU;

            result_o.instruction.dst = operand(REG_INT, instruction_i[11 : 7]);
            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[24 : 20]);

            result_o.instruction.mem_ctrl.load = 1'b1;
            result_o.instruction.mem_ctrl.store = 1'b1;
            result_o.instruction.mem_ctrl.size_log2 = instruction_i[14 : 12] & 3'b011;
            result_o.instruction.mem_ctrl.sign_extend = 1'b1;
            result_o.instruction.mem_ctrl.atomic = 1'b1;
            result_o.instruction.mem_ctrl.lr = 1'b0;
            result_o.instruction.mem_ctrl.sc = 1'b0;
            result_o.instruction.mem_ctrl.aq = instruction_i[26];
            result_o.instruction.mem_ctrl.rl = instruction_i[25];
            result_o.instruction.mem_ctrl.atomic_op = instruction_i[31 : 27];
        end
        // AMOAND.W
        if ((instruction_i & 32'hf800707f) == 32'h6000202f) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_AMOAND_W;
            result_o.instruction.exec_class = EXEC_MEM;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_LSU;

            result_o.instruction.dst = operand(REG_INT, instruction_i[11 : 7]);
            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[24 : 20]);

            result_o.instruction.mem_ctrl.load = 1'b1;
            result_o.instruction.mem_ctrl.store = 1'b1;
            result_o.instruction.mem_ctrl.size_log2 = instruction_i[14 : 12] & 3'b011;
            result_o.instruction.mem_ctrl.sign_extend = 1'b1;
            result_o.instruction.mem_ctrl.atomic = 1'b1;
            result_o.instruction.mem_ctrl.lr = 1'b0;
            result_o.instruction.mem_ctrl.sc = 1'b0;
            result_o.instruction.mem_ctrl.aq = instruction_i[26];
            result_o.instruction.mem_ctrl.rl = instruction_i[25];
            result_o.instruction.mem_ctrl.atomic_op = instruction_i[31 : 27];
        end
        // AMOOR.W
        if ((instruction_i & 32'hf800707f) == 32'h4000202f) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_AMOOR_W;
            result_o.instruction.exec_class = EXEC_MEM;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_LSU;

            result_o.instruction.dst = operand(REG_INT, instruction_i[11 : 7]);
            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[24 : 20]);

            result_o.instruction.mem_ctrl.load = 1'b1;
            result_o.instruction.mem_ctrl.store = 1'b1;
            result_o.instruction.mem_ctrl.size_log2 = instruction_i[14 : 12] & 3'b011;
            result_o.instruction.mem_ctrl.sign_extend = 1'b1;
            result_o.instruction.mem_ctrl.atomic = 1'b1;
            result_o.instruction.mem_ctrl.lr = 1'b0;
            result_o.instruction.mem_ctrl.sc = 1'b0;
            result_o.instruction.mem_ctrl.aq = instruction_i[26];
            result_o.instruction.mem_ctrl.rl = instruction_i[25];
            result_o.instruction.mem_ctrl.atomic_op = instruction_i[31 : 27];
        end
        // AMOMIN.W
        if ((instruction_i & 32'hf800707f) == 32'h8000202f) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_AMOMIN_W;
            result_o.instruction.exec_class = EXEC_MEM;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_LSU;

            result_o.instruction.dst = operand(REG_INT, instruction_i[11 : 7]);
            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[24 : 20]);

            result_o.instruction.mem_ctrl.load = 1'b1;
            result_o.instruction.mem_ctrl.store = 1'b1;
            result_o.instruction.mem_ctrl.size_log2 = instruction_i[14 : 12] & 3'b011;
            result_o.instruction.mem_ctrl.sign_extend = 1'b1;
            result_o.instruction.mem_ctrl.atomic = 1'b1;
            result_o.instruction.mem_ctrl.lr = 1'b0;
            result_o.instruction.mem_ctrl.sc = 1'b0;
            result_o.instruction.mem_ctrl.aq = instruction_i[26];
            result_o.instruction.mem_ctrl.rl = instruction_i[25];
            result_o.instruction.mem_ctrl.atomic_op = instruction_i[31 : 27];
        end
        // AMOMAX.W
        if ((instruction_i & 32'hf800707f) == 32'ha000202f) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_AMOMAX_W;
            result_o.instruction.exec_class = EXEC_MEM;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_LSU;

            result_o.instruction.dst = operand(REG_INT, instruction_i[11 : 7]);
            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[24 : 20]);

            result_o.instruction.mem_ctrl.load = 1'b1;
            result_o.instruction.mem_ctrl.store = 1'b1;
            result_o.instruction.mem_ctrl.size_log2 = instruction_i[14 : 12] & 3'b011;
            result_o.instruction.mem_ctrl.sign_extend = 1'b1;
            result_o.instruction.mem_ctrl.atomic = 1'b1;
            result_o.instruction.mem_ctrl.lr = 1'b0;
            result_o.instruction.mem_ctrl.sc = 1'b0;
            result_o.instruction.mem_ctrl.aq = instruction_i[26];
            result_o.instruction.mem_ctrl.rl = instruction_i[25];
            result_o.instruction.mem_ctrl.atomic_op = instruction_i[31 : 27];
        end
        // AMOMINU.W
        if ((instruction_i & 32'hf800707f) == 32'hc000202f) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_AMOMINU_W;
            result_o.instruction.exec_class = EXEC_MEM;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_LSU;

            result_o.instruction.dst = operand(REG_INT, instruction_i[11 : 7]);
            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[24 : 20]);

            result_o.instruction.mem_ctrl.load = 1'b1;
            result_o.instruction.mem_ctrl.store = 1'b1;
            result_o.instruction.mem_ctrl.size_log2 = instruction_i[14 : 12] & 3'b011;
            result_o.instruction.mem_ctrl.sign_extend = 1'b1;
            result_o.instruction.mem_ctrl.atomic = 1'b1;
            result_o.instruction.mem_ctrl.lr = 1'b0;
            result_o.instruction.mem_ctrl.sc = 1'b0;
            result_o.instruction.mem_ctrl.aq = instruction_i[26];
            result_o.instruction.mem_ctrl.rl = instruction_i[25];
            result_o.instruction.mem_ctrl.atomic_op = instruction_i[31 : 27];
        end
        // AMOMAXU.W
        if ((instruction_i & 32'hf800707f) == 32'he000202f) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_AMOMAXU_W;
            result_o.instruction.exec_class = EXEC_MEM;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_LSU;

            result_o.instruction.dst = operand(REG_INT, instruction_i[11 : 7]);
            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[24 : 20]);

            result_o.instruction.mem_ctrl.load = 1'b1;
            result_o.instruction.mem_ctrl.store = 1'b1;
            result_o.instruction.mem_ctrl.size_log2 = instruction_i[14 : 12] & 3'b011;
            result_o.instruction.mem_ctrl.sign_extend = 1'b1;
            result_o.instruction.mem_ctrl.atomic = 1'b1;
            result_o.instruction.mem_ctrl.lr = 1'b0;
            result_o.instruction.mem_ctrl.sc = 1'b0;
            result_o.instruction.mem_ctrl.aq = instruction_i[26];
            result_o.instruction.mem_ctrl.rl = instruction_i[25];
            result_o.instruction.mem_ctrl.atomic_op = instruction_i[31 : 27];
        end
        // FLD
        if ((instruction_i & 32'h0000707f) == 32'h00003007) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_FLD;
            result_o.instruction.exec_class = EXEC_MEM;
            result_o.instruction.immediate_kind = IMM_I;
            result_o.instruction.fu_class = FU_LSU;

            result_o.instruction.dst = operand(REG_FP, instruction_i[11 : 7]);
            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);

            result_o.instruction.mem_ctrl.load = 1'b1;
            result_o.instruction.mem_ctrl.store = 1'b0;
            result_o.instruction.mem_ctrl.size_log2 = instruction_i[14 : 12] & 3'b011;
            result_o.instruction.mem_ctrl.sign_extend = 1'b0;

            result_o.instruction.fp_ctrl.format = 2'd1;
            result_o.instruction.fp_ctrl.source_format = instruction_i[26 : 25];
            result_o.instruction.fp_ctrl.integer_format = instruction_i[21 : 20];
            result_o.instruction.fp_ctrl.rounding_mode = instruction_i[14 : 12];
            result_o.instruction.fp_ctrl.uses_rounding = 1'b0;
            result_o.instruction.fp_ctrl.writes_fflags = 1'b0;

            result_o.instruction.state_dependencies.fs = 1'b1;
        end
        // FSD
        if ((instruction_i & 32'h0000707f) == 32'h00003027) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_FSD;
            result_o.instruction.exec_class = EXEC_MEM;
            result_o.instruction.immediate_kind = IMM_S;
            result_o.instruction.fu_class = FU_LSU;

            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.src[1] = operand(REG_FP, instruction_i[24 : 20]);

            result_o.instruction.mem_ctrl.load = 1'b0;
            result_o.instruction.mem_ctrl.store = 1'b1;
            result_o.instruction.mem_ctrl.size_log2 = instruction_i[14 : 12] & 3'b011;
            result_o.instruction.mem_ctrl.sign_extend = 1'b0;

            result_o.instruction.fp_ctrl.format = 2'd1;
            result_o.instruction.fp_ctrl.source_format = instruction_i[26 : 25];
            result_o.instruction.fp_ctrl.integer_format = instruction_i[21 : 20];
            result_o.instruction.fp_ctrl.rounding_mode = instruction_i[14 : 12];
            result_o.instruction.fp_ctrl.uses_rounding = 1'b0;
            result_o.instruction.fp_ctrl.writes_fflags = 1'b0;

            result_o.instruction.state_dependencies.fs = 1'b1;
        end
        // FLW
        if ((instruction_i & 32'h0000707f) == 32'h00002007) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_FLW;
            result_o.instruction.exec_class = EXEC_MEM;
            result_o.instruction.immediate_kind = IMM_I;
            result_o.instruction.fu_class = FU_LSU;

            result_o.instruction.dst = operand(REG_FP, instruction_i[11 : 7]);
            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);

            result_o.instruction.mem_ctrl.load = 1'b1;
            result_o.instruction.mem_ctrl.store = 1'b0;
            result_o.instruction.mem_ctrl.size_log2 = instruction_i[14 : 12] & 3'b011;
            result_o.instruction.mem_ctrl.sign_extend = 1'b0;

            result_o.instruction.fp_ctrl.format = 2'd0;
            result_o.instruction.fp_ctrl.source_format = instruction_i[26 : 25];
            result_o.instruction.fp_ctrl.integer_format = instruction_i[21 : 20];
            result_o.instruction.fp_ctrl.rounding_mode = instruction_i[14 : 12];
            result_o.instruction.fp_ctrl.uses_rounding = 1'b0;
            result_o.instruction.fp_ctrl.writes_fflags = 1'b0;

            result_o.instruction.state_dependencies.fs = 1'b1;
        end
        // FSW
        if ((instruction_i & 32'h0000707f) == 32'h00002027) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_FSW;
            result_o.instruction.exec_class = EXEC_MEM;
            result_o.instruction.immediate_kind = IMM_S;
            result_o.instruction.fu_class = FU_LSU;

            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.src[1] = operand(REG_FP, instruction_i[24 : 20]);

            result_o.instruction.mem_ctrl.load = 1'b0;
            result_o.instruction.mem_ctrl.store = 1'b1;
            result_o.instruction.mem_ctrl.size_log2 = instruction_i[14 : 12] & 3'b011;
            result_o.instruction.mem_ctrl.sign_extend = 1'b0;

            result_o.instruction.fp_ctrl.format = 2'd0;
            result_o.instruction.fp_ctrl.source_format = instruction_i[26 : 25];
            result_o.instruction.fp_ctrl.integer_format = instruction_i[21 : 20];
            result_o.instruction.fp_ctrl.rounding_mode = instruction_i[14 : 12];
            result_o.instruction.fp_ctrl.uses_rounding = 1'b0;
            result_o.instruction.fp_ctrl.writes_fflags = 1'b0;

            result_o.instruction.state_dependencies.fs = 1'b1;
        end
        // LB
        if ((instruction_i & 32'h0000707f) == 32'h00000003) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_LB;
            result_o.instruction.exec_class = EXEC_MEM;
            result_o.instruction.immediate_kind = IMM_I;
            result_o.instruction.fu_class = FU_LSU;

            result_o.instruction.dst = operand(REG_INT, instruction_i[11 : 7]);
            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);

            result_o.instruction.int_ctrl.word_op = 1'b0;
            result_o.instruction.int_ctrl.unsigned_op = 1'b0;

            result_o.instruction.mem_ctrl.load = 1'b1;
            result_o.instruction.mem_ctrl.store = 1'b0;
            result_o.instruction.mem_ctrl.size_log2 = instruction_i[14 : 12] & 3'b011;
            result_o.instruction.mem_ctrl.sign_extend = 1'b1;
        end
        // LH
        if ((instruction_i & 32'h0000707f) == 32'h00001003) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_LH;
            result_o.instruction.exec_class = EXEC_MEM;
            result_o.instruction.immediate_kind = IMM_I;
            result_o.instruction.fu_class = FU_LSU;

            result_o.instruction.dst = operand(REG_INT, instruction_i[11 : 7]);
            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);

            result_o.instruction.int_ctrl.word_op = 1'b0;
            result_o.instruction.int_ctrl.unsigned_op = 1'b0;

            result_o.instruction.mem_ctrl.load = 1'b1;
            result_o.instruction.mem_ctrl.store = 1'b0;
            result_o.instruction.mem_ctrl.size_log2 = instruction_i[14 : 12] & 3'b011;
            result_o.instruction.mem_ctrl.sign_extend = 1'b1;
        end
        // LW
        if ((instruction_i & 32'h0000707f) == 32'h00002003) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_LW;
            result_o.instruction.exec_class = EXEC_MEM;
            result_o.instruction.immediate_kind = IMM_I;
            result_o.instruction.fu_class = FU_LSU;

            result_o.instruction.dst = operand(REG_INT, instruction_i[11 : 7]);
            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);

            result_o.instruction.int_ctrl.word_op = 1'b0;
            result_o.instruction.int_ctrl.unsigned_op = 1'b0;

            result_o.instruction.mem_ctrl.load = 1'b1;
            result_o.instruction.mem_ctrl.store = 1'b0;
            result_o.instruction.mem_ctrl.size_log2 = instruction_i[14 : 12] & 3'b011;
            result_o.instruction.mem_ctrl.sign_extend = 1'b1;
        end
        // LBU
        if ((instruction_i & 32'h0000707f) == 32'h00004003) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_LBU;
            result_o.instruction.exec_class = EXEC_MEM;
            result_o.instruction.immediate_kind = IMM_I;
            result_o.instruction.fu_class = FU_LSU;

            result_o.instruction.dst = operand(REG_INT, instruction_i[11 : 7]);
            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);

            result_o.instruction.int_ctrl.word_op = 1'b0;
            result_o.instruction.int_ctrl.unsigned_op = 1'b1;

            result_o.instruction.mem_ctrl.load = 1'b1;
            result_o.instruction.mem_ctrl.store = 1'b0;
            result_o.instruction.mem_ctrl.size_log2 = instruction_i[14 : 12] & 3'b011;
            result_o.instruction.mem_ctrl.sign_extend = 1'b0;
        end
        // LHU
        if ((instruction_i & 32'h0000707f) == 32'h00005003) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_LHU;
            result_o.instruction.exec_class = EXEC_MEM;
            result_o.instruction.immediate_kind = IMM_I;
            result_o.instruction.fu_class = FU_LSU;

            result_o.instruction.dst = operand(REG_INT, instruction_i[11 : 7]);
            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);

            result_o.instruction.int_ctrl.word_op = 1'b0;
            result_o.instruction.int_ctrl.unsigned_op = 1'b1;

            result_o.instruction.mem_ctrl.load = 1'b1;
            result_o.instruction.mem_ctrl.store = 1'b0;
            result_o.instruction.mem_ctrl.size_log2 = instruction_i[14 : 12] & 3'b011;
            result_o.instruction.mem_ctrl.sign_extend = 1'b0;
        end
        // SB
        if ((instruction_i & 32'h0000707f) == 32'h00000023) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_SB;
            result_o.instruction.exec_class = EXEC_MEM;
            result_o.instruction.immediate_kind = IMM_S;
            result_o.instruction.fu_class = FU_LSU;

            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[24 : 20]);

            result_o.instruction.int_ctrl.word_op = 1'b0;
            result_o.instruction.int_ctrl.unsigned_op = 1'b0;

            result_o.instruction.mem_ctrl.load = 1'b0;
            result_o.instruction.mem_ctrl.store = 1'b1;
            result_o.instruction.mem_ctrl.size_log2 = instruction_i[14 : 12] & 3'b011;
            result_o.instruction.mem_ctrl.sign_extend = 1'b0;
        end
        // SH
        if ((instruction_i & 32'h0000707f) == 32'h00001023) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_SH;
            result_o.instruction.exec_class = EXEC_MEM;
            result_o.instruction.immediate_kind = IMM_S;
            result_o.instruction.fu_class = FU_LSU;

            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[24 : 20]);

            result_o.instruction.int_ctrl.word_op = 1'b0;
            result_o.instruction.int_ctrl.unsigned_op = 1'b0;

            result_o.instruction.mem_ctrl.load = 1'b0;
            result_o.instruction.mem_ctrl.store = 1'b1;
            result_o.instruction.mem_ctrl.size_log2 = instruction_i[14 : 12] & 3'b011;
            result_o.instruction.mem_ctrl.sign_extend = 1'b0;
        end
        // SW
        if ((instruction_i & 32'h0000707f) == 32'h00002023) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_SW;
            result_o.instruction.exec_class = EXEC_MEM;
            result_o.instruction.immediate_kind = IMM_S;
            result_o.instruction.fu_class = FU_LSU;

            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[24 : 20]);

            result_o.instruction.int_ctrl.word_op = 1'b0;
            result_o.instruction.int_ctrl.unsigned_op = 1'b0;

            result_o.instruction.mem_ctrl.load = 1'b0;
            result_o.instruction.mem_ctrl.store = 1'b1;
            result_o.instruction.mem_ctrl.size_log2 = instruction_i[14 : 12] & 3'b011;
            result_o.instruction.mem_ctrl.sign_extend = 1'b0;
        end
        // VLM.V
        if ((instruction_i & 32'hfff0707f) == 32'h02b00007) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VLOAD;
            result_o.instruction.exec_class = EXEC_MEM;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_LSU;

            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.mem_ctrl.load = 1'b1;
            result_o.instruction.mem_ctrl.store = 1'b0;
            result_o.instruction.mem_ctrl.size_log2 = 3'b000;
            result_o.instruction.mem_ctrl.sign_extend = 1'b0;

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_MEMORY;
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

            result_o.instruction.vec_ctrl.memory_mode = instruction_i[27 : 26];
            result_o.instruction.vec_ctrl.nf = instruction_i[31 : 29];
            result_o.instruction.vec_ctrl.eew = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.eew_is_index = instruction_i[26];
            result_o.instruction.vec_ctrl.fault_only_first = 1'b0;
            result_o.instruction.vec_ctrl.mask_transfer = 1'b1;

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VSM.V
        if ((instruction_i & 32'hfff0707f) == 32'h02b00027) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VSTORE;
            result_o.instruction.exec_class = EXEC_MEM;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_LSU;

            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.src[1] = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.mem_ctrl.load = 1'b0;
            result_o.instruction.mem_ctrl.store = 1'b1;
            result_o.instruction.mem_ctrl.size_log2 = 3'b000;
            result_o.instruction.mem_ctrl.sign_extend = 1'b0;

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_MEMORY;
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
            result_o.instruction.vec_ctrl.memory_mode = instruction_i[27 : 26];
            result_o.instruction.vec_ctrl.nf = instruction_i[31 : 29];
            result_o.instruction.vec_ctrl.eew = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.eew_is_index = instruction_i[26];
            result_o.instruction.vec_ctrl.fault_only_first = 1'b0;
            result_o.instruction.vec_ctrl.mask_transfer = 1'b1;

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VLE8.V
        if ((instruction_i & 32'h1df0707f) == 32'h00000007 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VLOAD;
            result_o.instruction.exec_class = EXEC_MEM;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_LSU;

            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.mem_ctrl.load = 1'b1;
            result_o.instruction.mem_ctrl.store = 1'b0;
            result_o.instruction.mem_ctrl.size_log2 = 3'b000;
            result_o.instruction.mem_ctrl.sign_extend = 1'b0;

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_MEMORY;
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

            result_o.instruction.vec_ctrl.memory_mode = instruction_i[27 : 26];
            result_o.instruction.vec_ctrl.nf = instruction_i[31 : 29];
            result_o.instruction.vec_ctrl.eew = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.eew_is_index = instruction_i[26];
            result_o.instruction.vec_ctrl.fault_only_first = 1'b0;
            result_o.instruction.vec_ctrl.mask_transfer = 1'b0;

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VLE16.V
        if ((instruction_i & 32'h1df0707f) == 32'h00005007 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VLOAD;
            result_o.instruction.exec_class = EXEC_MEM;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_LSU;

            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.mem_ctrl.load = 1'b1;
            result_o.instruction.mem_ctrl.store = 1'b0;
            result_o.instruction.mem_ctrl.size_log2 = 3'b000;
            result_o.instruction.mem_ctrl.sign_extend = 1'b0;

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_MEMORY;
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

            result_o.instruction.vec_ctrl.memory_mode = instruction_i[27 : 26];
            result_o.instruction.vec_ctrl.nf = instruction_i[31 : 29];
            result_o.instruction.vec_ctrl.eew = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.eew_is_index = instruction_i[26];
            result_o.instruction.vec_ctrl.fault_only_first = 1'b0;
            result_o.instruction.vec_ctrl.mask_transfer = 1'b0;

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VLE32.V
        if ((instruction_i & 32'h1df0707f) == 32'h00006007 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VLOAD;
            result_o.instruction.exec_class = EXEC_MEM;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_LSU;

            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.mem_ctrl.load = 1'b1;
            result_o.instruction.mem_ctrl.store = 1'b0;
            result_o.instruction.mem_ctrl.size_log2 = 3'b000;
            result_o.instruction.mem_ctrl.sign_extend = 1'b0;

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_MEMORY;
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

            result_o.instruction.vec_ctrl.memory_mode = instruction_i[27 : 26];
            result_o.instruction.vec_ctrl.nf = instruction_i[31 : 29];
            result_o.instruction.vec_ctrl.eew = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.eew_is_index = instruction_i[26];
            result_o.instruction.vec_ctrl.fault_only_first = 1'b0;
            result_o.instruction.vec_ctrl.mask_transfer = 1'b0;

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VLE64.V
        if ((instruction_i & 32'h1df0707f) == 32'h00007007 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VLOAD;
            result_o.instruction.exec_class = EXEC_MEM;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_LSU;

            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.mem_ctrl.load = 1'b1;
            result_o.instruction.mem_ctrl.store = 1'b0;
            result_o.instruction.mem_ctrl.size_log2 = 3'b000;
            result_o.instruction.mem_ctrl.sign_extend = 1'b0;

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_MEMORY;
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

            result_o.instruction.vec_ctrl.memory_mode = instruction_i[27 : 26];
            result_o.instruction.vec_ctrl.nf = instruction_i[31 : 29];
            result_o.instruction.vec_ctrl.eew = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.eew_is_index = instruction_i[26];
            result_o.instruction.vec_ctrl.fault_only_first = 1'b0;
            result_o.instruction.vec_ctrl.mask_transfer = 1'b0;

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VSE8.V
        if ((instruction_i & 32'h1df0707f) == 32'h00000027) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VSTORE;
            result_o.instruction.exec_class = EXEC_MEM;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_LSU;

            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.src[1] = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.mem_ctrl.load = 1'b0;
            result_o.instruction.mem_ctrl.store = 1'b1;
            result_o.instruction.mem_ctrl.size_log2 = 3'b000;
            result_o.instruction.mem_ctrl.sign_extend = 1'b0;

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_MEMORY;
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
            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.vec_ctrl.memory_mode = instruction_i[27 : 26];
            result_o.instruction.vec_ctrl.nf = instruction_i[31 : 29];
            result_o.instruction.vec_ctrl.eew = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.eew_is_index = instruction_i[26];
            result_o.instruction.vec_ctrl.fault_only_first = 1'b0;
            result_o.instruction.vec_ctrl.mask_transfer = 1'b0;

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VSE16.V
        if ((instruction_i & 32'h1df0707f) == 32'h00005027) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VSTORE;
            result_o.instruction.exec_class = EXEC_MEM;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_LSU;

            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.src[1] = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.mem_ctrl.load = 1'b0;
            result_o.instruction.mem_ctrl.store = 1'b1;
            result_o.instruction.mem_ctrl.size_log2 = 3'b000;
            result_o.instruction.mem_ctrl.sign_extend = 1'b0;

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_MEMORY;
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
            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.vec_ctrl.memory_mode = instruction_i[27 : 26];
            result_o.instruction.vec_ctrl.nf = instruction_i[31 : 29];
            result_o.instruction.vec_ctrl.eew = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.eew_is_index = instruction_i[26];
            result_o.instruction.vec_ctrl.fault_only_first = 1'b0;
            result_o.instruction.vec_ctrl.mask_transfer = 1'b0;

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VSE32.V
        if ((instruction_i & 32'h1df0707f) == 32'h00006027) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VSTORE;
            result_o.instruction.exec_class = EXEC_MEM;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_LSU;

            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.src[1] = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.mem_ctrl.load = 1'b0;
            result_o.instruction.mem_ctrl.store = 1'b1;
            result_o.instruction.mem_ctrl.size_log2 = 3'b000;
            result_o.instruction.mem_ctrl.sign_extend = 1'b0;

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_MEMORY;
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
            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.vec_ctrl.memory_mode = instruction_i[27 : 26];
            result_o.instruction.vec_ctrl.nf = instruction_i[31 : 29];
            result_o.instruction.vec_ctrl.eew = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.eew_is_index = instruction_i[26];
            result_o.instruction.vec_ctrl.fault_only_first = 1'b0;
            result_o.instruction.vec_ctrl.mask_transfer = 1'b0;

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VSE64.V
        if ((instruction_i & 32'h1df0707f) == 32'h00007027) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VSTORE;
            result_o.instruction.exec_class = EXEC_MEM;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_LSU;

            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.src[1] = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.mem_ctrl.load = 1'b0;
            result_o.instruction.mem_ctrl.store = 1'b1;
            result_o.instruction.mem_ctrl.size_log2 = 3'b000;
            result_o.instruction.mem_ctrl.sign_extend = 1'b0;

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_MEMORY;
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
            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.vec_ctrl.memory_mode = instruction_i[27 : 26];
            result_o.instruction.vec_ctrl.nf = instruction_i[31 : 29];
            result_o.instruction.vec_ctrl.eew = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.eew_is_index = instruction_i[26];
            result_o.instruction.vec_ctrl.fault_only_first = 1'b0;
            result_o.instruction.vec_ctrl.mask_transfer = 1'b0;

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VLUXEI8.V
        if ((instruction_i & 32'h1c00707f) == 32'h04000007 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VLOAD;
            result_o.instruction.exec_class = EXEC_MEM;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_LSU;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.mem_ctrl.load = 1'b1;
            result_o.instruction.mem_ctrl.store = 1'b0;
            result_o.instruction.mem_ctrl.size_log2 = 3'b000;
            result_o.instruction.mem_ctrl.sign_extend = 1'b0;

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_MEMORY;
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

            result_o.instruction.vec_ctrl.memory_mode = instruction_i[27 : 26];
            result_o.instruction.vec_ctrl.nf = instruction_i[31 : 29];
            result_o.instruction.vec_ctrl.eew = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.eew_is_index = instruction_i[26];
            result_o.instruction.vec_ctrl.fault_only_first = 1'b0;
            result_o.instruction.vec_ctrl.mask_transfer = 1'b0;

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VLUXEI16.V
        if ((instruction_i & 32'h1c00707f) == 32'h04005007 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VLOAD;
            result_o.instruction.exec_class = EXEC_MEM;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_LSU;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.mem_ctrl.load = 1'b1;
            result_o.instruction.mem_ctrl.store = 1'b0;
            result_o.instruction.mem_ctrl.size_log2 = 3'b000;
            result_o.instruction.mem_ctrl.sign_extend = 1'b0;

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_MEMORY;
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

            result_o.instruction.vec_ctrl.memory_mode = instruction_i[27 : 26];
            result_o.instruction.vec_ctrl.nf = instruction_i[31 : 29];
            result_o.instruction.vec_ctrl.eew = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.eew_is_index = instruction_i[26];
            result_o.instruction.vec_ctrl.fault_only_first = 1'b0;
            result_o.instruction.vec_ctrl.mask_transfer = 1'b0;

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VLUXEI32.V
        if ((instruction_i & 32'h1c00707f) == 32'h04006007 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VLOAD;
            result_o.instruction.exec_class = EXEC_MEM;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_LSU;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.mem_ctrl.load = 1'b1;
            result_o.instruction.mem_ctrl.store = 1'b0;
            result_o.instruction.mem_ctrl.size_log2 = 3'b000;
            result_o.instruction.mem_ctrl.sign_extend = 1'b0;

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_MEMORY;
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

            result_o.instruction.vec_ctrl.memory_mode = instruction_i[27 : 26];
            result_o.instruction.vec_ctrl.nf = instruction_i[31 : 29];
            result_o.instruction.vec_ctrl.eew = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.eew_is_index = instruction_i[26];
            result_o.instruction.vec_ctrl.fault_only_first = 1'b0;
            result_o.instruction.vec_ctrl.mask_transfer = 1'b0;

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VLUXEI64.V
        if ((instruction_i & 32'h1c00707f) == 32'h04007007 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VLOAD;
            result_o.instruction.exec_class = EXEC_MEM;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_LSU;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.mem_ctrl.load = 1'b1;
            result_o.instruction.mem_ctrl.store = 1'b0;
            result_o.instruction.mem_ctrl.size_log2 = 3'b000;
            result_o.instruction.mem_ctrl.sign_extend = 1'b0;

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_MEMORY;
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

            result_o.instruction.vec_ctrl.memory_mode = instruction_i[27 : 26];
            result_o.instruction.vec_ctrl.nf = instruction_i[31 : 29];
            result_o.instruction.vec_ctrl.eew = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.eew_is_index = instruction_i[26];
            result_o.instruction.vec_ctrl.fault_only_first = 1'b0;
            result_o.instruction.vec_ctrl.mask_transfer = 1'b0;

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VSUXEI8.V
        if ((instruction_i & 32'h1c00707f) == 32'h04000027) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VSTORE;
            result_o.instruction.exec_class = EXEC_MEM;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_LSU;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.src[2] = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.mem_ctrl.load = 1'b0;
            result_o.instruction.mem_ctrl.store = 1'b1;
            result_o.instruction.mem_ctrl.size_log2 = 3'b000;
            result_o.instruction.mem_ctrl.sign_extend = 1'b0;

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_MEMORY;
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
            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.vec_ctrl.memory_mode = instruction_i[27 : 26];
            result_o.instruction.vec_ctrl.nf = instruction_i[31 : 29];
            result_o.instruction.vec_ctrl.eew = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.eew_is_index = instruction_i[26];
            result_o.instruction.vec_ctrl.fault_only_first = 1'b0;
            result_o.instruction.vec_ctrl.mask_transfer = 1'b0;

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VSUXEI16.V
        if ((instruction_i & 32'h1c00707f) == 32'h04005027) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VSTORE;
            result_o.instruction.exec_class = EXEC_MEM;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_LSU;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.src[2] = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.mem_ctrl.load = 1'b0;
            result_o.instruction.mem_ctrl.store = 1'b1;
            result_o.instruction.mem_ctrl.size_log2 = 3'b000;
            result_o.instruction.mem_ctrl.sign_extend = 1'b0;

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_MEMORY;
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
            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.vec_ctrl.memory_mode = instruction_i[27 : 26];
            result_o.instruction.vec_ctrl.nf = instruction_i[31 : 29];
            result_o.instruction.vec_ctrl.eew = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.eew_is_index = instruction_i[26];
            result_o.instruction.vec_ctrl.fault_only_first = 1'b0;
            result_o.instruction.vec_ctrl.mask_transfer = 1'b0;

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VSUXEI32.V
        if ((instruction_i & 32'h1c00707f) == 32'h04006027) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VSTORE;
            result_o.instruction.exec_class = EXEC_MEM;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_LSU;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.src[2] = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.mem_ctrl.load = 1'b0;
            result_o.instruction.mem_ctrl.store = 1'b1;
            result_o.instruction.mem_ctrl.size_log2 = 3'b000;
            result_o.instruction.mem_ctrl.sign_extend = 1'b0;

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_MEMORY;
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
            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.vec_ctrl.memory_mode = instruction_i[27 : 26];
            result_o.instruction.vec_ctrl.nf = instruction_i[31 : 29];
            result_o.instruction.vec_ctrl.eew = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.eew_is_index = instruction_i[26];
            result_o.instruction.vec_ctrl.fault_only_first = 1'b0;
            result_o.instruction.vec_ctrl.mask_transfer = 1'b0;

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VSUXEI64.V
        if ((instruction_i & 32'h1c00707f) == 32'h04007027) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VSTORE;
            result_o.instruction.exec_class = EXEC_MEM;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_LSU;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.src[2] = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.mem_ctrl.load = 1'b0;
            result_o.instruction.mem_ctrl.store = 1'b1;
            result_o.instruction.mem_ctrl.size_log2 = 3'b000;
            result_o.instruction.mem_ctrl.sign_extend = 1'b0;

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_MEMORY;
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
            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.vec_ctrl.memory_mode = instruction_i[27 : 26];
            result_o.instruction.vec_ctrl.nf = instruction_i[31 : 29];
            result_o.instruction.vec_ctrl.eew = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.eew_is_index = instruction_i[26];
            result_o.instruction.vec_ctrl.fault_only_first = 1'b0;
            result_o.instruction.vec_ctrl.mask_transfer = 1'b0;

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VLSE8.V
        if ((instruction_i & 32'h1c00707f) == 32'h08000007 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VLOAD;
            result_o.instruction.exec_class = EXEC_MEM;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_LSU;

            result_o.instruction.src[0] = operand(REG_INT, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.mem_ctrl.load = 1'b1;
            result_o.instruction.mem_ctrl.store = 1'b0;
            result_o.instruction.mem_ctrl.size_log2 = 3'b000;
            result_o.instruction.mem_ctrl.sign_extend = 1'b0;

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_MEMORY;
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

            result_o.instruction.vec_ctrl.memory_mode = instruction_i[27 : 26];
            result_o.instruction.vec_ctrl.nf = instruction_i[31 : 29];
            result_o.instruction.vec_ctrl.eew = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.eew_is_index = instruction_i[26];
            result_o.instruction.vec_ctrl.fault_only_first = 1'b0;
            result_o.instruction.vec_ctrl.mask_transfer = 1'b0;

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VLSE16.V
        if ((instruction_i & 32'h1c00707f) == 32'h08005007 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VLOAD;
            result_o.instruction.exec_class = EXEC_MEM;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_LSU;

            result_o.instruction.src[0] = operand(REG_INT, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.mem_ctrl.load = 1'b1;
            result_o.instruction.mem_ctrl.store = 1'b0;
            result_o.instruction.mem_ctrl.size_log2 = 3'b000;
            result_o.instruction.mem_ctrl.sign_extend = 1'b0;

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_MEMORY;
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

            result_o.instruction.vec_ctrl.memory_mode = instruction_i[27 : 26];
            result_o.instruction.vec_ctrl.nf = instruction_i[31 : 29];
            result_o.instruction.vec_ctrl.eew = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.eew_is_index = instruction_i[26];
            result_o.instruction.vec_ctrl.fault_only_first = 1'b0;
            result_o.instruction.vec_ctrl.mask_transfer = 1'b0;

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VLSE32.V
        if ((instruction_i & 32'h1c00707f) == 32'h08006007 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VLOAD;
            result_o.instruction.exec_class = EXEC_MEM;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_LSU;

            result_o.instruction.src[0] = operand(REG_INT, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.mem_ctrl.load = 1'b1;
            result_o.instruction.mem_ctrl.store = 1'b0;
            result_o.instruction.mem_ctrl.size_log2 = 3'b000;
            result_o.instruction.mem_ctrl.sign_extend = 1'b0;

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_MEMORY;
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

            result_o.instruction.vec_ctrl.memory_mode = instruction_i[27 : 26];
            result_o.instruction.vec_ctrl.nf = instruction_i[31 : 29];
            result_o.instruction.vec_ctrl.eew = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.eew_is_index = instruction_i[26];
            result_o.instruction.vec_ctrl.fault_only_first = 1'b0;
            result_o.instruction.vec_ctrl.mask_transfer = 1'b0;

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VLSE64.V
        if ((instruction_i & 32'h1c00707f) == 32'h08007007 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VLOAD;
            result_o.instruction.exec_class = EXEC_MEM;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_LSU;

            result_o.instruction.src[0] = operand(REG_INT, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.mem_ctrl.load = 1'b1;
            result_o.instruction.mem_ctrl.store = 1'b0;
            result_o.instruction.mem_ctrl.size_log2 = 3'b000;
            result_o.instruction.mem_ctrl.sign_extend = 1'b0;

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_MEMORY;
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

            result_o.instruction.vec_ctrl.memory_mode = instruction_i[27 : 26];
            result_o.instruction.vec_ctrl.nf = instruction_i[31 : 29];
            result_o.instruction.vec_ctrl.eew = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.eew_is_index = instruction_i[26];
            result_o.instruction.vec_ctrl.fault_only_first = 1'b0;
            result_o.instruction.vec_ctrl.mask_transfer = 1'b0;

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VSSE8.V
        if ((instruction_i & 32'h1c00707f) == 32'h08000027) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VSTORE;
            result_o.instruction.exec_class = EXEC_MEM;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_LSU;

            result_o.instruction.src[0] = operand(REG_INT, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.src[2] = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.mem_ctrl.load = 1'b0;
            result_o.instruction.mem_ctrl.store = 1'b1;
            result_o.instruction.mem_ctrl.size_log2 = 3'b000;
            result_o.instruction.mem_ctrl.sign_extend = 1'b0;

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_MEMORY;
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
            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.vec_ctrl.memory_mode = instruction_i[27 : 26];
            result_o.instruction.vec_ctrl.nf = instruction_i[31 : 29];
            result_o.instruction.vec_ctrl.eew = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.eew_is_index = instruction_i[26];
            result_o.instruction.vec_ctrl.fault_only_first = 1'b0;
            result_o.instruction.vec_ctrl.mask_transfer = 1'b0;

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VSSE16.V
        if ((instruction_i & 32'h1c00707f) == 32'h08005027) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VSTORE;
            result_o.instruction.exec_class = EXEC_MEM;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_LSU;

            result_o.instruction.src[0] = operand(REG_INT, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.src[2] = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.mem_ctrl.load = 1'b0;
            result_o.instruction.mem_ctrl.store = 1'b1;
            result_o.instruction.mem_ctrl.size_log2 = 3'b000;
            result_o.instruction.mem_ctrl.sign_extend = 1'b0;

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_MEMORY;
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
            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.vec_ctrl.memory_mode = instruction_i[27 : 26];
            result_o.instruction.vec_ctrl.nf = instruction_i[31 : 29];
            result_o.instruction.vec_ctrl.eew = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.eew_is_index = instruction_i[26];
            result_o.instruction.vec_ctrl.fault_only_first = 1'b0;
            result_o.instruction.vec_ctrl.mask_transfer = 1'b0;

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VSSE32.V
        if ((instruction_i & 32'h1c00707f) == 32'h08006027) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VSTORE;
            result_o.instruction.exec_class = EXEC_MEM;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_LSU;

            result_o.instruction.src[0] = operand(REG_INT, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.src[2] = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.mem_ctrl.load = 1'b0;
            result_o.instruction.mem_ctrl.store = 1'b1;
            result_o.instruction.mem_ctrl.size_log2 = 3'b000;
            result_o.instruction.mem_ctrl.sign_extend = 1'b0;

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_MEMORY;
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
            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.vec_ctrl.memory_mode = instruction_i[27 : 26];
            result_o.instruction.vec_ctrl.nf = instruction_i[31 : 29];
            result_o.instruction.vec_ctrl.eew = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.eew_is_index = instruction_i[26];
            result_o.instruction.vec_ctrl.fault_only_first = 1'b0;
            result_o.instruction.vec_ctrl.mask_transfer = 1'b0;

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VSSE64.V
        if ((instruction_i & 32'h1c00707f) == 32'h08007027) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VSTORE;
            result_o.instruction.exec_class = EXEC_MEM;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_LSU;

            result_o.instruction.src[0] = operand(REG_INT, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.src[2] = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.mem_ctrl.load = 1'b0;
            result_o.instruction.mem_ctrl.store = 1'b1;
            result_o.instruction.mem_ctrl.size_log2 = 3'b000;
            result_o.instruction.mem_ctrl.sign_extend = 1'b0;

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_MEMORY;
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
            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.vec_ctrl.memory_mode = instruction_i[27 : 26];
            result_o.instruction.vec_ctrl.nf = instruction_i[31 : 29];
            result_o.instruction.vec_ctrl.eew = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.eew_is_index = instruction_i[26];
            result_o.instruction.vec_ctrl.fault_only_first = 1'b0;
            result_o.instruction.vec_ctrl.mask_transfer = 1'b0;

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VLOXEI8.V
        if ((instruction_i & 32'h1c00707f) == 32'h0c000007 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VLOAD;
            result_o.instruction.exec_class = EXEC_MEM;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_LSU;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.mem_ctrl.load = 1'b1;
            result_o.instruction.mem_ctrl.store = 1'b0;
            result_o.instruction.mem_ctrl.size_log2 = 3'b000;
            result_o.instruction.mem_ctrl.sign_extend = 1'b0;

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_MEMORY;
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

            result_o.instruction.vec_ctrl.memory_mode = instruction_i[27 : 26];
            result_o.instruction.vec_ctrl.nf = instruction_i[31 : 29];
            result_o.instruction.vec_ctrl.eew = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.eew_is_index = instruction_i[26];
            result_o.instruction.vec_ctrl.fault_only_first = 1'b0;
            result_o.instruction.vec_ctrl.mask_transfer = 1'b0;

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VLOXEI16.V
        if ((instruction_i & 32'h1c00707f) == 32'h0c005007 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VLOAD;
            result_o.instruction.exec_class = EXEC_MEM;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_LSU;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.mem_ctrl.load = 1'b1;
            result_o.instruction.mem_ctrl.store = 1'b0;
            result_o.instruction.mem_ctrl.size_log2 = 3'b000;
            result_o.instruction.mem_ctrl.sign_extend = 1'b0;

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_MEMORY;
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

            result_o.instruction.vec_ctrl.memory_mode = instruction_i[27 : 26];
            result_o.instruction.vec_ctrl.nf = instruction_i[31 : 29];
            result_o.instruction.vec_ctrl.eew = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.eew_is_index = instruction_i[26];
            result_o.instruction.vec_ctrl.fault_only_first = 1'b0;
            result_o.instruction.vec_ctrl.mask_transfer = 1'b0;

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VLOXEI32.V
        if ((instruction_i & 32'h1c00707f) == 32'h0c006007 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VLOAD;
            result_o.instruction.exec_class = EXEC_MEM;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_LSU;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.mem_ctrl.load = 1'b1;
            result_o.instruction.mem_ctrl.store = 1'b0;
            result_o.instruction.mem_ctrl.size_log2 = 3'b000;
            result_o.instruction.mem_ctrl.sign_extend = 1'b0;

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_MEMORY;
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

            result_o.instruction.vec_ctrl.memory_mode = instruction_i[27 : 26];
            result_o.instruction.vec_ctrl.nf = instruction_i[31 : 29];
            result_o.instruction.vec_ctrl.eew = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.eew_is_index = instruction_i[26];
            result_o.instruction.vec_ctrl.fault_only_first = 1'b0;
            result_o.instruction.vec_ctrl.mask_transfer = 1'b0;

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VLOXEI64.V
        if ((instruction_i & 32'h1c00707f) == 32'h0c007007 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VLOAD;
            result_o.instruction.exec_class = EXEC_MEM;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_LSU;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.mem_ctrl.load = 1'b1;
            result_o.instruction.mem_ctrl.store = 1'b0;
            result_o.instruction.mem_ctrl.size_log2 = 3'b000;
            result_o.instruction.mem_ctrl.sign_extend = 1'b0;

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_MEMORY;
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

            result_o.instruction.vec_ctrl.memory_mode = instruction_i[27 : 26];
            result_o.instruction.vec_ctrl.nf = instruction_i[31 : 29];
            result_o.instruction.vec_ctrl.eew = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.eew_is_index = instruction_i[26];
            result_o.instruction.vec_ctrl.fault_only_first = 1'b0;
            result_o.instruction.vec_ctrl.mask_transfer = 1'b0;

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VSOXEI8.V
        if ((instruction_i & 32'h1c00707f) == 32'h0c000027) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VSTORE;
            result_o.instruction.exec_class = EXEC_MEM;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_LSU;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.src[2] = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.mem_ctrl.load = 1'b0;
            result_o.instruction.mem_ctrl.store = 1'b1;
            result_o.instruction.mem_ctrl.size_log2 = 3'b000;
            result_o.instruction.mem_ctrl.sign_extend = 1'b0;

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_MEMORY;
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
            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.vec_ctrl.memory_mode = instruction_i[27 : 26];
            result_o.instruction.vec_ctrl.nf = instruction_i[31 : 29];
            result_o.instruction.vec_ctrl.eew = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.eew_is_index = instruction_i[26];
            result_o.instruction.vec_ctrl.fault_only_first = 1'b0;
            result_o.instruction.vec_ctrl.mask_transfer = 1'b0;

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VSOXEI16.V
        if ((instruction_i & 32'h1c00707f) == 32'h0c005027) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VSTORE;
            result_o.instruction.exec_class = EXEC_MEM;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_LSU;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.src[2] = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.mem_ctrl.load = 1'b0;
            result_o.instruction.mem_ctrl.store = 1'b1;
            result_o.instruction.mem_ctrl.size_log2 = 3'b000;
            result_o.instruction.mem_ctrl.sign_extend = 1'b0;

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_MEMORY;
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
            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.vec_ctrl.memory_mode = instruction_i[27 : 26];
            result_o.instruction.vec_ctrl.nf = instruction_i[31 : 29];
            result_o.instruction.vec_ctrl.eew = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.eew_is_index = instruction_i[26];
            result_o.instruction.vec_ctrl.fault_only_first = 1'b0;
            result_o.instruction.vec_ctrl.mask_transfer = 1'b0;

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VSOXEI32.V
        if ((instruction_i & 32'h1c00707f) == 32'h0c006027) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VSTORE;
            result_o.instruction.exec_class = EXEC_MEM;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_LSU;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.src[2] = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.mem_ctrl.load = 1'b0;
            result_o.instruction.mem_ctrl.store = 1'b1;
            result_o.instruction.mem_ctrl.size_log2 = 3'b000;
            result_o.instruction.mem_ctrl.sign_extend = 1'b0;

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_MEMORY;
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
            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.vec_ctrl.memory_mode = instruction_i[27 : 26];
            result_o.instruction.vec_ctrl.nf = instruction_i[31 : 29];
            result_o.instruction.vec_ctrl.eew = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.eew_is_index = instruction_i[26];
            result_o.instruction.vec_ctrl.fault_only_first = 1'b0;
            result_o.instruction.vec_ctrl.mask_transfer = 1'b0;

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VSOXEI64.V
        if ((instruction_i & 32'h1c00707f) == 32'h0c007027) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VSTORE;
            result_o.instruction.exec_class = EXEC_MEM;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_LSU;

            result_o.instruction.src[0] = operand(REG_VEC, instruction_i[24 : 20]);
            result_o.instruction.src[1] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.src[2] = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.mem_ctrl.load = 1'b0;
            result_o.instruction.mem_ctrl.store = 1'b1;
            result_o.instruction.mem_ctrl.size_log2 = 3'b000;
            result_o.instruction.mem_ctrl.sign_extend = 1'b0;

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_MEMORY;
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
            result_o.instruction.vec_ctrl.mask_kind =
                instruction_i[25] ? VMASK_NONE : VMASK_PREDICATE;

            if (!instruction_i[25])
                result_o.instruction.mask_src = operand(REG_VEC, 5'd0);

            result_o.instruction.vec_ctrl.memory_mode = instruction_i[27 : 26];
            result_o.instruction.vec_ctrl.nf = instruction_i[31 : 29];
            result_o.instruction.vec_ctrl.eew = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.eew_is_index = instruction_i[26];
            result_o.instruction.vec_ctrl.fault_only_first = 1'b0;
            result_o.instruction.vec_ctrl.mask_transfer = 1'b0;

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VLE8FF.V
        if ((instruction_i & 32'h1df0707f) == 32'h01000007 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VLOAD;
            result_o.instruction.exec_class = EXEC_MEM;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_LSU;

            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.mem_ctrl.load = 1'b1;
            result_o.instruction.mem_ctrl.store = 1'b0;
            result_o.instruction.mem_ctrl.size_log2 = 3'b000;
            result_o.instruction.mem_ctrl.sign_extend = 1'b0;

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_MEMORY;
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

            result_o.instruction.vec_ctrl.memory_mode = instruction_i[27 : 26];
            result_o.instruction.vec_ctrl.nf = instruction_i[31 : 29];
            result_o.instruction.vec_ctrl.eew = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.eew_is_index = instruction_i[26];
            result_o.instruction.vec_ctrl.fault_only_first = 1'b1;
            result_o.instruction.vec_ctrl.mask_transfer = 1'b0;

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VLE16FF.V
        if ((instruction_i & 32'h1df0707f) == 32'h01005007 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VLOAD;
            result_o.instruction.exec_class = EXEC_MEM;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_LSU;

            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.mem_ctrl.load = 1'b1;
            result_o.instruction.mem_ctrl.store = 1'b0;
            result_o.instruction.mem_ctrl.size_log2 = 3'b000;
            result_o.instruction.mem_ctrl.sign_extend = 1'b0;

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_MEMORY;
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

            result_o.instruction.vec_ctrl.memory_mode = instruction_i[27 : 26];
            result_o.instruction.vec_ctrl.nf = instruction_i[31 : 29];
            result_o.instruction.vec_ctrl.eew = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.eew_is_index = instruction_i[26];
            result_o.instruction.vec_ctrl.fault_only_first = 1'b1;
            result_o.instruction.vec_ctrl.mask_transfer = 1'b0;

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VLE32FF.V
        if ((instruction_i & 32'h1df0707f) == 32'h01006007 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VLOAD;
            result_o.instruction.exec_class = EXEC_MEM;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_LSU;

            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.mem_ctrl.load = 1'b1;
            result_o.instruction.mem_ctrl.store = 1'b0;
            result_o.instruction.mem_ctrl.size_log2 = 3'b000;
            result_o.instruction.mem_ctrl.sign_extend = 1'b0;

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_MEMORY;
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

            result_o.instruction.vec_ctrl.memory_mode = instruction_i[27 : 26];
            result_o.instruction.vec_ctrl.nf = instruction_i[31 : 29];
            result_o.instruction.vec_ctrl.eew = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.eew_is_index = instruction_i[26];
            result_o.instruction.vec_ctrl.fault_only_first = 1'b1;
            result_o.instruction.vec_ctrl.mask_transfer = 1'b0;

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VLE64FF.V
        if ((instruction_i & 32'h1df0707f) == 32'h01007007 &&
            (instruction_i[25] || instruction_i[11 : 7] != 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VLOAD;
            result_o.instruction.exec_class = EXEC_MEM;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_LSU;

            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.mem_ctrl.load = 1'b1;
            result_o.instruction.mem_ctrl.store = 1'b0;
            result_o.instruction.mem_ctrl.size_log2 = 3'b000;
            result_o.instruction.mem_ctrl.sign_extend = 1'b0;

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_MEMORY;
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

            result_o.instruction.vec_ctrl.memory_mode = instruction_i[27 : 26];
            result_o.instruction.vec_ctrl.nf = instruction_i[31 : 29];
            result_o.instruction.vec_ctrl.eew = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.eew_is_index = instruction_i[26];
            result_o.instruction.vec_ctrl.fault_only_first = 1'b1;
            result_o.instruction.vec_ctrl.mask_transfer = 1'b0;

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
            result_o.instruction.state_dependencies.vtype = 1'b1;
            result_o.instruction.state_dependencies.vl = 1'b1;
            result_o.instruction.state_dependencies.vector_group = 1'b1;
        end
        // VL1RE8.V
        if ((instruction_i & 32'hfff0707f) == 32'h02800007 &&
            ((instruction_i[11 : 7] & 5'd0) == 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VLOAD;
            result_o.instruction.exec_class = EXEC_MEM;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_LSU;

            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.mem_ctrl.load = 1'b1;
            result_o.instruction.mem_ctrl.store = 1'b0;
            result_o.instruction.mem_ctrl.size_log2 = 3'b000;
            result_o.instruction.mem_ctrl.sign_extend = 1'b0;

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_MEMORY;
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
            result_o.instruction.vec_ctrl.memory_mode = instruction_i[27 : 26];
            result_o.instruction.vec_ctrl.nf = instruction_i[31 : 29];
            result_o.instruction.vec_ctrl.eew = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.eew_is_index = instruction_i[26];
            result_o.instruction.vec_ctrl.fault_only_first = 1'b0;
            result_o.instruction.vec_ctrl.mask_transfer = 1'b0;

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
        end
        // VL1RE16.V
        if ((instruction_i & 32'hfff0707f) == 32'h02805007 &&
            ((instruction_i[11 : 7] & 5'd0) == 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VLOAD;
            result_o.instruction.exec_class = EXEC_MEM;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_LSU;

            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.mem_ctrl.load = 1'b1;
            result_o.instruction.mem_ctrl.store = 1'b0;
            result_o.instruction.mem_ctrl.size_log2 = 3'b000;
            result_o.instruction.mem_ctrl.sign_extend = 1'b0;

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_MEMORY;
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
            result_o.instruction.vec_ctrl.memory_mode = instruction_i[27 : 26];
            result_o.instruction.vec_ctrl.nf = instruction_i[31 : 29];
            result_o.instruction.vec_ctrl.eew = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.eew_is_index = instruction_i[26];
            result_o.instruction.vec_ctrl.fault_only_first = 1'b0;
            result_o.instruction.vec_ctrl.mask_transfer = 1'b0;

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
        end
        // VL1RE32.V
        if ((instruction_i & 32'hfff0707f) == 32'h02806007 &&
            ((instruction_i[11 : 7] & 5'd0) == 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VLOAD;
            result_o.instruction.exec_class = EXEC_MEM;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_LSU;

            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.mem_ctrl.load = 1'b1;
            result_o.instruction.mem_ctrl.store = 1'b0;
            result_o.instruction.mem_ctrl.size_log2 = 3'b000;
            result_o.instruction.mem_ctrl.sign_extend = 1'b0;

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_MEMORY;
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
            result_o.instruction.vec_ctrl.memory_mode = instruction_i[27 : 26];
            result_o.instruction.vec_ctrl.nf = instruction_i[31 : 29];
            result_o.instruction.vec_ctrl.eew = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.eew_is_index = instruction_i[26];
            result_o.instruction.vec_ctrl.fault_only_first = 1'b0;
            result_o.instruction.vec_ctrl.mask_transfer = 1'b0;

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
        end
        // VL1RE64.V
        if ((instruction_i & 32'hfff0707f) == 32'h02807007 &&
            ((instruction_i[11 : 7] & 5'd0) == 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VLOAD;
            result_o.instruction.exec_class = EXEC_MEM;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_LSU;

            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.mem_ctrl.load = 1'b1;
            result_o.instruction.mem_ctrl.store = 1'b0;
            result_o.instruction.mem_ctrl.size_log2 = 3'b000;
            result_o.instruction.mem_ctrl.sign_extend = 1'b0;

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_MEMORY;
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
            result_o.instruction.vec_ctrl.memory_mode = instruction_i[27 : 26];
            result_o.instruction.vec_ctrl.nf = instruction_i[31 : 29];
            result_o.instruction.vec_ctrl.eew = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.eew_is_index = instruction_i[26];
            result_o.instruction.vec_ctrl.fault_only_first = 1'b0;
            result_o.instruction.vec_ctrl.mask_transfer = 1'b0;

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
        end
        // VL2RE8.V
        if ((instruction_i & 32'hfff0707f) == 32'h22800007 &&
            ((instruction_i[11 : 7] & 5'd1) == 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VLOAD;
            result_o.instruction.exec_class = EXEC_MEM;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_LSU;

            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.mem_ctrl.load = 1'b1;
            result_o.instruction.mem_ctrl.store = 1'b0;
            result_o.instruction.mem_ctrl.size_log2 = 3'b000;
            result_o.instruction.mem_ctrl.sign_extend = 1'b0;

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_MEMORY;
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
            result_o.instruction.vec_ctrl.memory_mode = instruction_i[27 : 26];
            result_o.instruction.vec_ctrl.nf = instruction_i[31 : 29];
            result_o.instruction.vec_ctrl.eew = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.eew_is_index = instruction_i[26];
            result_o.instruction.vec_ctrl.fault_only_first = 1'b0;
            result_o.instruction.vec_ctrl.mask_transfer = 1'b0;

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
        end
        // VL2RE16.V
        if ((instruction_i & 32'hfff0707f) == 32'h22805007 &&
            ((instruction_i[11 : 7] & 5'd1) == 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VLOAD;
            result_o.instruction.exec_class = EXEC_MEM;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_LSU;

            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.mem_ctrl.load = 1'b1;
            result_o.instruction.mem_ctrl.store = 1'b0;
            result_o.instruction.mem_ctrl.size_log2 = 3'b000;
            result_o.instruction.mem_ctrl.sign_extend = 1'b0;

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_MEMORY;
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
            result_o.instruction.vec_ctrl.memory_mode = instruction_i[27 : 26];
            result_o.instruction.vec_ctrl.nf = instruction_i[31 : 29];
            result_o.instruction.vec_ctrl.eew = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.eew_is_index = instruction_i[26];
            result_o.instruction.vec_ctrl.fault_only_first = 1'b0;
            result_o.instruction.vec_ctrl.mask_transfer = 1'b0;

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
        end
        // VL2RE32.V
        if ((instruction_i & 32'hfff0707f) == 32'h22806007 &&
            ((instruction_i[11 : 7] & 5'd1) == 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VLOAD;
            result_o.instruction.exec_class = EXEC_MEM;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_LSU;

            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.mem_ctrl.load = 1'b1;
            result_o.instruction.mem_ctrl.store = 1'b0;
            result_o.instruction.mem_ctrl.size_log2 = 3'b000;
            result_o.instruction.mem_ctrl.sign_extend = 1'b0;

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_MEMORY;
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
            result_o.instruction.vec_ctrl.memory_mode = instruction_i[27 : 26];
            result_o.instruction.vec_ctrl.nf = instruction_i[31 : 29];
            result_o.instruction.vec_ctrl.eew = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.eew_is_index = instruction_i[26];
            result_o.instruction.vec_ctrl.fault_only_first = 1'b0;
            result_o.instruction.vec_ctrl.mask_transfer = 1'b0;

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
        end
        // VL2RE64.V
        if ((instruction_i & 32'hfff0707f) == 32'h22807007 &&
            ((instruction_i[11 : 7] & 5'd1) == 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VLOAD;
            result_o.instruction.exec_class = EXEC_MEM;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_LSU;

            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.mem_ctrl.load = 1'b1;
            result_o.instruction.mem_ctrl.store = 1'b0;
            result_o.instruction.mem_ctrl.size_log2 = 3'b000;
            result_o.instruction.mem_ctrl.sign_extend = 1'b0;

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_MEMORY;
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
            result_o.instruction.vec_ctrl.memory_mode = instruction_i[27 : 26];
            result_o.instruction.vec_ctrl.nf = instruction_i[31 : 29];
            result_o.instruction.vec_ctrl.eew = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.eew_is_index = instruction_i[26];
            result_o.instruction.vec_ctrl.fault_only_first = 1'b0;
            result_o.instruction.vec_ctrl.mask_transfer = 1'b0;

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
        end
        // VL4RE8.V
        if ((instruction_i & 32'hfff0707f) == 32'h62800007 &&
            ((instruction_i[11 : 7] & 5'd3) == 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VLOAD;
            result_o.instruction.exec_class = EXEC_MEM;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_LSU;

            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.mem_ctrl.load = 1'b1;
            result_o.instruction.mem_ctrl.store = 1'b0;
            result_o.instruction.mem_ctrl.size_log2 = 3'b000;
            result_o.instruction.mem_ctrl.sign_extend = 1'b0;

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_MEMORY;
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
            result_o.instruction.vec_ctrl.memory_mode = instruction_i[27 : 26];
            result_o.instruction.vec_ctrl.nf = instruction_i[31 : 29];
            result_o.instruction.vec_ctrl.eew = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.eew_is_index = instruction_i[26];
            result_o.instruction.vec_ctrl.fault_only_first = 1'b0;
            result_o.instruction.vec_ctrl.mask_transfer = 1'b0;

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
        end
        // VL4RE16.V
        if ((instruction_i & 32'hfff0707f) == 32'h62805007 &&
            ((instruction_i[11 : 7] & 5'd3) == 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VLOAD;
            result_o.instruction.exec_class = EXEC_MEM;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_LSU;

            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.mem_ctrl.load = 1'b1;
            result_o.instruction.mem_ctrl.store = 1'b0;
            result_o.instruction.mem_ctrl.size_log2 = 3'b000;
            result_o.instruction.mem_ctrl.sign_extend = 1'b0;

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_MEMORY;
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
            result_o.instruction.vec_ctrl.memory_mode = instruction_i[27 : 26];
            result_o.instruction.vec_ctrl.nf = instruction_i[31 : 29];
            result_o.instruction.vec_ctrl.eew = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.eew_is_index = instruction_i[26];
            result_o.instruction.vec_ctrl.fault_only_first = 1'b0;
            result_o.instruction.vec_ctrl.mask_transfer = 1'b0;

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
        end
        // VL4RE32.V
        if ((instruction_i & 32'hfff0707f) == 32'h62806007 &&
            ((instruction_i[11 : 7] & 5'd3) == 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VLOAD;
            result_o.instruction.exec_class = EXEC_MEM;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_LSU;

            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.mem_ctrl.load = 1'b1;
            result_o.instruction.mem_ctrl.store = 1'b0;
            result_o.instruction.mem_ctrl.size_log2 = 3'b000;
            result_o.instruction.mem_ctrl.sign_extend = 1'b0;

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_MEMORY;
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
            result_o.instruction.vec_ctrl.memory_mode = instruction_i[27 : 26];
            result_o.instruction.vec_ctrl.nf = instruction_i[31 : 29];
            result_o.instruction.vec_ctrl.eew = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.eew_is_index = instruction_i[26];
            result_o.instruction.vec_ctrl.fault_only_first = 1'b0;
            result_o.instruction.vec_ctrl.mask_transfer = 1'b0;

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
        end
        // VL4RE64.V
        if ((instruction_i & 32'hfff0707f) == 32'h62807007 &&
            ((instruction_i[11 : 7] & 5'd3) == 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VLOAD;
            result_o.instruction.exec_class = EXEC_MEM;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_LSU;

            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.mem_ctrl.load = 1'b1;
            result_o.instruction.mem_ctrl.store = 1'b0;
            result_o.instruction.mem_ctrl.size_log2 = 3'b000;
            result_o.instruction.mem_ctrl.sign_extend = 1'b0;

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_MEMORY;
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
            result_o.instruction.vec_ctrl.memory_mode = instruction_i[27 : 26];
            result_o.instruction.vec_ctrl.nf = instruction_i[31 : 29];
            result_o.instruction.vec_ctrl.eew = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.eew_is_index = instruction_i[26];
            result_o.instruction.vec_ctrl.fault_only_first = 1'b0;
            result_o.instruction.vec_ctrl.mask_transfer = 1'b0;

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
        end
        // VL8RE8.V
        if ((instruction_i & 32'hfff0707f) == 32'he2800007 &&
            ((instruction_i[11 : 7] & 5'd7) == 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VLOAD;
            result_o.instruction.exec_class = EXEC_MEM;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_LSU;

            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.mem_ctrl.load = 1'b1;
            result_o.instruction.mem_ctrl.store = 1'b0;
            result_o.instruction.mem_ctrl.size_log2 = 3'b000;
            result_o.instruction.mem_ctrl.sign_extend = 1'b0;

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_MEMORY;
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
            result_o.instruction.vec_ctrl.memory_mode = instruction_i[27 : 26];
            result_o.instruction.vec_ctrl.nf = instruction_i[31 : 29];
            result_o.instruction.vec_ctrl.eew = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.eew_is_index = instruction_i[26];
            result_o.instruction.vec_ctrl.fault_only_first = 1'b0;
            result_o.instruction.vec_ctrl.mask_transfer = 1'b0;

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
        end
        // VL8RE16.V
        if ((instruction_i & 32'hfff0707f) == 32'he2805007 &&
            ((instruction_i[11 : 7] & 5'd7) == 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VLOAD;
            result_o.instruction.exec_class = EXEC_MEM;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_LSU;

            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.mem_ctrl.load = 1'b1;
            result_o.instruction.mem_ctrl.store = 1'b0;
            result_o.instruction.mem_ctrl.size_log2 = 3'b000;
            result_o.instruction.mem_ctrl.sign_extend = 1'b0;

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_MEMORY;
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
            result_o.instruction.vec_ctrl.memory_mode = instruction_i[27 : 26];
            result_o.instruction.vec_ctrl.nf = instruction_i[31 : 29];
            result_o.instruction.vec_ctrl.eew = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.eew_is_index = instruction_i[26];
            result_o.instruction.vec_ctrl.fault_only_first = 1'b0;
            result_o.instruction.vec_ctrl.mask_transfer = 1'b0;

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
        end
        // VL8RE32.V
        if ((instruction_i & 32'hfff0707f) == 32'he2806007 &&
            ((instruction_i[11 : 7] & 5'd7) == 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VLOAD;
            result_o.instruction.exec_class = EXEC_MEM;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_LSU;

            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.mem_ctrl.load = 1'b1;
            result_o.instruction.mem_ctrl.store = 1'b0;
            result_o.instruction.mem_ctrl.size_log2 = 3'b000;
            result_o.instruction.mem_ctrl.sign_extend = 1'b0;

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_MEMORY;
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
            result_o.instruction.vec_ctrl.memory_mode = instruction_i[27 : 26];
            result_o.instruction.vec_ctrl.nf = instruction_i[31 : 29];
            result_o.instruction.vec_ctrl.eew = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.eew_is_index = instruction_i[26];
            result_o.instruction.vec_ctrl.fault_only_first = 1'b0;
            result_o.instruction.vec_ctrl.mask_transfer = 1'b0;

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
        end
        // VL8RE64.V
        if ((instruction_i & 32'hfff0707f) == 32'he2807007 &&
            ((instruction_i[11 : 7] & 5'd7) == 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VLOAD;
            result_o.instruction.exec_class = EXEC_MEM;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_LSU;

            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.mem_ctrl.load = 1'b1;
            result_o.instruction.mem_ctrl.store = 1'b0;
            result_o.instruction.mem_ctrl.size_log2 = 3'b000;
            result_o.instruction.mem_ctrl.sign_extend = 1'b0;

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_MEMORY;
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
            result_o.instruction.vec_ctrl.memory_mode = instruction_i[27 : 26];
            result_o.instruction.vec_ctrl.nf = instruction_i[31 : 29];
            result_o.instruction.vec_ctrl.eew = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.eew_is_index = instruction_i[26];
            result_o.instruction.vec_ctrl.fault_only_first = 1'b0;
            result_o.instruction.vec_ctrl.mask_transfer = 1'b0;

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
        end
        // VS1R.V
        if ((instruction_i & 32'hfff0707f) == 32'h02800027 &&
            ((instruction_i[11 : 7] & 5'd0) == 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VSTORE;
            result_o.instruction.exec_class = EXEC_MEM;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_LSU;

            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.src[1] = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.mem_ctrl.load = 1'b0;
            result_o.instruction.mem_ctrl.store = 1'b1;
            result_o.instruction.mem_ctrl.size_log2 = 3'b000;
            result_o.instruction.mem_ctrl.sign_extend = 1'b0;

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_MEMORY;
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
            result_o.instruction.vec_ctrl.register_count = 4'd1;
            result_o.instruction.vec_ctrl.memory_mode = instruction_i[27 : 26];
            result_o.instruction.vec_ctrl.nf = instruction_i[31 : 29];
            result_o.instruction.vec_ctrl.eew = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.eew_is_index = instruction_i[26];
            result_o.instruction.vec_ctrl.fault_only_first = 1'b0;
            result_o.instruction.vec_ctrl.mask_transfer = 1'b0;

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
        end
        // VS2R.V
        if ((instruction_i & 32'hfff0707f) == 32'h22800027 &&
            ((instruction_i[11 : 7] & 5'd1) == 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VSTORE;
            result_o.instruction.exec_class = EXEC_MEM;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_LSU;

            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.src[1] = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.mem_ctrl.load = 1'b0;
            result_o.instruction.mem_ctrl.store = 1'b1;
            result_o.instruction.mem_ctrl.size_log2 = 3'b000;
            result_o.instruction.mem_ctrl.sign_extend = 1'b0;

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_MEMORY;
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
            result_o.instruction.vec_ctrl.register_count = 4'd2;
            result_o.instruction.vec_ctrl.memory_mode = instruction_i[27 : 26];
            result_o.instruction.vec_ctrl.nf = instruction_i[31 : 29];
            result_o.instruction.vec_ctrl.eew = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.eew_is_index = instruction_i[26];
            result_o.instruction.vec_ctrl.fault_only_first = 1'b0;
            result_o.instruction.vec_ctrl.mask_transfer = 1'b0;

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
        end
        // VS4R.V
        if ((instruction_i & 32'hfff0707f) == 32'h62800027 &&
            ((instruction_i[11 : 7] & 5'd3) == 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VSTORE;
            result_o.instruction.exec_class = EXEC_MEM;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_LSU;

            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.src[1] = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.mem_ctrl.load = 1'b0;
            result_o.instruction.mem_ctrl.store = 1'b1;
            result_o.instruction.mem_ctrl.size_log2 = 3'b000;
            result_o.instruction.mem_ctrl.sign_extend = 1'b0;

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_MEMORY;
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
            result_o.instruction.vec_ctrl.register_count = 4'd4;
            result_o.instruction.vec_ctrl.memory_mode = instruction_i[27 : 26];
            result_o.instruction.vec_ctrl.nf = instruction_i[31 : 29];
            result_o.instruction.vec_ctrl.eew = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.eew_is_index = instruction_i[26];
            result_o.instruction.vec_ctrl.fault_only_first = 1'b0;
            result_o.instruction.vec_ctrl.mask_transfer = 1'b0;

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
        end
        // VS8R.V
        if ((instruction_i & 32'hfff0707f) == 32'he2800027 &&
            ((instruction_i[11 : 7] & 5'd7) == 5'd0)) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_VSTORE;
            result_o.instruction.exec_class = EXEC_MEM;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_LSU;

            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.src[1] = operand(REG_VEC, instruction_i[11 : 7]);

            result_o.instruction.mem_ctrl.load = 1'b0;
            result_o.instruction.mem_ctrl.store = 1'b1;
            result_o.instruction.mem_ctrl.size_log2 = 3'b000;
            result_o.instruction.mem_ctrl.sign_extend = 1'b0;

            result_o.instruction.vec_ctrl.valid = 1'b1;
            result_o.instruction.vec_ctrl.vm = instruction_i[25];
            result_o.instruction.vec_ctrl.funct6 = instruction_i[31 : 26];
            result_o.instruction.vec_ctrl.funct3 = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.suboperation = instruction_i[19 : 15];
            result_o.instruction.vec_ctrl.form = VFORM_MEMORY;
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
            result_o.instruction.vec_ctrl.register_count = 4'd8;
            result_o.instruction.vec_ctrl.memory_mode = instruction_i[27 : 26];
            result_o.instruction.vec_ctrl.nf = instruction_i[31 : 29];
            result_o.instruction.vec_ctrl.eew = instruction_i[14 : 12];
            result_o.instruction.vec_ctrl.eew_is_index = instruction_i[26];
            result_o.instruction.vec_ctrl.fault_only_first = 1'b0;
            result_o.instruction.vec_ctrl.mask_transfer = 1'b0;

            result_o.instruction.state_dependencies.vs = 1'b1;
            result_o.instruction.state_dependencies.vstart = 1'b1;
        end
    end
endmodule
`default_nettype wire
