`default_nettype none
package eisoc_backend_pkg;
    import eisoc_config_pkg::*;
    import eisoc_types_pkg::*;
    import eisoc_isa_pkg::*;
    localparam int SCALAR_CAPACITY = (INT_PRF_ENTRIES > FP_PRF_ENTRIES) ? INT_PRF_ENTRIES : FP_PRF_ENTRIES;
    localparam int PHYS_CAPACITY = (SCALAR_CAPACITY > VEC_PRF_ENTRIES) ? SCALAR_CAPACITY : VEC_PRF_ENTRIES;
    typedef logic[index_width(PHYS_CAPACITY)-1:0] phys_idx_t;
    typedef logic[index_width(ROB_ENTRIES)-1:0] rob_idx_t;
    typedef logic[index_width(BR_CHECKPOINTS)-1:0] checkpoint_idx_t;
    typedef struct packed { rob_idx_t index; generation_t generation; } rob_ref_t;
    typedef struct packed { checkpoint_idx_t index; generation_t generation; } checkpoint_ref_t;
    typedef struct packed { reg_class_e reg_class; phys_idx_t index; generation_t generation; } phys_ref_t;
    typedef struct packed { rob_ref_t parent; instr_id_t instr_id; } producer_ref_t;
    typedef struct packed {
        logic allocated;
        generation_t generation;
        logic producer_valid;
        producer_ref_t producer;
        logic ready;
    } phys_owner_t;
    /* verilator lint_off UNUSEDSIGNAL */
    function automatic logic scalar_class(reg_class_e c);
        return c == REG_INT || c == REG_FP;
    endfunction
    function automatic int scalar_bank(reg_class_e c);
        return c == REG_FP ? 1 : 0;
    endfunction
    function automatic int scalar_capacity(int b);
        return b == 0 ? INT_PRF_ENTRIES : FP_PRF_ENTRIES;
    endfunction
    function automatic logic legal_scalar(phys_ref_t p);
        return scalar_class(p.reg_class) && int'(p.index) < scalar_capacity(scalar_bank(p.reg_class));
    endfunction
    /* verilator lint_on UNUSEDSIGNAL */
endpackage
`default_nettype wire
