`default_nettype none

// Idempotent replay ingress. This ledger records accepted requests, not allocation.
module eisoc_replay_guard
    import eisoc_config_pkg::*;
    import eisoc_types_pkg::*;
    import eisoc_frontend_pkg::*;
    import eisoc_backend_pkg::*;
    import eisoc_rob_pkg::*;
(
    input logic clk_i,
    input logic rst_ni,
    input rob_banks_t banks_i,
    input logic blocked_i,
    input logic reconstruction_active_i,
    input logic valid_i,
    output logic ready_o,
    input backend_recovery_t request_i,
    output logic valid_o,
    input logic ready_i,
    output backend_recovery_t request_o,
    output logic discarded_o
);
    typedef struct packed {
        logic valid;
        producer_ref_t owner;
        recovery_t scope;
    } replay_record_t;

    replay_record_t [ROB_ENTRIES-1:0] seen_q;
    backend_recovery_t global_q;
    logic global_seen_q;
    logic current_owner, stale, duplicate;
    integer slot;
    /* verilator lint_off UNUSEDSIGNAL */
    rob_entry_t entry;
    /* verilator lint_on UNUSEDSIGNAL */

    always_comb begin
        slot = int'(request_i.boundary_owner.parent.index);
        entry = '0;
        current_owner = 1'b0;
        duplicate = 1'b0;
        if (slot < ROB_ENTRIES) begin
            entry = banks_i[bank_of(slot)][row_of(slot)];
            current_owner = entry.occupied && entry.live && !entry.fault.recorded
                && entry.instruction.parent == request_i.boundary_owner.parent
                && entry.generation == request_i.boundary_owner.parent.generation
                && entry.instruction.decoded.fetched.instr_id == request_i.boundary_owner.instr_id
                && request_i.rename_command.scope.boundary == request_i.boundary_owner.instr_id;
            duplicate = seen_q[slot].valid && seen_q[slot].owner == request_i.boundary_owner
                && (seen_q[slot].scope.boundary_inclusive
                    || !request_i.rename_command.scope.boundary_inclusive);
        end
        stale = request_i.rename_command.scope.boundary_valid && !current_owner;
        if (!request_i.rename_command.scope.boundary_valid)
            duplicate = global_seen_q && reconstruction_active_i && global_q == request_i;
    end

    assign request_o = request_i;
    assign valid_o = rst_ni && valid_i && !stale && !duplicate && !blocked_i;
    assign ready_o = rst_ni && (stale || duplicate || (!blocked_i && ready_i));
    assign discarded_o = rst_ni && valid_i && (stale || duplicate);

    always_ff @(posedge clk_i) begin
        if (!rst_ni) begin
            for (int index = 0; index < ROB_ENTRIES; index++) seen_q[index] <= '0;
            global_q <= '0;
            global_seen_q <= 1'b0;
        end else begin
            for (int index = 0; index < ROB_ENTRIES; index++) begin
                if (!banks_i[bank_of(index)][row_of(index)].occupied
                    || banks_i[bank_of(index)][row_of(index)].instruction.parent != seen_q[index].owner.parent
                    || banks_i[bank_of(index)][row_of(index)].instruction.decoded.fetched.instr_id != seen_q[index].owner.instr_id)
                    seen_q[index].valid <= 1'b0;
            end
            if (!reconstruction_active_i) global_seen_q <= 1'b0;
            if (valid_o && ready_i) begin
                if (request_i.rename_command.scope.boundary_valid) begin
                    seen_q[slot].valid <= 1'b1;
                    seen_q[slot].owner <= request_i.boundary_owner;
                    seen_q[slot].scope <= request_i.rename_command.scope;
                end else begin
                    global_seen_q <= 1'b1;
                    global_q <= request_i;
                end
            end
        end
    end
endmodule

`default_nettype wire
