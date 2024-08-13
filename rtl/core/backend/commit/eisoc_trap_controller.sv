`default_nettype none

module eisoc_trap_controller
    import eisoc_config_pkg::*;
    import eisoc_types_pkg::*;
    import eisoc_frontend_pkg::*;
    import eisoc_rename_pkg::*;
    import eisoc_rob_pkg::*;
    import eisoc_execution_pkg::*;
(
    input logic clk_i,
    input logic rst_ni,
    input logic fault_valid_i,
    input rob_entry_t head_i,
    input pc_t committed_next_pc_i,
    input xlen_t mstatus_i,
    input xlen_t mie_i,
    input xlen_t mip_i,
    input xlen_t mtvec_i,
    input logic irreversible_pending_i,
    input logic service_accepting_irreversible_i,
    input logic service_boundary_reserved_i,
    input logic recovery_active_i,
    input logic recovery_complete_i,

    input logic synchronization_publish_i,
    input parent_effect_t synchronization_i,
    output logic synchronization_capacity_o,
    output logic block_retirement_o,
    output logic block_authorization_o,

    output logic recovery_valid_o,
    input logic recovery_ready_i,
    output backend_recovery_t recovery_o,
    output logic trap_publish_o,
    output architectural_event_t event_o,
    output logic event_admitted_o,
    output logic event_active_o
);
    architectural_event_t event_q, candidate;
    logic admitted_q, recovery_accepted_q, published_q;
    logic interrupt_eligible;
    logic precise_fault;
    logic capture;
    logic [3:0] interrupt_cause;

    // fault_valid_i includes terminal-ticket and partial-state qualification.
    assign precise_fault = fault_valid_i;
    assign interrupt_eligible = mstatus_i[3] && ((mie_i[11] && mip_i[11]) || (mie_i[7] && mip_i[7]));
    assign interrupt_cause = mie_i[11] && mip_i[11] ? 4'd11 : 4'd7;
    assign synchronization_capacity_o = rst_ni && !admitted_q && !recovery_active_i
        && !irreversible_pending_i && !precise_fault && !interrupt_eligible;
    assign block_retirement_o = admitted_q || precise_fault
        || (interrupt_eligible && !irreversible_pending_i && !service_boundary_reserved_i);
    assign block_authorization_o = block_retirement_o;
    assign capture = rst_ni && !admitted_q && !recovery_active_i
        && !service_boundary_reserved_i && (precise_fault || (!irreversible_pending_i && interrupt_eligible));
    assign event_admitted_o = capture || synchronization_publish_i;
    assign event_active_o = admitted_q;
    assign recovery_valid_o = rst_ni && admitted_q && !recovery_accepted_q;
    assign recovery_o = event_q.recovery;
    assign event_o = event_q;
    assign trap_publish_o = recovery_valid_o && recovery_ready_i && !published_q && event_q.requires_f0;

    always_comb begin
        candidate = '0;
        candidate.frontier = committed_next_pc_i;
        candidate.requires_f0 = 1'b1;
        candidate.kind = precise_fault ? EVENT_TRAP : EVENT_INTERRUPT;
        candidate.owner_valid = precise_fault;
        candidate.owner = initial_work(head_i.instruction);
        candidate.cause = precise_fault ? head_i.fault.cause : (64'h8000_0000_0000_0000 | XLEN'(interrupt_cause));
        candidate.trap_value_valid = precise_fault && head_i.fault.trap_value_valid;
        candidate.trap_value = head_i.fault.trap_value;
        // Decode-time exceptions retain raw diagnostic bits in the allocation ROB.
        // Architectural trap publication applies the selected system mtval policy.
        if (precise_fault && head_i.fault.cause inside {64'd3, 64'd11}) begin
            candidate.trap_value_valid = 1'b1;
            candidate.trap_value = head_i.fault.cause == 64'd3
                ? head_i.instruction.decoded.fetched.pc : 64'd0;
        end
        candidate.mepc = precise_fault ? head_i.instruction.decoded.fetched.pc : committed_next_pc_i;
        candidate.target = {mtvec_i[63:2], 2'b00};
        if (!precise_fault && mtvec_i[1:0] == 2'b01)
            candidate.target += XLEN'(interrupt_cause) << 2;
        candidate.status_mask = 64'h88;
        candidate.status_value = {56'b0, mstatus_i[3], 7'b0};
        candidate.recovery.rename_command.kind = RENAME_COMMITTED;
        candidate.recovery.rename_command.authorized = 1'b1;
        candidate.recovery.rename_command.retained_references_discharged = 1'b1;
        candidate.recovery.rename_command.scope.cause = precise_fault ? REC_EXCEPTION : REC_INTERRUPT;
        candidate.recovery.rename_command.scope.scope = REC_ARCHITECTURAL;
        candidate.recovery.rename_command.scope.boundary_valid = 1'b0;
        candidate.recovery.rename_command.scope.redirect_valid = 1'b1;
        candidate.recovery.rename_command.scope.redirect_pc = candidate.target;
        candidate.recovery.boundary_owner.parent = head_i.instruction.parent;
        candidate.recovery.boundary_owner.instr_id = head_i.instruction.decoded.fetched.instr_id;

        if (synchronization_publish_i) begin
            candidate = '0;
            candidate.kind = synchronization_i.payload.system_effect.kind == SYSTEM_MRET ? EVENT_RETURN : EVENT_PMP_SYNC;
            candidate.owner_valid = 1'b1;
            candidate.owner = synchronization_i.owner;
            candidate.frontier = synchronization_i.payload.next_pc;
            candidate.target = synchronization_i.payload.system_effect.synchronization_target;
            candidate.requires_f1 = 1'b1;
            candidate.status_mask = synchronization_i.payload.system_effect.status_mask;
            candidate.status_value = synchronization_i.payload.system_effect.status_value;
            candidate.recovery.rename_command.kind = RENAME_COMMITTED;
            candidate.recovery.rename_command.authorized = 1'b1;
            candidate.recovery.rename_command.retained_references_discharged = 1'b1;
            candidate.recovery.rename_command.scope.cause = candidate.kind == EVENT_RETURN ? REC_RETURN : REC_SYNCHRONIZATION;
            candidate.recovery.rename_command.scope.scope = REC_ARCHITECTURAL;
            // The singleton owner has just retired. Restore the new committed map
            // and kill all remaining unretired work without probing a freed owner.
            candidate.recovery.rename_command.scope.boundary_valid = 1'b0;
            candidate.recovery.rename_command.scope.redirect_valid = 1'b1;
            candidate.recovery.rename_command.scope.redirect_pc = candidate.target;
        end
    end

    always_ff @(posedge clk_i) begin
        if (!rst_ni) begin
            admitted_q <= 1'b0;
            recovery_accepted_q <= 1'b0;
            published_q <= 1'b0;
            event_q <= '0;
            assert (!irreversible_pending_i)
                else $fatal(1, "CM reset requires quiesced external irreversible transactions");
        end else begin
            if (capture || synchronization_publish_i) begin
                event_q <= candidate;
                admitted_q <= 1'b1;
                recovery_accepted_q <= 1'b0;
                published_q <= synchronization_publish_i;
            end
            if (recovery_valid_o && recovery_ready_i) begin
                recovery_accepted_q <= 1'b1;
                published_q <= 1'b1;
            end
            if (admitted_q && recovery_accepted_q && recovery_complete_i) begin
                admitted_q <= 1'b0;
                recovery_accepted_q <= 1'b0;
                published_q <= 1'b0;
            end
            if (synchronization_publish_i) assert (synchronization_capacity_o)
                else $fatal(1, "CM singleton synchronization published without retained event capacity");
            assert (!(event_admitted_o && service_accepting_irreversible_i))
                else $fatal(1, "CM interrupt/event admission conflicts with irreversible acceptance");
        end
    end

    /* verilator lint_off UNUSEDSIGNAL */
    logic unused_status;
    assign unused_status = ^{mstatus_i, mie_i, mip_i, head_i, synchronization_i};
    /* verilator lint_on UNUSEDSIGNAL */
endmodule

`default_nettype wire
