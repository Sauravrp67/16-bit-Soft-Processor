`default_nettype none

package eisoc_frontend_pkg;

    import eisoc_config_pkg::*;
    import eisoc_types_pkg::*;
    import eisoc_isa_pkg::*;

    typedef struct packed {
        ftq_idx_t index;
        generation_t generation;
    } ftq_ref_t;

    typedef enum logic [1 : 0] {
        CF_NONE = 2'd0,
        CF_CONDITIONAL = 2'd1,
        CF_DIRECT_JUMP = 2'd2,
        CF_INDIRECT_JUMP = 2'd3
    } control_flow_e;

    typedef enum logic [1 : 0] {
        RAS_NONE = 2'd0,
        RAS_PUSH = 2'd1,
        RAS_POP = 2'd2,
        RAS_POP_PUSH = 2'd3
    } ras_action_e;

    typedef enum logic [1 : 0] {
        TARGET_NONE = 2'd0,
        TARGET_DIRECT = 2'd1,
        TARGET_BTB = 2'd2,
        TARGET_RAS = 2'd3
    } target_source_e;

    typedef struct packed {
        logic valid;
        control_flow_e cf_type;
        logic direction_valid;
        logic predicted_taken;
        logic target_valid;
        pc_t predicted_target;
        target_source_e target_source;
        logic indirect_wait;
        logic resolution_required;
        ras_action_e ras_action;
    } prediction_t;

    typedef struct packed {
        logic valid;
        xlen_t cause;
        logic fault_addr_valid;
        pc_t fault_addr;
    } fetch_fault_t;

    typedef struct packed {
        instr_id_t instr_id;
        stream_id_t stream_id;
        pc_t pc;
        raw_instr_t raw;
        logic [3 : 0] raw_byte_valid;
        instr_len_e length;
        ftq_ref_t ftq_ref;
        prediction_t prediction;
        fetch_fault_t fault;
    } fetched_instr_t;

    typedef logic[count_width(DECODE_WIDTH) - 1 : 0] prefix_count_t;
    typedef fetched_instr_t[DECODE_WIDTH - 1 : 0] fetched_bundle_t;

    function automatic logic prefix_counts_valid
        (input prefix_count_t offered,
         input prefix_count_t accepted);
        return int'(offered) <= DECODE_WIDTH && accepted <= offered;
    endfunction

    typedef enum logic [2 : 0] {
        REC_BRANCH = 3'd0,
        REC_REPLAY = 3'd1,
        REC_EXCEPTION = 3'd2,
        REC_DECODE_CORRECTION = 3'd3,
        REC_SYNCHRONIZATION = 3'd4,
        REC_INTERRUPT = 3'd5,
        REC_RETURN = 3'd6
    } recovery_cause_e;

    typedef enum logic { REC_FRONTEND_ONLY = 1'b0, REC_ARCHITECTURAL = 1'b1 } recovery_scope_e;

    typedef struct packed {
        recovery_cause_e cause;
        recovery_scope_e scope;
        logic boundary_valid; // 0: all instruction owners in the selected scope.
        instr_id_t boundary;
        logic boundary_inclusive;
        logic redirect_valid;
        pc_t redirect_pc;
    } recovery_t;

    // Instruction-age predicate only. Request/carry owners without instruction IDs

    // require their own explicit cancellation ledger. Stream equality is not age.

    function automatic logic recovery_kills_instr
        (input recovery_scope_e scope,
         input logic boundary_valid,
         input instr_id_t boundary,
         input logic boundary_inclusive,
         input instr_id_t identity,
         input logic owner_is_frontend);
        if (scope == REC_FRONTEND_ONLY && !owner_is_frontend)
            return 1'b0;
        return !boundary_valid || identity > boundary ||
            (boundary_inclusive && identity == boundary);
    endfunction
endpackage
`default_nettype wire
