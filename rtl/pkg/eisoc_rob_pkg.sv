`default_nettype none
package eisoc_rob_pkg;
    import eisoc_config_pkg::*;
    import eisoc_types_pkg::*;
    import eisoc_isa_pkg::*;
    import eisoc_frontend_pkg::*;
    import eisoc_decode_pkg::*;
    import eisoc_backend_pkg::*;
    import eisoc_rename_pkg::*;
    localparam int ROB_BANKS=ROB_ALLOC_WIDTH;
    localparam int ROB_ROWS=ROB_ENTRIES/ROB_BANKS;
    typedef logic[count_width(ROB_ENTRIES)-1:0] rob_count_t;
    typedef generation_t work_id_t;
    typedef struct packed { rob_ref_t parent; instr_id_t instr_id; work_id_t work_id; generation_t attempt; } work_ref_t;
    typedef struct packed {
        logic execution, result, resolution, recovery, memory, validation, effects, ordered;
    } rob_obligations_t;
    typedef struct packed {
        logic recorded, selection_complete, state_complete;
        xlen_t cause, trap_value;
        logic trap_value_valid;
    } rob_fault_t;
    typedef struct packed {
        logic occupied,live;
        generation_t generation;
        renamed_instr_t instruction;
        rob_obligations_t required,satisfied;
        rob_fault_t fault;
        logic branch_resolved,recovery_discharged,authorization_issued;
        logic mapping_undo_consumed,ftq_release_consumed,cleanup_consumed;
        logic actual_taken;
        pc_t actual_target;
    } rob_entry_t;
    typedef rob_entry_t [ROB_BANKS-1:0][ROB_ROWS-1:0] rob_banks_t;
    typedef rob_entry_t [ROB_COMMIT_WIDTH-1:0] rob_head_bundle_t;
    typedef renamed_instr_t rob_alloc_t;
    typedef struct packed {
        work_ref_t work;
        logic execution_done,result_valid;
        phys_ref_t destination;
        xlen_t result_value;
        logic memory_complete,state_validation_complete,effect_valid,ordered_complete;
        logic authorization_needed;
        rob_fault_t fault;
    } rob_completion_t;
    typedef rob_completion_t [RENAME_WIDTH-1:0] rob_completions_t;
    typedef struct packed {
        work_ref_t work;
        logic actual_taken;
        pc_t actual_target,actual_next_pc;
        rob_fault_t fault;
    } rob_resolution_t;
    typedef struct packed { producer_ref_t producer; renamed_instr_t instruction; } rob_cleanup_t;
    typedef struct packed { rename_recovery_cmd_t rename_command; producer_ref_t boundary_owner; } backend_recovery_t;
    typedef enum logic [2:0] { BACKEND_IDLE,BACKEND_BULK,BACKEND_WALK,BACKEND_FINISH,BACKEND_RELEASE } backend_phase_e;
    /* verilator lint_off UNUSEDSIGNAL */
    function automatic int bank_of(int slot);return slot%ROB_BANKS;endfunction
    function automatic int row_of(int slot);return slot/ROB_BANKS;endfunction
    function automatic int wrap_slot(int slot);return (slot+ROB_ENTRIES)%ROB_ENTRIES;endfunction
    function automatic work_ref_t initial_work(renamed_instr_t i);
        return '{parent:i.parent,instr_id:i.decoded.fetched.instr_id,work_id:'0,attempt:'0};
    endfunction
    function automatic logic work_matches(rob_entry_t e,work_ref_t w);
        return e.occupied && e.live && e.generation==w.parent.generation &&
            e.instruction.parent==w.parent && e.instruction.decoded.fetched.instr_id==w.instr_id &&
            w.work_id==0 && w.attempt==0;
    endfunction
    function automatic logic complete(rob_entry_t e);
        return e.live && !e.fault.recorded && (e.satisfied&e.required)==e.required;
    endfunction
    /* verilator lint_on UNUSEDSIGNAL */
endpackage
`default_nettype wire
