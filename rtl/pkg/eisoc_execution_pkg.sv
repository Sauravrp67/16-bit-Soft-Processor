`default_nettype none

package eisoc_execution_pkg;

    import eisoc_config_pkg::*;
    import eisoc_types_pkg::*;
    import eisoc_isa_pkg::*;
    import eisoc_opcode_pkg::*;
    import eisoc_frontend_pkg::*;
    import eisoc_decode_pkg::*;
    import eisoc_backend_pkg::*;
    import eisoc_rename_pkg::*;
    import eisoc_rob_pkg::*;
    import eisoc_issue_pkg::*;

    typedef struct packed {
        logic valid;
        work_ref_t owner;
        logic fault;
        logic recovery_valid;
        recovery_t recovery;
    } execution_cancel_t;

    typedef execution_cancel_t [INPUT_RECORDS-1:0] execution_cancels_t;

    typedef struct packed {
        work_ref_t owner;
        logic valid;
        state_dep_t requested;
        state_dep_t satisfied;
        logic fp_permission_valid;
        logic fp_enabled;
        logic effective_rm_valid;
        logic [2:0] effective_rm;
        logic protection_valid;
        logic vector_valid;
        work_ref_t vector_reference;
        rob_fault_t fault;
    } execution_context_t;

    typedef execution_context_t [ROB_ENTRIES-1:0] execution_contexts_t;

    typedef enum logic [2:0] {
        EFFECT_FLAGS,
        EFFECT_FS_DIRTY,
        EFFECT_VS_DIRTY,
        EFFECT_CSR,
        EFFECT_NEXT_PC,
        EFFECT_SYSTEM
    } effect_group_e;

    localparam int EFFECT_GROUPS = 6;
    typedef logic [EFFECT_GROUPS-1:0] effect_mask_t;

    typedef enum logic [1:0] {
        NEXT_SEQUENTIAL,
        NEXT_BRANCH,
        NEXT_RETURN
    } next_pc_kind_e;

    typedef enum logic [2:0] {
        SYSTEM_NONE,
        SYSTEM_MRET,
        SYSTEM_PMP_SYNC,
        SYSTEM_FENCE,
        SYSTEM_FENCE_I,
        SYSTEM_CBO
    } system_effect_kind_e;

    typedef struct packed {
        logic valid;
        logic [11:0] address;
        logic [1:0] operation;
        logic read_intent;
        logic write_intent;
        xlen_t sampled_old;
        xlen_t source;
        xlen_t writable_mask;
        xlen_t prepared_value;
        logic permission_ok;
        logic warl_applied;
    } prepared_csr_t;

    typedef enum logic [3:0] {
        SERVICE_LOAD,
        SERVICE_STORE,
        SERVICE_MMIO_READ,
        SERVICE_MMIO_WRITE,
        SERVICE_AMO,
        SERVICE_CBO,
        SERVICE_FENCE,
        SERVICE_FENCE_I,
        SERVICE_CSR_PREPARE,
        SERVICE_MRET_PREPARE
    } service_kind_e;

    typedef struct packed {
        work_ref_t owner;
        service_kind_e kind;
        logic subindex;
    } service_ref_t;

    typedef struct packed {
        logic valid;
        system_effect_kind_e kind;
        xlen_t status_mask;
        xlen_t status_value;
        logic clear_lr;
        pc_t synchronization_target;
        logic ticket_valid;
        service_ref_t ticket;
    } prepared_system_t;

    typedef struct packed {
        effect_mask_t present;
        logic [4:0] fflags;
        logic fs_dirty;
        logic vs_dirty;
        prepared_csr_t csr;
        pc_t next_pc;
        next_pc_kind_e next_pc_kind;
        prepared_system_t system_effect;
    } parent_effect_payload_t;

    typedef parent_effect_payload_t [COMMIT_WIDTH-1:0] retirement_effects_t;

    typedef struct packed {
        logic allocated;
        work_ref_t owner;
        effect_mask_t required;
        effect_mask_t published;
        logic cleanup_consumed;
        parent_effect_payload_t payload;
    } parent_effect_t;

    typedef parent_effect_t [ROB_ENTRIES-1:0] parent_effects_t;

    typedef struct packed {
        rob_completion_t completion;
        parent_effect_payload_t effects;
    } execution_result_t;

    typedef execution_result_t [INPUT_RECORDS-1:0] execution_results_t;
    typedef execution_result_t [RENAME_WIDTH-1:0] execution_completions_t;

    typedef struct packed {
        work_ref_t owner;
        service_kind_e kind;
        logic authorized;
        recovery_t allowed_scope;
        mem_ctrl_t memory;
        ordering_ctrl_t ordering;
        opcode_e opcode;
        xlen_t address;
        xlen_t store_value;
        logic [7:0] byte_enable;
        phys_ref_t destination;
        logic destination_valid;
        logic fp_load;
    } memory_request_t;

    typedef struct packed {
        logic allocated;
        service_ref_t reference;
        logic authorized;
        logic operands_present;
        logic request_accepted;
        logic irrevocable;
        logic response_pending;
        logic terminal_valid;
        rob_fault_t terminal_fault;
    } service_ticket_t;

    typedef enum logic [3:0] {
        EVENT_BRANCH_REPAIR,
        EVENT_REPLAY,
        EVENT_TRAP,
        EVENT_INTERRUPT,
        EVENT_RETURN,
        EVENT_FENCE_I,
        EVENT_PMP_SYNC,
        EVENT_FRONTEND_ONLY
    } architectural_event_kind_e;

    typedef struct packed {
        architectural_event_kind_e kind;
        logic owner_valid;
        work_ref_t owner;
        pc_t frontier;
        backend_recovery_t recovery;
        xlen_t cause;
        logic trap_value_valid;
        xlen_t trap_value;
        pc_t mepc;
        pc_t target;
        xlen_t status_mask;
        xlen_t status_value;
        logic requires_f0;
        logic requires_f1;
    } architectural_event_t;

    /* verilator lint_off UNUSEDSIGNAL */
    function automatic logic execution_live(
        work_ref_t owner,
        rob_banks_t banks,
        logic recovery_fire,
        recovery_t recovery,
        logic [RENAME_WIDTH-1:0] applied,
        rob_completions_t contributions
    );
        rob_entry_t entry;
        logic permitted;

        entry = banks[bank_of(int'(owner.parent.index))][row_of(int'(owner.parent.index))];
        permitted = work_matches(entry, owner) && !entry.fault.recorded
            && !(recovery_fire && killed(recovery, owner.instr_id));

        for (int lane = 0; lane < RENAME_WIDTH; lane++) begin
            if (applied[lane] && contributions[lane].work == owner
                && contributions[lane].fault.recorded) begin
                permitted = 1'b0;
            end
        end

        return permitted;
    endfunction

    function automatic execution_result_t ordinary_result(execution_input_t request);
        execution_result_t result;

        result = '0;
        result.completion.work = request.work;
        result.completion.execution_done = 1'b1;
        result.completion.result_valid = request.instruction.scalar_mapping.valid;
        result.completion.destination = request.instruction.scalar_mapping.new_mapping;

        return result;
    endfunction
    /* verilator lint_on UNUSEDSIGNAL */

endpackage

`default_nettype wire
