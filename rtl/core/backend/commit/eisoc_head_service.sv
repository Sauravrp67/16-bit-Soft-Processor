`default_nettype none

module eisoc_head_service
    import eisoc_config_pkg::*;
    import eisoc_types_pkg::*;
    import eisoc_isa_pkg::*;
    import eisoc_opcode_pkg::*;
    import eisoc_decode_pkg::*;
    import eisoc_rob_pkg::*;
    import eisoc_issue_pkg::*;
    import eisoc_execution_pkg::*;
(
    input logic clk_i,
    input logic rst_ni,
    input logic input_valid_i,
    output logic input_ready_o,
    input execution_input_t input_i,
    input logic input_cancel_i,
    input rob_entry_t head_i,
    input xlen_t mstatus_i,
    input pc_t mepc_i,

    output csr_ctrl_t csr_request_o,
    output xlen_t csr_source_o,
    input prepared_csr_t csr_prepared_i,
    input logic csr_illegal_i,
    input logic csr_port_ready_i,

    output logic result_valid_o,
    input logic result_ready_i,
    output execution_result_t result_o,
    input logic result_cancel_i,
    output logic memory_valid_o,
    input logic memory_ready_i,
    output memory_request_t memory_o,
    input logic memory_cancel_i
);
    logic result_valid_q, memory_valid_q;
    execution_result_t result_q, prepared_result;
    memory_request_t memory_q, prepared_memory;
    logic needs_memory;
    logic authorized;

    assign authorized = work_matches(head_i, input_i.work) && head_i.authorization_issued
        && !head_i.fault.recorded && (!head_i.required.validation || head_i.satisfied.validation);
    assign input_ready_o = rst_ni && !input_cancel_i && authorized
        && !result_valid_q && !memory_valid_q
        && (!input_i.instruction.decoded.csr_ctrl.valid || csr_port_ready_i);
    assign csr_request_o = input_i.instruction.decoded.csr_ctrl;
    assign csr_source_o = input_i.instruction.decoded.csr_ctrl.immediate
        ? input_i.instruction.decoded.immediate : input_i.values[0];
    assign result_o = result_q;
    // A recovery-edge report may drain; authoritative acceptance rejects killed work.
    // Cancellation clears this retained record at the edge without a ready/valid loop.
    assign result_valid_o = rst_ni && result_valid_q;
    assign memory_o = memory_q;
    assign memory_valid_o = rst_ni && memory_valid_q && !memory_cancel_i;

    always_comb begin
        prepared_result = ordinary_result(input_i);
        prepared_result.completion.effect_valid = 1'b1;
        prepared_result.completion.ordered_complete = 1'b1;
        prepared_memory = '0;
        needs_memory = input_i.instruction.decoded.opcode
            inside {OP_FENCE, OP_CBO_CLEAN, OP_CBO_FLUSH, OP_CBO_INVAL};

        if (input_i.instruction.decoded.csr_ctrl.valid) begin
            prepared_result.completion.result_value = csr_prepared_i.sampled_old;
            prepared_result.effects.present[EFFECT_CSR] = 1'b1;
            prepared_result.effects.csr = csr_prepared_i;
            if (csr_request_o.write_intent && csr_request_o.address inside {12'h001, 12'h002, 12'h003}) begin
                prepared_result.effects.present[EFFECT_FS_DIRTY] = 1'b1;
                prepared_result.effects.fs_dirty = 1'b1;
            end
            if (csr_request_o.write_intent && (csr_request_o.address inside {12'h3a0, 12'h3a2}
                || (csr_request_o.address >= 12'h3b0 && csr_request_o.address <= 12'h3bf))) begin
                prepared_result.effects.present[EFFECT_SYSTEM] = 1'b1;
                prepared_result.effects.system_effect.valid = 1'b1;
                prepared_result.effects.system_effect.kind = SYSTEM_PMP_SYNC;
                prepared_result.effects.system_effect.synchronization_target = input_i.instruction.decoded.fetched.pc
                    + 64'(instr_length_bytes(input_i.instruction.decoded.fetched.length));
            end
        end else if (input_i.instruction.decoded.opcode == OP_MRET) begin
            prepared_result.effects.present[EFFECT_NEXT_PC] = 1'b1;
            prepared_result.effects.next_pc = mepc_i;
            prepared_result.effects.next_pc_kind = NEXT_RETURN;
            prepared_result.effects.present[EFFECT_SYSTEM] = 1'b1;
            prepared_result.effects.system_effect.valid = 1'b1;
            prepared_result.effects.system_effect.kind = SYSTEM_MRET;
            prepared_result.effects.system_effect.status_mask = 64'h88;
            prepared_result.effects.system_effect.status_value = {56'b0, 1'b1, 3'b0, mstatus_i[7], 3'b0};
            prepared_result.effects.system_effect.clear_lr = 1'b1;
            prepared_result.effects.system_effect.synchronization_target = mepc_i;
        end else if (needs_memory) begin
            prepared_result.completion.ordered_complete = 1'b0;
            prepared_result.effects.present[EFFECT_SYSTEM] = 1'b1;
            prepared_result.effects.system_effect.valid = 1'b1;
            prepared_result.effects.system_effect.kind = input_i.instruction.decoded.opcode == OP_FENCE
                ? SYSTEM_FENCE : SYSTEM_CBO;
            prepared_result.effects.system_effect.ticket_valid = 1'b1;
            prepared_result.effects.system_effect.ticket.owner = input_i.work;
            prepared_result.effects.system_effect.ticket.kind = input_i.instruction.decoded.opcode == OP_FENCE
                ? SERVICE_FENCE : SERVICE_CBO;
            prepared_memory.owner = input_i.work;
            prepared_memory.kind = prepared_result.effects.system_effect.ticket.kind;
            prepared_memory.authorized = 1'b1;
            prepared_memory.memory = input_i.instruction.decoded.mem_ctrl;
            prepared_memory.ordering = input_i.instruction.decoded.ordering;
            prepared_memory.opcode = input_i.instruction.decoded.opcode;
            prepared_memory.address = input_i.values[0];
        end
    end

    always_ff @(posedge clk_i) begin
        if (!rst_ni) begin
            result_valid_q <= 1'b0;
            memory_valid_q <= 1'b0;
            result_q <= '0;
            memory_q <= '0;
        end else begin
            if (result_cancel_i || (result_valid_o && result_ready_i)) result_valid_q <= 1'b0;
            if (memory_cancel_i || (memory_valid_o && memory_ready_i)) memory_valid_q <= 1'b0;
            if (input_valid_i && input_ready_o) begin
                result_valid_q <= 1'b1;
                result_q <= prepared_result;
                memory_valid_q <= needs_memory;
                memory_q <= prepared_memory;
                assert (!(input_i.instruction.decoded.opcode inside {OP_ECALL, OP_EBREAK, OP_FENCE_I}))
                    else $fatal(1, "CM fault/dedicated fence incorrectly issued to head execution");
                if (csr_request_o.valid) assert (!csr_illegal_i && csr_prepared_i.valid)
                    else $fatal(1, "CM head execution lacks qualified CSR context");
            end
        end
    end

    /* verilator lint_off UNUSEDSIGNAL */
    logic unused_status;
    assign unused_status = ^mstatus_i;
    /* verilator lint_on UNUSEDSIGNAL */
endmodule

`default_nettype wire
