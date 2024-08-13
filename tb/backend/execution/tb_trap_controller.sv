`default_nettype none

module tb_trap_controller;
    import eisoc_config_pkg::*;
    import eisoc_types_pkg::*;
    import eisoc_frontend_pkg::*;
    import eisoc_rename_pkg::*;
    import eisoc_rob_pkg::*;
    import eisoc_execution_pkg::*;

    logic clk_i, rst_ni;
    logic fault_valid_i;
    rob_entry_t head_i;
    pc_t committed_next_pc_i;
    xlen_t mstatus_i, mie_i, mip_i, mtvec_i;
    logic irreversible_pending_i, service_accepting_irreversible_i;
    logic service_boundary_reserved_i, recovery_active_i, recovery_complete_i;
    logic synchronization_publish_i;
    parent_effect_t synchronization_i;
    logic synchronization_capacity_o, block_retirement_o, block_authorization_o;
    logic recovery_valid_o, recovery_ready_i;
    backend_recovery_t recovery_o;
    logic trap_publish_o, event_admitted_o, event_active_o;
    architectural_event_t event_o;
    int checks, publications;

    eisoc_trap_controller dut(.*);

    task automatic check(bit condition, string message);
        checks++;
        assert (condition) else $fatal(1, "CM EVENT %s", message);
    endtask

    task automatic tick();
        #3;
        if (trap_publish_o) publications++;
        clk_i = 1;
        #3;
        clk_i = 0;
        #1;
    endtask

    task automatic reset();
        rst_ni = 0;
        fault_valid_i = 0;
        head_i = '0;
        committed_next_pc_i = 64'h1_8000_0002;
        mstatus_i = 64'h1808;
        mie_i = 64'h880;
        mip_i = 0;
        mtvec_i = 64'h2_0000_0101;
        irreversible_pending_i = 0;
        service_accepting_irreversible_i = 0;
        service_boundary_reserved_i = 0;
        recovery_active_i = 0;
        recovery_complete_i = 0;
        synchronization_publish_i = 0;
        synchronization_i = '0;
        recovery_ready_i = 0;
        tick();
        check(!recovery_valid_o && !event_active_o && !trap_publish_o, "reset clears internal event");
        rst_ni = 1;
        #1;
    endtask

    task automatic drain_event(bit expected_trap);
        int before_publications;
        architectural_event_t retained;
        retained = event_o;
        before_publications = publications;
        repeat (19) begin
            check(recovery_valid_o && event_active_o && block_retirement_o
                && block_authorization_o, "retained event owns boundary under stall");
            check(event_o == retained && !trap_publish_o, "event payload stable before publication");
            tick();
        end
        recovery_ready_i = 1;
        #1;
        check(trap_publish_o == expected_trap, "trap publication versus already retired synchronization");
        check(recovery_o == event_o.recovery, "published recovery matches retained event");
        check(recovery_o.rename_command.authorized
            && recovery_o.rename_command.kind == RENAME_COMMITTED
            && recovery_o.rename_command.retained_references_discharged,
            "qualified committed recovery command");
        tick();
        check(!recovery_valid_o && !trap_publish_o && event_active_o,
            "exactly once publication with retained cleanup ownership");
        repeat (5) tick();
        check(publications == before_publications + int'(expected_trap), "publication conservation");
        recovery_complete_i = 1;
        tick();
        check(!event_active_o, "release after reconstruction completion");
        recovery_complete_i = 0;
        recovery_ready_i = 0;
    endtask

    initial begin
        clk_i = 0;
        checks = 0;
        publications = 0;
        reset();
        // Decode-originated system faults carry raw diagnostic bits in the ROB.
        // Publication must use the architectural ECALL/EBREAK mtval selection.
        for (int system_case = 0; system_case < 2; system_case++) begin
            reset();
            head_i.live = 1;
            head_i.instruction.decoded.fetched.pc = 64'h1_8000_0102;
            head_i.fault.recorded = 1;
            head_i.fault.selection_complete = 1;
            head_i.fault.state_complete = 1;
            head_i.fault.cause = system_case == 0 ? 64'd11 : 64'd3;
            head_i.fault.trap_value_valid = 1;
            head_i.fault.trap_value = system_case == 0 ? 64'h73 : 64'h9002;
            fault_valid_i = 1;
            tick();
            check(event_o.trap_value_valid && event_o.trap_value ==
                (system_case == 0 ? 64'd0 : 64'h1_8000_0102), "system architectural trap value");
            fault_valid_i = 0;
            drain_event(1);
        end

        // Matrix 4: final synchronous fault wins over both interrupts.
        head_i.live = 1;
        head_i.instruction.decoded.fetched.pc = 64'h3_0000_0002;
        head_i.fault.recorded = 1;
        head_i.fault.selection_complete = 1;
        head_i.fault.state_complete = 1;
        head_i.fault.cause = 2;
        head_i.fault.trap_value_valid = 1;
        head_i.fault.trap_value = 64'hffffffff;
        fault_valid_i = 1;
        mip_i = 64'h880;
        #1;
        check(event_admitted_o && block_retirement_o, "fault captures at F zero");
        tick();
        check(event_o.kind == EVENT_TRAP && event_o.cause == 2
            && event_o.mepc == 64'h3_0000_0002 && event_o.target == 64'h2_0000_0100
            && event_o.trap_value_valid && event_o.trap_value == 64'hffffffff,
            "synchronous direct target and full-width fault PC");
        fault_valid_i = 0;
        mip_i = 0;
        drain_event(1);

        // Matrix 5/7: nonfinal revocable fault does not suppress interrupt capture.
        reset();
        head_i.fault.recorded = 1;
        head_i.fault.selection_complete = 0;
        mip_i = 64'h880;
        tick();
        check(event_o.kind == EVENT_INTERRUPT && event_o.cause == 64'h800000000000000b
            && event_o.mepc == committed_next_pc_i && event_o.target == 64'h2_0000_012c,
            "external priority, vectored target, committed boundary");
        mip_i = 0;
        committed_next_pc_i = 64'hdeadbeef;
        fault_valid_i = 1;
        head_i.fault.cause = 11;
        tick();
        check(event_o.kind == EVENT_INTERRUPT && event_o.mepc == 64'h1_8000_0002,
            "admitted interrupt survives deassertion and later fault");
        fault_valid_i = 0;
        drain_event(1);

        // Provisional eligibility disappearing before the edge is not admission.
        reset();
        mip_i = 64'h80;
        #1;
        check(event_admitted_o, "timer provisional candidate");
        mip_i = 0;
        tick();
        check(!event_active_o, "provisional interrupt withdrawn before capture");
        mip_i = 64'h80;
        mtvec_i = 64'h400;
        tick();
        check(event_o.cause == 64'h8000000000000007 && event_o.target == 64'h400,
            "timer direct trap");
        mip_i = 0;
        drain_event(1);

        // Matrix 13/15: reserve irreversible service boundary before handshake.
        reset();
        mip_i = 64'h880;
        service_boundary_reserved_i = 1;
        service_accepting_irreversible_i = 1;
        #1;
        check(!event_admitted_o && !block_authorization_o, "older service reserves boundary");
        tick();
        service_accepting_irreversible_i = 0;
        service_boundary_reserved_i = 0;
        irreversible_pending_i = 1;
        repeat (23) begin
            #1;
            check(!event_admitted_o && !event_active_o, "pending irreversible service defers interrupt");
            tick();
        end
        irreversible_pending_i = 0;
        tick();
        check(event_active_o, "interrupt admitted after terminal service resolution");
        mip_i = 0;
        drain_event(1);

        // Matrix 11/12: prepared singleton effect is inert until final acceptance.
        reset();
        synchronization_i.payload.system_effect.kind = SYSTEM_PMP_SYNC;
        synchronization_i.payload.system_effect.synchronization_target = 64'h80000200;
        synchronization_i.payload.next_pc = 64'h80000200;
        repeat (17) begin
            check(synchronization_capacity_o && !event_admitted_o && !recovery_valid_o,
                "prepared PMP effect held at F zero");
            tick();
        end
        synchronization_publish_i = 1;
        tick();
        synchronization_publish_i = 0;
        check(event_o.kind == EVENT_PMP_SYNC && event_o.requires_f1 && !event_o.requires_f0,
            "PMP event created only by final retirement");
        drain_event(0);

        // Matrix 6: new interrupt is sampled after MRET's committed status/PC.
        reset();
        mstatus_i[3] = 0;
        mip_i = 64'h80;
        synchronization_i.payload.system_effect.kind = SYSTEM_MRET;
        synchronization_i.payload.system_effect.synchronization_target = 64'h1_0000_0202;
        synchronization_i.payload.next_pc = 64'h1_0000_0202;
        synchronization_publish_i = 1;
        tick();
        synchronization_publish_i = 0;
        mstatus_i[3] = 1;
        committed_next_pc_i = 64'h1_0000_0202;
        check(event_o.kind == EVENT_RETURN && event_o.target == committed_next_pc_i,
            "MRET retains return event ahead of newly enabled interrupt");
        drain_event(0);
        #1;
        check(event_admitted_o && block_retirement_o, "post-MRET interrupt boundary before retirement");
        tick();
        mip_i = 0;
        check(event_o.kind == EVENT_INTERRUPT && event_o.mepc == 64'h1_0000_0202,
            "post-MRET interrupt captures return PC");
        drain_event(1);

        // Matrix 19: reset discards purely internal admitted state.
        reset();
        mip_i = 64'h80;
        tick();
        check(event_active_o, "internal event allocated");
        reset();
        check(!event_active_o && !trap_publish_o, "internal event cancelled on reset");
        $display("PASS trap controller checks=%0d publications=%0d", checks, publications);
        $finish;
    end
endmodule
`default_nettype wire
