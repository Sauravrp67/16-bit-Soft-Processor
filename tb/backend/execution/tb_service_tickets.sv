`default_nettype none

module tb_service_tickets;
    import eisoc_config_pkg::*;
    import eisoc_types_pkg::*;
    import eisoc_frontend_pkg::*;
    import eisoc_backend_pkg::*;
    import eisoc_rename_pkg::*;
    import eisoc_rob_pkg::*;
    import eisoc_dispatch_pkg::*;
    import eisoc_issue_pkg::*;
    import eisoc_execution_pkg::*;

    localparam int REQUESTERS = NUM_AGUS + 1;
    logic clk_i, rst_ni;
    rename_count_t admission_count_i;
    dispatch_admissions_t admission_i;
    rob_banks_t banks_i;
    logic recovery_fire_i;
    recovery_t recovery_i;
    logic [ROB_ENTRIES-1:0] retired_i;
    logic cleanup_valid_i;
    rob_cleanup_t cleanup_i;
    logic authorization_valid_i, authorization_ready_o;
    rob_entry_t head_i;
    logic block_authorization_i;
    logic [REQUESTERS-1:0] request_valid_i, request_ready_o;
    memory_request_t [REQUESTERS-1:0] request_i;
    logic probe_valid_o;
    memory_request_t probe_o;
    logic classification_valid_i;
    service_kind_e classification_kind_i;
    logic classification_authorization_i, classification_irrevocable_i;
    logic service_valid_o, service_ready_i;
    memory_request_t service_o;
    logic service_cancel_o, accepting_irreversible_o, irreversible_reserved_o;
    logic response_valid_i, response_ready_o;
    service_ref_t response_reference_i;
    rob_completion_t response_i;
    logic completion_valid_o, completion_ready_i;
    execution_result_t completion_o;
    logic irreversible_pending_o, head_fault_safe_o;
    int checks, service_accepts, completion_accepts;

    eisoc_service_tickets dut(.*);

    task automatic check(bit condition, string message);
        checks++;
        assert (condition) else $fatal(1, "CM TICKET %s", message);
    endtask

    task automatic tick();
        #3;
        if (service_valid_o && service_ready_i) service_accepts++;
        if (completion_valid_o && completion_ready_i) completion_accepts++;
        clk_i = 1;
        #3; clk_i = 0;
        #1;
    endtask

    task automatic allocate(int slot, instr_id_t identity);
        admission_i = '0;
        admission_i[0].work.parent.index = rob_idx_t'(slot);
        admission_i[0].work.parent.generation = 1;
        admission_i[0].work.instr_id = identity;
        admission_i[0].instruction.parent = admission_i[0].work.parent;
        admission_i[0].instruction.decoded.fetched.instr_id = identity;
        banks_i[bank_of(slot)][row_of(slot)] = '0;
        banks_i[bank_of(slot)][row_of(slot)].occupied = 1;
        banks_i[bank_of(slot)][row_of(slot)].live = 1;
        banks_i[bank_of(slot)][row_of(slot)].generation = 1;
        banks_i[bank_of(slot)][row_of(slot)].instruction = admission_i[0].instruction;
        banks_i[bank_of(slot)][row_of(slot)].required.ordered = 1;
        admission_count_i = 1;
        tick();
        admission_count_i = 0;
    endtask

    task automatic operands(int slot, service_kind_e kind);
        request_i = '0;
        request_i[0].owner = initial_work(banks_i[bank_of(slot)][row_of(slot)].instruction);
        request_i[0].kind = kind;
        request_i[0].address = 64'h1_fffffff8;
        request_i[0].store_value = 64'hfedcba9876543210;
        request_i[0].byte_enable = 8'hff;
        request_valid_i = '0;
        request_valid_i[0] = 1;
        #1;
        check(request_ready_o == REQUESTERS'(1), "operand record capacity");
        tick();
        request_valid_i = '0;
        for (int cycle = 0; cycle < ROB_ENTRIES + 4; cycle++) begin
            if (probe_valid_o) begin
                check(probe_o == request_i[0], "complete service operand retention");
                classification_kind_i = kind;
                classification_valid_i = 1;
                tick();
                classification_valid_i = 0;
                return;
            end
            tick();
        end
        $fatal(1, "CM TICKET classification progress");
    endtask

    task automatic terminal(int slot, bit fault);
        response_reference_i = '{owner:initial_work(banks_i[bank_of(slot)][row_of(slot)].instruction),
            kind:SERVICE_STORE, subindex:1'b0};
        response_i = '0;
        response_i.work = response_reference_i.owner;
        response_i.memory_complete = 1;
        response_i.ordered_complete = 1;
        response_i.fault.recorded = fault;
        response_i.fault.selection_complete = fault;
        response_i.fault.state_complete = fault;
        response_i.fault.cause = fault ? 64'd7 : 0;
        response_valid_i = 1;
        #1;
        check(response_ready_o, "terminal response can drain");
        tick();
        response_valid_i = 0;
    endtask

    task automatic await_completion();
        for (int cycle = 0; cycle < ROB_ENTRIES + 4; cycle++) begin
            if (completion_valid_o) return;
            tick();
        end
        $fatal(1, "CM TICKET completion progress");
    endtask

    initial begin
        memory_request_t held_request;
        execution_result_t held_completion;
        int before_accepts;

        clk_i = 0; rst_ni = 0;
        admission_count_i = 0; admission_i = '0;
        for (int bank = 0; bank < ROB_BANKS; bank++)
            for (int row = 0; row < ROB_ROWS; row++) banks_i[bank][row] = '0;
        recovery_fire_i = 0; recovery_i = '0; retired_i = '0;
        cleanup_valid_i = 0; cleanup_i = '0;
        authorization_valid_i = 0; head_i = '0; block_authorization_i = 0;
        request_valid_i = '0; request_i = '0;
        classification_valid_i = 0; classification_kind_i = SERVICE_LOAD;
        classification_authorization_i = 0; classification_irrevocable_i = 0;
        service_ready_i = 0; response_valid_i = 0;
        response_reference_i = '0; response_i = '0; completion_ready_i = 0;
        checks = 0; service_accepts = 0; completion_accepts = 0;
        tick(); rst_ni = 1;

        allocate(0, 10);
        head_i = banks_i[0][0];
        authorization_valid_i = 1;
        #1;
        check(authorization_ready_o, "head permission accepted without operands");
        tick(); authorization_valid_i = 0;
        check(!irreversible_pending_o && !service_valid_o && !probe_valid_o,
            "head authorization is not irreversible service acceptance");
        operands(0, SERVICE_STORE);
        #1;
        check(service_valid_o && irreversible_reserved_o && !irreversible_pending_o,
            "classified authorized store reserves boundary before effect");
        check(service_o.allowed_scope.scope == REC_ARCHITECTURAL
            && service_o.allowed_scope.boundary_valid
            && service_o.allowed_scope.boundary == service_o.owner.instr_id
            && !service_o.allowed_scope.boundary_inclusive && !service_o.allowed_scope.redirect_valid,
            "authorization retains owner-survival scope without a redirect");
        held_request = service_o;
        repeat (19) begin
            check(service_valid_o && service_o == held_request && !accepting_irreversible_o,
                "stalled published external request stable");
            tick();
        end
        service_ready_i = 1;
        #1;
        check(accepting_irreversible_o, "external effect start distinct from authorization");
        tick(); service_ready_i = 0;
        check(irreversible_pending_o && !head_fault_safe_o && service_accepts == 1,
            "accepted irreversible owner retained until terminal response");

        if ($test$plusargs("ILLEGAL_CORE_RESET")) begin
            rst_ni = 0;
            tick();
            $fatal(1, "test expected core-only reset policy rejection");
        end

        // A compatible younger recovery must preserve the accepted older ticket.
        recovery_i = '{cause:REC_REPLAY, scope:REC_ARCHITECTURAL, boundary_valid:1'b1,
            boundary:64'd20, boundary_inclusive:1'b1, redirect_valid:1'b1, redirect_pc:64'h1000};
        recovery_fire_i = 1;
        tick(); recovery_fire_i = 0;
        check(irreversible_pending_o && !head_fault_safe_o && !service_valid_o,
            "recovery preserves surviving irreversible ticket without reissue");
        block_authorization_i = 1;
        repeat (23) tick();
        block_authorization_i = 0;
        check(irreversible_pending_o && service_accepts == 1,
            "event backpressure cannot discard accepted external effect");

        // A stale allocation identity must drain without resolving this ticket.
        response_reference_i = '{owner:initial_work(head_i.instruction), kind:SERVICE_STORE, subindex:1'b0};
        response_reference_i.owner.parent.generation = 2;
        response_i = '0; response_i.work = response_reference_i.owner;
        response_valid_i = 1;
        tick(); response_valid_i = 0;
        check(!head_fault_safe_o && !completion_valid_o, "stale terminal identity ignored");
        terminal(0, 0);
        await_completion();
        held_completion = completion_o;
        check(held_completion.completion.work == initial_work(head_i.instruction)
            && held_completion.completion.memory_complete && held_completion.completion.ordered_complete,
            "terminal completion owns exact service identity");
        // Duplicate contradictory terminal is drained; first terminal is immutable.
        terminal(0, 1);
        repeat (17) begin
            check(completion_valid_o && completion_o == held_completion && !head_fault_safe_o,
                "terminal payload stable until completion acceptance");
            tick();
        end
        completion_ready_i = 1;
        tick(); completion_ready_i = 0;
        check(head_fault_safe_o && irreversible_pending_o && completion_accepts == 1,
            "terminal progress accepted before parent releases ticket");
        retired_i[0] = 1;
        tick(); retired_i = '0;
        banks_i[0][0] = '0;
        check(!irreversible_pending_o && !completion_valid_o, "retirement releases successful ticket");

        // Cancellation of a published revocable load wins over external ready.
        allocate(1, 30);
        operands(1, SERVICE_LOAD);
        before_accepts = service_accepts;
        recovery_i.boundary = 30;
        recovery_fire_i = 1;
        service_ready_i = 1;
        #1;
        check(service_cancel_o && !service_valid_o, "matching recovery suppresses external request handshake");
        tick(); recovery_fire_i = 0; service_ready_i = 0;
        banks_i[bank_of(1)][row_of(1)].live = 0;
        check(service_accepts == before_accepts && !irreversible_pending_o,
            "cancelled revocable request has no external effect");
        cleanup_i.producer.parent = banks_i[bank_of(1)][row_of(1)].instruction.parent;
        cleanup_i.producer.instr_id = 30;
        cleanup_valid_i = 1;
        tick(); cleanup_valid_i = 0;
        banks_i[bank_of(1)][row_of(1)] = '0;

        // Fault terminal is independent of irreversible effect start.
        allocate(2, 40);
        head_i = banks_i[bank_of(2)][row_of(2)];
        authorization_valid_i = 1;
        tick(); authorization_valid_i = 0;
        operands(2, SERVICE_STORE);
        service_ready_i = 1;
        tick(); service_ready_i = 0;
        terminal(2, 1);
        await_completion();
        check(completion_o.completion.fault.recorded && !head_fault_safe_o,
            "fault evidence waits for retained terminal consumption");
        completion_ready_i = 1;
        tick(); completion_ready_i = 0;
        check(head_fault_safe_o, "selected fault can publish after terminal completion");
        cleanup_i.producer.parent = head_i.instruction.parent;
        cleanup_i.producer.instr_id = 40;
        cleanup_valid_i = 1;
        tick(); cleanup_valid_i = 0;
        banks_i[bank_of(2)][row_of(2)] = '0;
        check(!irreversible_pending_o && service_accepts == 2 && completion_accepts == 2,
            "service and terminal ownership conservation");
        rst_ni = 0;
        tick();
        $display("PASS service tickets checks=%0d external=%0d terminals=%0d", checks, service_accepts, completion_accepts);
        $finish;
    end
endmodule
`default_nettype wire
