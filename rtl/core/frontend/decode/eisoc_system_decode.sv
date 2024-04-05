`default_nettype none

module eisoc_system_decode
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
        // FENCE
        if ((instruction_i & 32'h0000707f) == 32'h0000000f) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_FENCE;
            result_o.instruction.exec_class = EXEC_SYS;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_CSR;

            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_INT, instruction_i[11 : 7]);

            result_o.instruction.int_ctrl.word_op = 1'b0;
            result_o.instruction.int_ctrl.unsigned_op = 1'b0;

            result_o.instruction.ordering.serialize = 1'b1;
            result_o.instruction.ordering.authorization = 1'b1;
            result_o.instruction.ordering.fence = 1'b1;
            result_o.instruction.ordering.predecessor = instruction_i[27 : 24];
            result_o.instruction.ordering.successor = instruction_i[23 : 20];
            result_o.instruction.ordering.fence_mode = instruction_i[31 : 28];

            result_o.instruction.src = '0;
            result_o.instruction.dst = '0;
        end
        // ECALL
        if ((instruction_i & 32'hffffffff) == 32'h00000073) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_ECALL;
            result_o.instruction.exec_class = EXEC_SYS;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_CSR;

            result_o.instruction.int_ctrl.word_op = 1'b0;
            result_o.instruction.int_ctrl.unsigned_op = 1'b0;

            result_o.instruction.ordering.serialize = 1'b1;
            result_o.instruction.ordering.authorization = 1'b1;
        end
        // EBREAK
        if ((instruction_i & 32'hffffffff) == 32'h00100073) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_EBREAK;
            result_o.instruction.exec_class = EXEC_SYS;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_CSR;

            result_o.instruction.int_ctrl.word_op = 1'b0;
            result_o.instruction.int_ctrl.unsigned_op = 1'b0;

            result_o.instruction.ordering.serialize = 1'b1;
            result_o.instruction.ordering.authorization = 1'b1;
        end
        // MRET
        if ((instruction_i & 32'hffffffff) == 32'h30200073) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_MRET;
            result_o.instruction.exec_class = EXEC_SYS;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_CSR;

            result_o.instruction.state_dependencies.privilege = 1'b1;

            result_o.instruction.ordering.serialize = 1'b1;
            result_o.instruction.ordering.authorization = 1'b1;
        end
        // WFI
        if ((instruction_i & 32'hffffffff) == 32'h10500073) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_WFI;
            result_o.instruction.exec_class = EXEC_SYS;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_CSR;

            result_o.instruction.state_dependencies.privilege = 1'b1;

            result_o.instruction.ordering.serialize = 1'b1;
            result_o.instruction.ordering.authorization = 1'b1;
        end
        // CBO.CLEAN
        if ((instruction_i & 32'hfff07fff) == 32'h0010200f) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_CBO_CLEAN;
            result_o.instruction.exec_class = EXEC_SYS;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_LSU;

            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);

            result_o.instruction.ordering.serialize = 1'b1;
            result_o.instruction.ordering.authorization = 1'b1;
            result_o.instruction.ordering.cache_management = 1'b1;
        end
        // CBO.FLUSH
        if ((instruction_i & 32'hfff07fff) == 32'h0020200f) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_CBO_FLUSH;
            result_o.instruction.exec_class = EXEC_SYS;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_LSU;

            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);

            result_o.instruction.ordering.serialize = 1'b1;
            result_o.instruction.ordering.authorization = 1'b1;
            result_o.instruction.ordering.cache_management = 1'b1;
        end
        // CBO.INVAL
        if ((instruction_i & 32'hfff07fff) == 32'h0000200f) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_CBO_INVAL;
            result_o.instruction.exec_class = EXEC_SYS;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_LSU;

            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);

            result_o.instruction.ordering.serialize = 1'b1;
            result_o.instruction.ordering.authorization = 1'b1;
            result_o.instruction.ordering.cache_management = 1'b1;
        end
        // CSRRW
        if ((instruction_i & 32'h0000707f) == 32'h00001073) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_CSRRW;
            result_o.instruction.exec_class = EXEC_SYS;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_CSR;

            result_o.instruction.dst = operand(REG_INT, instruction_i[11 : 7]);
            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);

            result_o.instruction.state_dependencies.csr_permissions = 1'b1;
            result_o.instruction.state_dependencies.ordered_csr = 1'b1;

            result_o.instruction.ordering.serialize = 1'b1;
            result_o.instruction.ordering.authorization = 1'b1;

            result_o.instruction.csr_ctrl.valid = 1'b1;
            result_o.instruction.csr_ctrl.address = instruction_i[31 : 20];
            result_o.instruction.csr_ctrl.operation = instruction_i[13 : 12];
            result_o.instruction.csr_ctrl.immediate = 1'b0;
            result_o.instruction.csr_ctrl.read_intent = instruction_i[11 : 7] != 5'd0;
            result_o.instruction.csr_ctrl.write_intent = 1'b1;
        end
        // CSRRS
        if ((instruction_i & 32'h0000707f) == 32'h00002073) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_CSRRS;
            result_o.instruction.exec_class = EXEC_SYS;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_CSR;

            result_o.instruction.dst = operand(REG_INT, instruction_i[11 : 7]);
            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);

            result_o.instruction.state_dependencies.csr_permissions = 1'b1;
            result_o.instruction.state_dependencies.ordered_csr = 1'b1;

            result_o.instruction.ordering.serialize = 1'b1;
            result_o.instruction.ordering.authorization = 1'b1;

            result_o.instruction.csr_ctrl.valid = 1'b1;
            result_o.instruction.csr_ctrl.address = instruction_i[31 : 20];
            result_o.instruction.csr_ctrl.operation = instruction_i[13 : 12];
            result_o.instruction.csr_ctrl.immediate = 1'b0;
            result_o.instruction.csr_ctrl.read_intent = 1'b1;
            result_o.instruction.csr_ctrl.write_intent = instruction_i[19 : 15] != 5'd0;
        end
        // CSRRC
        if ((instruction_i & 32'h0000707f) == 32'h00003073) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_CSRRC;
            result_o.instruction.exec_class = EXEC_SYS;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_CSR;

            result_o.instruction.dst = operand(REG_INT, instruction_i[11 : 7]);
            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);

            result_o.instruction.state_dependencies.csr_permissions = 1'b1;
            result_o.instruction.state_dependencies.ordered_csr = 1'b1;

            result_o.instruction.ordering.serialize = 1'b1;
            result_o.instruction.ordering.authorization = 1'b1;

            result_o.instruction.csr_ctrl.valid = 1'b1;
            result_o.instruction.csr_ctrl.address = instruction_i[31 : 20];
            result_o.instruction.csr_ctrl.operation = instruction_i[13 : 12];
            result_o.instruction.csr_ctrl.immediate = 1'b0;
            result_o.instruction.csr_ctrl.read_intent = 1'b1;
            result_o.instruction.csr_ctrl.write_intent = instruction_i[19 : 15] != 5'd0;
        end
        // CSRRWI
        if ((instruction_i & 32'h0000707f) == 32'h00005073) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_CSRRWI;
            result_o.instruction.exec_class = EXEC_SYS;
            result_o.instruction.immediate_kind = IMM_CSR_UIMM;
            result_o.instruction.fu_class = FU_CSR;

            result_o.instruction.dst = operand(REG_INT, instruction_i[11 : 7]);

            result_o.instruction.state_dependencies.csr_permissions = 1'b1;
            result_o.instruction.state_dependencies.ordered_csr = 1'b1;

            result_o.instruction.ordering.serialize = 1'b1;
            result_o.instruction.ordering.authorization = 1'b1;

            result_o.instruction.csr_ctrl.valid = 1'b1;
            result_o.instruction.csr_ctrl.address = instruction_i[31 : 20];
            result_o.instruction.csr_ctrl.operation = instruction_i[13 : 12];
            result_o.instruction.csr_ctrl.immediate = 1'b1;
            result_o.instruction.csr_ctrl.read_intent = instruction_i[11 : 7] != 5'd0;
            result_o.instruction.csr_ctrl.write_intent = 1'b1;
        end
        // CSRRSI
        if ((instruction_i & 32'h0000707f) == 32'h00006073) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_CSRRSI;
            result_o.instruction.exec_class = EXEC_SYS;
            result_o.instruction.immediate_kind = IMM_CSR_UIMM;
            result_o.instruction.fu_class = FU_CSR;

            result_o.instruction.dst = operand(REG_INT, instruction_i[11 : 7]);

            result_o.instruction.state_dependencies.csr_permissions = 1'b1;
            result_o.instruction.state_dependencies.ordered_csr = 1'b1;

            result_o.instruction.ordering.serialize = 1'b1;
            result_o.instruction.ordering.authorization = 1'b1;

            result_o.instruction.csr_ctrl.valid = 1'b1;
            result_o.instruction.csr_ctrl.address = instruction_i[31 : 20];
            result_o.instruction.csr_ctrl.operation = instruction_i[13 : 12];
            result_o.instruction.csr_ctrl.immediate = 1'b1;
            result_o.instruction.csr_ctrl.read_intent = 1'b1;
            result_o.instruction.csr_ctrl.write_intent = instruction_i[19 : 15] != 5'd0;
        end
        // CSRRCI
        if ((instruction_i & 32'h0000707f) == 32'h00007073) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_CSRRCI;
            result_o.instruction.exec_class = EXEC_SYS;
            result_o.instruction.immediate_kind = IMM_CSR_UIMM;
            result_o.instruction.fu_class = FU_CSR;

            result_o.instruction.dst = operand(REG_INT, instruction_i[11 : 7]);

            result_o.instruction.state_dependencies.csr_permissions = 1'b1;
            result_o.instruction.state_dependencies.ordered_csr = 1'b1;

            result_o.instruction.ordering.serialize = 1'b1;
            result_o.instruction.ordering.authorization = 1'b1;

            result_o.instruction.csr_ctrl.valid = 1'b1;
            result_o.instruction.csr_ctrl.address = instruction_i[31 : 20];
            result_o.instruction.csr_ctrl.operation = instruction_i[13 : 12];
            result_o.instruction.csr_ctrl.immediate = 1'b1;
            result_o.instruction.csr_ctrl.read_intent = 1'b1;
            result_o.instruction.csr_ctrl.write_intent = instruction_i[19 : 15] != 5'd0;
        end
        // FENCE.I
        if ((instruction_i & 32'h0000707f) == 32'h0000100f) begin
            result_o.matched = 1'b1;
            result_o.instruction.disposition = DISP_EXEC;
            result_o.instruction.opcode = OP_FENCE_I;
            result_o.instruction.exec_class = EXEC_SYS;
            result_o.instruction.immediate_kind = IMM_NONE;
            result_o.instruction.fu_class = FU_CSR;

            result_o.instruction.src[0] = operand(REG_INT, instruction_i[19 : 15]);
            result_o.instruction.dst = operand(REG_INT, instruction_i[11 : 7]);

            result_o.instruction.ordering.serialize = 1'b1;
            result_o.instruction.ordering.authorization = 1'b1;
            result_o.instruction.ordering.fence_i = 1'b1;

            result_o.instruction.src = '0;
            result_o.instruction.dst = '0;
        end
    end
endmodule
`default_nettype wire
