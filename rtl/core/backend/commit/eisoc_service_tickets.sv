`default_nettype none

module eisoc_service_tickets
    import eisoc_config_pkg::*;
    import eisoc_types_pkg::*;
    import eisoc_frontend_pkg::*;
    import eisoc_backend_pkg::*;
    import eisoc_rename_pkg::*;
    import eisoc_rob_pkg::*;
    import eisoc_dispatch_pkg::*;
    import eisoc_issue_pkg::*;
    import eisoc_execution_pkg::*;
#(
    parameter int REQUESTERS = NUM_AGUS + 1
)(
    input logic clk_i,
    input logic rst_ni,
    input rename_count_t admission_count_i,
    input dispatch_admissions_t admission_i,
    input rob_banks_t banks_i,
    input logic recovery_fire_i,
    input recovery_t recovery_i,
    input logic [ROB_ENTRIES-1:0] retired_i,
    input logic cleanup_valid_i,
    input rob_cleanup_t cleanup_i,

    input logic authorization_valid_i,
    output logic authorization_ready_o,
    input rob_entry_t head_i,
    input logic block_authorization_i,
    input logic [REQUESTERS-1:0] request_valid_i,
    output logic [REQUESTERS-1:0] request_ready_o,
    input memory_request_t [REQUESTERS-1:0] request_i,

    output logic probe_valid_o,
    output memory_request_t probe_o,
    input logic classification_valid_i,
    input service_kind_e classification_kind_i,
    input logic classification_authorization_i,
    input logic classification_irrevocable_i,
    output logic service_valid_o,
    input logic service_ready_i,
    output memory_request_t service_o,
    output logic service_cancel_o,
    output logic accepting_irreversible_o,
    output logic irreversible_reserved_o,

    input logic response_valid_i,
    output logic response_ready_o,
    input service_ref_t response_reference_i,
    input rob_completion_t response_i,
    output logic completion_valid_o,
    input logic completion_ready_i,
    output execution_result_t completion_o,

    output logic irreversible_pending_o,
    output logic head_fault_safe_o
);
    typedef struct packed {
        service_ticket_t ticket;
        memory_request_t request;
        logic classified;
        logic needs_authorization;
        logic irrevocable_on_accept;
        logic authorization_notice;
        logic terminal_pending;
        rob_completion_t terminal;
    } ticket_row_t;
    ticket_row_t [ROB_ENTRIES-1:0] rows_q, rows_d;
    rob_idx_t request_slot_q, response_slot_q;
    logic request_selected_q, response_selected_q;
    logic request_live, response_live;
    logic choose_request, choose_response;
    rob_idx_t request_choice, response_choice;
    integer next_request_q, next_response_q;
    execution_result_t completion_q;
    logic completion_notice_q, completion_terminal_q;
    logic classified_wait;
    logic required_authorization, required_irrevocable;

    /* verilator lint_off UNUSEDSIGNAL */
    function automatic logic owner_live(work_ref_t owner);
        rob_entry_t entry;
        entry = banks_i[bank_of(int'(owner.parent.index))][row_of(int'(owner.parent.index))];
        return work_matches(entry, owner) && !(recovery_fire_i && killed(recovery_i, owner.instr_id));
    endfunction
    function automatic logic executable(work_ref_t owner);
        rob_entry_t entry;
        entry = banks_i[bank_of(int'(owner.parent.index))][row_of(int'(owner.parent.index))];
        return owner_live(owner) && !entry.fault.recorded;
    endfunction
    /* verilator lint_on UNUSEDSIGNAL */

    assign authorization_ready_o = rst_ni && !block_authorization_i
        && rows_q[head_i.instruction.parent.index].ticket.allocated
        && rows_q[head_i.instruction.parent.index].ticket.reference.owner == initial_work(head_i.instruction);
    assign request_live = rows_q[request_slot_q].ticket.allocated
        && executable(rows_q[request_slot_q].ticket.reference.owner);
    assign response_live = rows_q[response_slot_q].ticket.allocated
        && owner_live(rows_q[response_slot_q].ticket.reference.owner);
    assign probe_valid_o = rst_ni && request_selected_q && request_live && !rows_q[request_slot_q].classified;
    assign probe_o = rows_q[request_slot_q].request;
    assign service_valid_o = rst_ni && request_selected_q && request_live && rows_q[request_slot_q].classified
        && (!rows_q[request_slot_q].needs_authorization || rows_q[request_slot_q].ticket.authorized);
    assign service_cancel_o = rst_ni && request_selected_q && !request_live;
    always_comb begin
        service_o = rows_q[request_slot_q].request;
        service_o.authorized = rows_q[request_slot_q].ticket.authorized;
        // This is an owner-survival bound, not a new recovery request. A head
        // authorization permits compatible younger-only cleanup; it never
        // authorizes discarding this service's owner or an irreversible effect.
        service_o.allowed_scope = '0;
        if (service_o.authorized) begin
            service_o.allowed_scope.scope = REC_ARCHITECTURAL;
            service_o.allowed_scope.cause = REC_REPLAY;
            service_o.allowed_scope.boundary_valid = 1'b1;
            service_o.allowed_scope.boundary = service_o.owner.instr_id;
            service_o.allowed_scope.boundary_inclusive = 1'b0;
        end
    end
    // Reserve the architectural boundary from retained state before resolving
    // recovery handshakes. This avoids a circular service-accept/event decision.
    assign irreversible_reserved_o = rst_ni && request_selected_q
        && rows_q[request_slot_q].ticket.allocated && rows_q[request_slot_q].classified
        && rows_q[request_slot_q].irrevocable_on_accept && rows_q[request_slot_q].ticket.authorized
        && work_matches(banks_i[bank_of(int'(request_slot_q))][row_of(int'(request_slot_q))], rows_q[request_slot_q].ticket.reference.owner)
        && !banks_i[bank_of(int'(request_slot_q))][row_of(int'(request_slot_q))].fault.recorded;
    assign accepting_irreversible_o = service_valid_o && service_ready_i && rows_q[request_slot_q].irrevocable_on_accept;
    assign required_irrevocable = classification_irrevocable_i || classification_kind_i
        inside {SERVICE_STORE, SERVICE_MMIO_READ, SERVICE_MMIO_WRITE, SERVICE_AMO, SERVICE_CBO};
    assign required_authorization = classification_authorization_i || required_irrevocable
        || rows_q[request_slot_q].request.kind inside {SERVICE_STORE, SERVICE_AMO, SERVICE_CBO, SERVICE_FENCE};
    assign classified_wait = request_selected_q && rows_q[request_slot_q].classified
        && rows_q[request_slot_q].needs_authorization && !rows_q[request_slot_q].ticket.authorized;
    // Responses always drain, but only the retained full association can change a row.
    assign response_ready_o = rst_ni;

    always_comb begin
        completion_o = completion_q;
        completion_valid_o = rst_ni && response_selected_q;
        irreversible_pending_o = 1'b0;
        for (int slot = 0; slot < ROB_ENTRIES; slot++) begin
            if (rows_q[slot].ticket.allocated && rows_q[slot].ticket.irrevocable) irreversible_pending_o = 1'b1;
        end
        head_fault_safe_o = !rows_q[head_i.instruction.parent.index].ticket.irrevocable
            || (rows_q[head_i.instruction.parent.index].ticket.terminal_valid
                && !rows_q[head_i.instruction.parent.index].ticket.response_pending
                && !rows_q[head_i.instruction.parent.index].terminal_pending);
    end

    always_comb begin
        integer slot;
        logic [ROB_ENTRIES-1:0] assigned;
        rows_d = rows_q;
        request_ready_o = '0;
        assigned = '0;
        slot = 0;
        for (int source = 0; source < REQUESTERS; source++) begin
            slot = int'(request_i[source].owner.parent.index);
            if (rows_q[slot].ticket.allocated && rows_q[slot].ticket.reference.owner == request_i[source].owner
                && !rows_q[slot].ticket.operands_present && executable(request_i[source].owner) && !assigned[slot]) begin
                request_ready_o[source] = rst_ni;
                if (request_valid_i[source]) begin
                    assigned[slot] = 1'b1;
                    rows_d[slot].ticket.operands_present = 1'b1;
                    rows_d[slot].ticket.reference.kind = request_i[source].kind;
                    rows_d[slot].request = request_i[source];
                end
            end
        end
        if (authorization_valid_i && authorization_ready_o)
            rows_d[head_i.instruction.parent.index].ticket.authorized = 1'b1;
        if (probe_valid_o && classification_valid_i) begin
            rows_d[request_slot_q].classified = 1'b1;
            rows_d[request_slot_q].needs_authorization = required_authorization;
            rows_d[request_slot_q].irrevocable_on_accept = required_irrevocable;
            rows_d[request_slot_q].request.kind = classification_kind_i;
            rows_d[request_slot_q].ticket.reference.kind = classification_kind_i;
            rows_d[request_slot_q].authorization_notice = required_authorization
                && !banks_i[bank_of(int'(request_slot_q))][row_of(int'(request_slot_q))].required.ordered;
        end
        if (service_valid_o && service_ready_i) begin
            rows_d[request_slot_q].ticket.request_accepted = 1'b1;
            rows_d[request_slot_q].ticket.irrevocable = rows_q[request_slot_q].irrevocable_on_accept;
            rows_d[request_slot_q].ticket.response_pending = 1'b1;
        end
        slot = int'(response_reference_i.owner.parent.index);
        if (response_valid_i && response_ready_o && rows_q[slot].ticket.allocated
            && rows_q[slot].ticket.reference == response_reference_i
            && response_i.work == response_reference_i.owner && owner_live(response_i.work)
            && rows_q[slot].ticket.request_accepted && !rows_q[slot].ticket.terminal_valid) begin
            rows_d[slot].ticket.response_pending = 1'b0;
            rows_d[slot].ticket.terminal_valid = 1'b1;
            rows_d[slot].ticket.terminal_fault = response_i.fault;
            rows_d[slot].terminal = response_i;
            rows_d[slot].terminal_pending = 1'b1;
        end
        if (completion_valid_o && completion_ready_i) begin
            if (completion_notice_q) rows_d[response_slot_q].authorization_notice = 1'b0;
            if (completion_terminal_q) rows_d[response_slot_q].terminal_pending = 1'b0;
        end
        for (int index = 0; index < ROB_ENTRIES; index++) begin
            if (retired_i[index] || (cleanup_valid_i && rows_q[index].ticket.reference.owner.parent == cleanup_i.producer.parent
                && rows_q[index].ticket.reference.owner.instr_id == cleanup_i.producer.instr_id)) rows_d[index] = '0;
            if (rows_q[index].ticket.allocated && !owner_live(rows_q[index].ticket.reference.owner)
                && !rows_q[index].ticket.irrevocable) begin
                rows_d[index].authorization_notice = 1'b0;
                rows_d[index].terminal_pending = 1'b0;
            end
        end
        for (int lane = 0; lane < RENAME_WIDTH; lane++) begin
            if (lane < int'(admission_count_i)) begin
                rows_d[admission_i[lane].work.parent.index] = '0;
                rows_d[admission_i[lane].work.parent.index].ticket.allocated = 1'b1;
                rows_d[admission_i[lane].work.parent.index].ticket.reference.owner = admission_i[lane].work;
            end
        end
    end

    always_comb begin
        integer slot;
        choose_request = 1'b0;
        choose_response = 1'b0;
        request_choice = '0;
        response_choice = '0;
        slot = 0;
        for (int offset = 0; offset < ROB_ENTRIES; offset++) begin
            slot = (next_request_q + offset) % ROB_ENTRIES;
            if (!choose_request && !request_selected_q && rows_q[slot].ticket.allocated
                && rows_q[slot].ticket.operands_present && !rows_q[slot].ticket.request_accepted
                && executable(rows_q[slot].ticket.reference.owner)
                && (!rows_q[slot].classified || !rows_q[slot].needs_authorization || rows_q[slot].ticket.authorized)) begin
                choose_request = 1'b1;
                request_choice = rob_idx_t'(slot);
            end
            slot = (next_response_q + offset) % ROB_ENTRIES;
            if (!choose_response && !response_selected_q && rows_q[slot].ticket.allocated
                && (rows_q[slot].authorization_notice || rows_q[slot].terminal_pending)
                && owner_live(rows_q[slot].ticket.reference.owner)) begin
                choose_response = 1'b1;
                response_choice = rob_idx_t'(slot);
            end
        end
    end

    for (genvar index = 0; index < ROB_ENTRIES; index++) begin : g_rows
        always_ff @(posedge clk_i) begin
            if (!rst_ni) rows_q[index] <= '0;
            else rows_q[index] <= rows_d[index];
        end
    end
    always_ff @(posedge clk_i) begin
        if (!rst_ni) begin
            request_selected_q <= 1'b0;
            response_selected_q <= 1'b0;
            request_slot_q <= '0;
            response_slot_q <= '0;
            completion_q <= '0;
            completion_notice_q <= 1'b0;
            completion_terminal_q <= 1'b0;
            next_request_q <= 0;
            next_response_q <= 0;
            assert (!irreversible_pending_o) else $fatal(1, "CM reset with outstanding irreversible ticket");
        end else begin
            if (service_cancel_o || classified_wait || (service_valid_o && service_ready_i)) request_selected_q <= 1'b0;
            if (response_selected_q && (!response_live || (completion_valid_o && completion_ready_i))) response_selected_q <= 1'b0;
            if (choose_request) begin
                request_selected_q <= 1'b1;
                request_slot_q <= request_choice;
                next_request_q <= (int'(request_choice) + 1) % ROB_ENTRIES;
            end
            if (choose_response) begin
                response_selected_q <= 1'b1;
                response_slot_q <= response_choice;
                completion_q <= '0;
                completion_q.completion <= rows_q[response_choice].terminal_pending
                    ? rows_q[response_choice].terminal : '0;
                completion_q.completion.work <= rows_q[response_choice].ticket.reference.owner;
                completion_q.completion.authorization_needed <= rows_q[response_choice].authorization_notice;
                completion_notice_q <= rows_q[response_choice].authorization_notice;
                completion_terminal_q <= rows_q[response_choice].terminal_pending;
                next_response_q <= (int'(response_choice) + 1) % ROB_ENTRIES;
            end
            for (int index = 0; index < ROB_ENTRIES; index++) begin
                if (rows_q[index].ticket.allocated && rows_q[index].ticket.irrevocable) begin
                    assert (!(recovery_fire_i && killed(recovery_i, rows_q[index].ticket.reference.owner.instr_id)
                        && !rows_q[index].ticket.terminal_valid))
                        else $fatal(1, "CM recovery kills unresolved irreversible service");
                    if (retired_i[index]) assert (rows_q[index].ticket.terminal_valid && !rows_q[index].terminal_pending)
                        else $fatal(1, "CM retirement precedes irreversible terminal acceptance");
                end
            end
        end
    end

    /* verilator lint_off UNUSEDSIGNAL */
    logic unused_head;
    assign unused_head = ^{head_i, cleanup_i, admission_i};
    /* verilator lint_on UNUSEDSIGNAL */
endmodule

`default_nettype wire
