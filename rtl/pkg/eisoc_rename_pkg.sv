`default_nettype none
package eisoc_rename_pkg;
    import eisoc_config_pkg::*;
    import eisoc_types_pkg::*;
    import eisoc_isa_pkg::*;
    import eisoc_frontend_pkg::*;
    import eisoc_decode_pkg::*;
    import eisoc_opcode_pkg::*;
    import eisoc_backend_pkg::*;
    typedef struct packed { phys_idx_t index; generation_t generation; } scalar_map_entry_t;
    typedef scalar_map_entry_t [31:0] scalar_map_t;
    typedef scalar_map_t [1:0] scalar_maps_t;
    typedef phys_owner_t [1:0][SCALAR_CAPACITY-1:0] scalar_owners_t;
    typedef logic [1:0][SCALAR_CAPACITY-1:0] scalar_masks_t;
    typedef struct packed {
        logic valid;
        logic constant_zero;
        phys_ref_t physical;
        logic ready;
    } renamed_operand_t;
    typedef struct packed {
        logic valid;
        reg_class_e reg_class;
        arch_reg_idx_t arch_index;
        phys_ref_t new_mapping;
        phys_ref_t old_mapping;
    } mapping_change_t;
    typedef struct packed {
        decoded_instr_t decoded;
        rob_ref_t parent;
        renamed_operand_t [2:0] scalar_src;
        mapping_change_t scalar_mapping;
        logic checkpoint_valid;
        checkpoint_ref_t checkpoint;
    } renamed_instr_t;
    typedef renamed_instr_t rename_candidate_t;
    typedef renamed_instr_t [RENAME_WIDTH-1:0] renamed_bundle_t;
    typedef rob_ref_t [RENAME_WIDTH-1:0] proposed_parents_t;
    typedef logic[count_width(RENAME_WIDTH)-1:0] rename_count_t;
    typedef logic[count_width(COMMIT_WIDTH)-1:0] rename_retire_count_t;
    typedef struct packed { producer_ref_t producer; mapping_change_t mapping; } rename_retire_t;
    typedef rename_retire_t [COMMIT_WIDTH-1:0] rename_retire_bundle_t;
    typedef struct packed { phys_ref_t destination; producer_ref_t producer; logic work_live; } rename_result_event_t;
    typedef rename_result_event_t [RENAME_WIDTH-1:0] rename_results_t;
    typedef struct packed { rob_ref_t parent; instr_id_t instr_id; mapping_change_t mapping; } rename_undo_t;
    typedef struct packed {
        logic valid;
        generation_t generation;
        instr_id_t branch_instr_id;
        rob_ref_t branch_parent;
        scalar_maps_t snapshot;
        scalar_masks_t allocations;
    } rename_checkpoint_t;
    typedef rename_checkpoint_t [BR_CHECKPOINTS-1:0] rename_checkpoints_t;
    typedef struct packed { checkpoint_ref_t checkpoint; producer_ref_t producer; } checkpoint_release_t;
    typedef checkpoint_release_t [RENAME_WIDTH-1:0] checkpoint_releases_t;
    typedef enum logic [1:0] { RENAME_UNDO, RENAME_CHECKPOINT, RENAME_COMMITTED } rename_recovery_kind_e;
    typedef struct packed {
        recovery_t scope;
        rename_recovery_kind_e kind;
        checkpoint_release_t branch;
        logic authorized;
        logic retained_references_discharged;
    } rename_recovery_cmd_t;
    /* verilator lint_off UNUSEDSIGNAL */
    function automatic phys_ref_t physical(int b, scalar_map_entry_t m);
        return '{reg_class: (b == 0 ? REG_INT : REG_FP), index:m.index, generation:m.generation};
    endfunction
    function automatic scalar_map_entry_t map_entry(phys_ref_t p);
        return '{index:p.index, generation:p.generation};
    endfunction
    function automatic logic killed(recovery_t r, instr_id_t id);
        return recovery_kills_instr(r.scope,r.boundary_valid,r.boundary,r.boundary_inclusive,id,1'b0);
    endfunction
    function automatic logic executable(decoded_instr_t d);
        return d.disposition == DISP_EXEC && !d.exception.valid && !d.fetched.fault.valid;
    endfunction
    function automatic logic branch(decoded_instr_t d);
        case(d.opcode)
            OP_BEQ,OP_BNE,OP_BLT,OP_BLTU,OP_BGE,OP_BGEU,OP_JAL,OP_JALR: return executable(d);
            default: return 0;
        endcase
    endfunction
    function automatic logic writer(decoded_instr_t d);
        return executable(d) && d.dst.valid && scalar_class(d.dst.reg_class) &&
            !(d.dst.reg_class == REG_INT && d.dst.index == 0);
    endfunction
    function automatic logic owner_matches(scalar_owners_t owners, phys_ref_t p);
        if (!legal_scalar(p)) return 0;
        return owners[scalar_bank(p.reg_class)][p.index].allocated &&
            owners[scalar_bank(p.reg_class)][p.index].generation == p.generation;
    endfunction
    function automatic logic checkpoint_matches(rename_checkpoints_t cps, checkpoint_release_t r);
        if (int'(r.checkpoint.index) >= BR_CHECKPOINTS) return 0;
        return cps[r.checkpoint.index].valid && cps[r.checkpoint.index].generation == r.checkpoint.generation &&
            cps[r.checkpoint.index].branch_parent == r.producer.parent &&
            cps[r.checkpoint.index].branch_instr_id == r.producer.instr_id;
    endfunction
    /* verilator lint_on UNUSEDSIGNAL */
endpackage
`default_nettype wire
