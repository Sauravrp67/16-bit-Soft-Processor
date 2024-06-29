`default_nettype none

module eisoc_state_validation
    import eisoc_config_pkg::*;
    import eisoc_types_pkg::*;
    import eisoc_isa_pkg::*;
    import eisoc_opcode_pkg::*;
    import eisoc_frontend_pkg::*;
    import eisoc_decode_pkg::*;
    import eisoc_rename_pkg::*;
    import eisoc_rob_pkg::*;
    import eisoc_execution_pkg::*;
(
    input logic clk_i,
    input logic rst_ni,
    input rob_banks_t banks_i,
    input rob_entry_t head_i,
    input logic recovery_fire_i,
    input logic recovery_active_i,
    input recovery_t recovery_i,
    input xlen_t mstatus_i,
    input logic [2:0] frm_i,

    output csr_ctrl_t permission_probe_o,
    input logic csr_illegal_i,
    output logic completion_valid_o,
    input logic completion_ready_i,
    output rob_completion_t completion_o,
    output logic completion_cancel_o,
    output execution_contexts_t contexts_o
);
    execution_contexts_t contexts_q;
    execution_context_t selected_context;
    rob_entry_t selected_entry;
    rob_completion_t pending_q, selected_completion;
    logic pending_valid_q;
    logic selected_valid;
    logic pending_live;
    integer selected_index;

    /* verilator lint_off UNUSEDSIGNAL */
    function automatic logic live(work_ref_t owner);
        rob_entry_t entry;
        entry = banks_i[bank_of(int'(owner.parent.index))][row_of(int'(owner.parent.index))];
        return work_matches(entry, owner) && !entry.fault.recorded
            && !(recovery_fire_i && killed(recovery_i, owner.instr_id));
    endfunction
    /* verilator lint_on UNUSEDSIGNAL */

    assign contexts_o = contexts_q;
    assign pending_live = live(pending_q.work);
    // A retained response remains published through reconstruction. The backend
    // qualifies its live owner and accepted progress; cancellation clears it at the edge.
    assign completion_valid_o = rst_ni && pending_valid_q;
    assign completion_cancel_o = rst_ni && pending_valid_q && !pending_live;
    assign completion_o = pending_q;

    always_comb begin
        rob_entry_t candidate;
        /* verilator lint_off UNUSEDSIGNAL */
        rob_entry_t csr_writer;
        /* verilator lint_on UNUSEDSIGNAL */
        logic blocked;
        instr_id_t oldest;
        instr_id_t oldest_writer;
        logic writer_present;

        selected_valid = 1'b0;
        selected_index = 0;
        selected_entry = '0;
        oldest = '1;
        candidate = '0;
        csr_writer = '0;
        blocked = 1'b0;
        oldest_writer = '1;
        writer_present = 1'b0;

        // A candidate conflicts exactly when the oldest live CSR writer is older.
        // Compute this once; no independent age state or per-candidate ROB rescan.
        for (int previous = 0; previous < ROB_ENTRIES; previous++) begin
            csr_writer = banks_i[bank_of(previous)][row_of(previous)];
            if (csr_writer.live && csr_writer.instruction.decoded.csr_ctrl.valid
                && csr_writer.instruction.decoded.csr_ctrl.write_intent
                && (!writer_present || csr_writer.instruction.decoded.fetched.instr_id < oldest_writer)) begin
                writer_present = 1'b1;
                oldest_writer = csr_writer.instruction.decoded.fetched.instr_id;
            end
        end
        for (int index = 0; index < ROB_ENTRIES; index++) begin
            candidate = banks_i[bank_of(index)][row_of(index)];
            // Conservative whole-CSR-group interlock. Ordinary speculative flags
            // are retirement effects and cannot block their own permission checks.
            blocked = writer_present
                && oldest_writer < candidate.instruction.decoded.fetched.instr_id;
            if (candidate.instruction.decoded.csr_ctrl.valid
                && candidate.instruction.parent != head_i.instruction.parent) blocked = 1'b1;
            if (rst_ni && !pending_valid_q && !recovery_active_i && !recovery_fire_i
                && candidate.live && candidate.required.validation && !candidate.satisfied.validation
                && !candidate.fault.recorded && !candidate.instruction.decoded.vec_ctrl.valid
                && !contexts_q[index].valid && !blocked
                && (!selected_valid || candidate.instruction.decoded.fetched.instr_id < oldest)) begin
                selected_valid = 1'b1;
                selected_index = index;
                selected_entry = candidate;
                oldest = candidate.instruction.decoded.fetched.instr_id;
            end
        end
        permission_probe_o = selected_entry.instruction.decoded.csr_ctrl;
        permission_probe_o.valid &= selected_valid;
    end

    always_comb begin
        logic fp_required;
        logic invalid_rounding;

        selected_context = '0;
        selected_context.valid = selected_valid;
        selected_context.owner = initial_work(selected_entry.instruction);
        selected_context.requested = selected_entry.instruction.decoded.state_dependencies;
        selected_context.satisfied = selected_context.requested;
        fp_required = selected_context.requested.fs
            || selected_entry.instruction.decoded.exec_class == EXEC_FP
            || (permission_probe_o.valid && permission_probe_o.address inside {12'h001, 12'h002, 12'h003});
        selected_context.fp_permission_valid = fp_required;
        selected_context.fp_enabled = mstatus_i[14:13] != 0;
        selected_context.effective_rm_valid = selected_entry.instruction.decoded.fp_ctrl.uses_rounding;
        selected_context.effective_rm = selected_entry.instruction.decoded.fp_ctrl.rounding_mode == 3'd7
            ? frm_i : selected_entry.instruction.decoded.fp_ctrl.rounding_mode;
        invalid_rounding = selected_context.effective_rm_valid && selected_context.effective_rm > 3'd4;
        selected_context.protection_valid = selected_entry.instruction.decoded.exec_class == EXEC_MEM;

        selected_completion = '0;
        selected_completion.work = selected_context.owner;
        selected_completion.state_validation_complete = 1'b1;
        if ((fp_required && !selected_context.fp_enabled) || invalid_rounding
            || (permission_probe_o.valid && csr_illegal_i)) begin
            selected_completion.fault.recorded = 1'b1;
            selected_completion.fault.selection_complete = 1'b1;
            selected_completion.fault.state_complete = 1'b1;
            selected_completion.fault.cause = 64'd2;
            selected_completion.fault.trap_value_valid = 1'b1;
            selected_completion.fault.trap_value = XLEN'(selected_entry.instruction.decoded.fetched.raw);
        end else if (selected_entry.instruction.decoded.opcode inside {OP_ECALL, OP_EBREAK}) begin
            selected_completion.fault.recorded = 1'b1;
            selected_completion.fault.selection_complete = 1'b1;
            selected_completion.fault.state_complete = 1'b1;
            selected_completion.fault.cause = selected_entry.instruction.decoded.opcode == OP_ECALL ? 64'd11 : 64'd3;
            selected_completion.fault.trap_value_valid = 1'b1;
            selected_completion.fault.trap_value = selected_entry.instruction.decoded.opcode == OP_ECALL
                ? 64'd0 : selected_entry.instruction.decoded.fetched.pc;
        end
        selected_context.fault = selected_completion.fault;
    end

    always_ff @(posedge clk_i) begin
        if (!rst_ni) begin
            pending_q <= '0;
            pending_valid_q <= 1'b0;
        end else begin
            if (completion_cancel_o || (completion_valid_o && completion_ready_i)) pending_valid_q <= 1'b0;
            if (selected_valid) begin
                pending_valid_q <= 1'b1;
                pending_q <= selected_completion;
            end
        end
    end

    for (genvar index = 0; index < ROB_ENTRIES; index++) begin : g_context
        always_ff @(posedge clk_i) begin
            if (!rst_ni) contexts_q[index] <= '0;
            else begin
                if (contexts_q[index].valid && !live(contexts_q[index].owner)) contexts_q[index] <= '0;
                if (selected_valid && selected_index == index) contexts_q[index] <= selected_context;
            end
        end
    end

    /* verilator lint_off UNUSEDSIGNAL */
    logic unused_fields;
    assign unused_fields = ^{head_i, mstatus_i, selected_entry};
    /* verilator lint_on UNUSEDSIGNAL */
endmodule

`default_nettype wire
