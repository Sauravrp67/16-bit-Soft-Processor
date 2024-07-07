`default_nettype none

module eisoc_parent_effects
    import eisoc_config_pkg::*;
    import eisoc_types_pkg::*;
    import eisoc_isa_pkg::*;
    import eisoc_opcode_pkg::*;
    import eisoc_frontend_pkg::*;
    import eisoc_decode_pkg::*;
    import eisoc_backend_pkg::*;
    import eisoc_rename_pkg::*;
    import eisoc_rob_pkg::*;
    import eisoc_dispatch_pkg::*;
    import eisoc_execution_pkg::*;
(
    input  logic clk_i,
    input  logic rst_ni,

    input  rename_count_t admission_count_i,
    input  dispatch_admissions_t admission_i,
    input  rob_banks_t banks_i,

    input  execution_completions_t update_i,
    output logic [RENAME_WIDTH-1:0] update_capacity_o,
    input  logic [RENAME_WIDTH-1:0] update_applied_i,

    input  logic resolution_applied_i,
    input  rob_resolution_t resolution_i,

    input  logic [ROB_ENTRIES-1:0] retired_i,
    input  logic cleanup_valid_i,
    input  rob_cleanup_t cleanup_i,

    output parent_effects_t effects_o,
    output logic [ROB_ENTRIES-1:0] complete_o
);

    parent_effects_t rows_q, rows_d;

    /* verilator lint_off UNUSEDSIGNAL */
    function automatic parent_effect_payload_t merge(
        parent_effect_payload_t old_value,
        parent_effect_payload_t incoming
    );
        parent_effect_payload_t result;

        result = old_value;
        result.present |= incoming.present;
        if (incoming.present[EFFECT_FLAGS]) begin
            result.fflags = incoming.fflags;
        end
        if (incoming.present[EFFECT_FS_DIRTY]) begin
            result.fs_dirty = incoming.fs_dirty;
        end
        if (incoming.present[EFFECT_VS_DIRTY]) begin
            result.vs_dirty = incoming.vs_dirty;
        end
        if (incoming.present[EFFECT_CSR]) begin
            result.csr = incoming.csr;
        end
        if (incoming.present[EFFECT_NEXT_PC]) begin
            result.next_pc = incoming.next_pc;
            result.next_pc_kind = incoming.next_pc_kind;
        end
        if (incoming.present[EFFECT_SYSTEM]) begin
            result.system_effect = incoming.system_effect;
        end

        return result;
    endfunction

    function automatic logic duplicate_consistent(
        parent_effect_payload_t old_value,
        parent_effect_payload_t incoming
    );
        effect_mask_t overlap;

        overlap = old_value.present & incoming.present;
        return (!overlap[EFFECT_FLAGS] || old_value.fflags == incoming.fflags)
            && (!overlap[EFFECT_FS_DIRTY] || old_value.fs_dirty == incoming.fs_dirty)
            && (!overlap[EFFECT_VS_DIRTY] || old_value.vs_dirty == incoming.vs_dirty)
            && (!overlap[EFFECT_CSR] || old_value.csr == incoming.csr)
            && (!overlap[EFFECT_NEXT_PC]
                || (old_value.next_pc == incoming.next_pc
                    && old_value.next_pc_kind == incoming.next_pc_kind))
            && (!overlap[EFFECT_SYSTEM] || old_value.system_effect == incoming.system_effect);
    endfunction
    /* verilator lint_on UNUSEDSIGNAL */

    assign effects_o = rows_q;

    always_comb begin
        for (int slot = 0; slot < ROB_ENTRIES; slot++) begin
            complete_o[slot] = rows_q[slot].allocated
                && (rows_q[slot].payload.present & rows_q[slot].required) == rows_q[slot].required;
        end
        for (int lane = 0; lane < RENAME_WIDTH; lane++) begin
            update_capacity_o[lane] = rows_q[update_i[lane].completion.work.parent.index].allocated
                && rows_q[update_i[lane].completion.work.parent.index].owner == update_i[lane].completion.work;
        end
    end

    always_comb begin
        rows_d = rows_q;

        for (int slot = 0; slot < ROB_ENTRIES; slot++) begin
            // FENCE.I keeps the existing dedicated frontend/cache synchronization.
            // Its registered accepted completion supplies the sidecar system group;
            // no second execution or external maintenance request is generated.
            if (rows_q[slot].allocated
                && work_matches(banks_i[bank_of(slot)][row_of(slot)], rows_q[slot].owner)
                && banks_i[bank_of(slot)][row_of(slot)].instruction.decoded.opcode == OP_FENCE_I
                && banks_i[bank_of(slot)][row_of(slot)].satisfied.ordered
                && !banks_i[bank_of(slot)][row_of(slot)].fault.recorded) begin
                rows_d[slot].payload.present[EFFECT_SYSTEM] = 1'b1;
                rows_d[slot].payload.system_effect.valid = 1'b1;
                rows_d[slot].payload.system_effect.kind = SYSTEM_FENCE_I;
            end
            if (retired_i[slot]) begin
                rows_d[slot].published = rows_q[slot].payload.present;
                rows_d[slot].allocated = 1'b0;
            end
            if (cleanup_valid_i
                && rows_q[slot].owner.parent == cleanup_i.instruction.parent
                && rows_q[slot].owner.instr_id == cleanup_i.instruction.decoded.fetched.instr_id) begin
                rows_d[slot].allocated = 1'b0;
                rows_d[slot].cleanup_consumed = 1'b1;
            end
        end

        for (int lane = 0; lane < RENAME_WIDTH; lane++) begin
            if (update_applied_i[lane] && update_capacity_o[lane]) begin
                rows_d[update_i[lane].completion.work.parent.index].payload = merge(
                    rows_d[update_i[lane].completion.work.parent.index].payload,
                    update_i[lane].effects
                );
            end
        end

        if (resolution_applied_i) begin
            rows_d[resolution_i.work.parent.index].payload.present[EFFECT_NEXT_PC] = 1'b1;
            rows_d[resolution_i.work.parent.index].payload.next_pc = resolution_i.actual_next_pc;
            rows_d[resolution_i.work.parent.index].payload.next_pc_kind = NEXT_BRANCH;
        end

        for (int lane = 0; lane < RENAME_WIDTH; lane++) begin
            if (lane < int'(admission_count_i)) begin
                rows_d[admission_i[lane].work.parent.index] = '0;
                rows_d[admission_i[lane].work.parent.index].allocated = 1'b1;
                rows_d[admission_i[lane].work.parent.index].owner = admission_i[lane].work;
                rows_d[admission_i[lane].work.parent.index].required[EFFECT_NEXT_PC] = 1'b1;
                rows_d[admission_i[lane].work.parent.index].required[EFFECT_FLAGS]
                    = admission_i[lane].instruction.decoded.fp_ctrl.writes_fflags;
                rows_d[admission_i[lane].work.parent.index].required[EFFECT_CSR]
                    = admission_i[lane].instruction.decoded.csr_ctrl.valid;
                rows_d[admission_i[lane].work.parent.index].required[EFFECT_SYSTEM]
                    = admission_i[lane].instruction.decoded.opcode
                        inside {OP_MRET, OP_FENCE, OP_FENCE_I, OP_CBO_CLEAN, OP_CBO_FLUSH, OP_CBO_INVAL};

                if (!branch(admission_i[lane].instruction.decoded)
                    && admission_i[lane].instruction.decoded.opcode != OP_MRET) begin
                    rows_d[admission_i[lane].work.parent.index].payload.present[EFFECT_NEXT_PC] = 1'b1;
                    rows_d[admission_i[lane].work.parent.index].payload.next_pc
                        = admission_i[lane].instruction.decoded.fetched.pc
                        + 64'(instr_length_bytes(admission_i[lane].instruction.decoded.fetched.length));
                    rows_d[admission_i[lane].work.parent.index].payload.next_pc_kind = NEXT_SEQUENTIAL;
                end
                if (admission_i[lane].instruction.scalar_mapping.valid
                    && admission_i[lane].instruction.scalar_mapping.reg_class == REG_FP) begin
                    rows_d[admission_i[lane].work.parent.index].required[EFFECT_FS_DIRTY] = 1'b1;
                    rows_d[admission_i[lane].work.parent.index].payload.present[EFFECT_FS_DIRTY] = 1'b1;
                    rows_d[admission_i[lane].work.parent.index].payload.fs_dirty = 1'b1;
                end
            end
        end
    end

    for (genvar slot = 0; slot < ROB_ENTRIES; slot++) begin : g_rows
        always_ff @(posedge clk_i) begin
            if (!rst_ni) begin
                rows_q[slot] <= '0;
            end else begin
                rows_q[slot] <= rows_d[slot];
            end
        end
    end

    always_ff @(posedge clk_i) begin
        if (rst_ni) begin
            // synthesis translate_off
            for (int lane = 0; lane < RENAME_WIDTH; lane++) begin
                if (update_applied_i[lane]) begin
                    assert (update_capacity_o[lane])
                        else $fatal(1, "EX effect update without retained owner");
                    assert (duplicate_consistent(
                        rows_q[update_i[lane].completion.work.parent.index].payload,
                        update_i[lane].effects))
                        else $fatal(1, "EX conflicting duplicate effect");
                end
                if (lane < int'(admission_count_i)) begin
                    assert (!rows_q[admission_i[lane].work.parent.index].allocated)
                        else $fatal(1, "EX effect row reallocated before release");
                end
            end
            for (int slot = 0; slot < ROB_ENTRIES; slot++) begin
                if (retired_i[slot]) begin
                    assert (complete_o[slot] && work_matches(
                        banks_i[bank_of(slot)][row_of(slot)], rows_q[slot].owner))
                        else $fatal(1, "CM retirement without complete live effects");
                end
            end
            // synthesis translate_on
        end
    end

    /* verilator lint_off UNUSEDSIGNAL */
    logic unused_service_fields;
    assign unused_service_fields = ^{resolution_i, cleanup_i};
    /* verilator lint_on UNUSEDSIGNAL */

endmodule

`default_nettype wire
