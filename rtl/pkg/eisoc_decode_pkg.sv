`default_nettype none

package eisoc_decode_pkg;

    import eisoc_config_pkg::*;
    import eisoc_types_pkg::*;
    import eisoc_isa_pkg::*;
    import eisoc_frontend_pkg::*;
    import eisoc_opcode_pkg::*;

    typedef enum logic [3 : 0] {
        FU_NONE,
        FU_ALU,
        FU_MUL,
        FU_DIV,
        FU_BRANCH,
        FU_LSU,
        FU_FP,
        FU_VECTOR,
        FU_CSR
    } fu_class_e;

    typedef enum logic [3 : 0] {
        IMM_NONE,
        IMM_I,
        IMM_S,
        IMM_B,
        IMM_U,
        IMM_J,
        IMM_SHAMT,
        IMM_CSR_UIMM,
        IMM_VI_SIGNED,
        IMM_UIMM5,
        IMM_VTYPE
    } imm_kind_e;

    typedef struct packed {
        logic word_op;
        logic unsigned_op;
    } int_ctrl_t;
    typedef struct packed {
        logic load;
        logic store;
        logic atomic;
        logic lr;
        logic sc;
        logic [2 : 0] size_log2;
        logic sign_extend;
        logic aq;
        logic rl;
        logic [4 : 0] atomic_op;
    } mem_ctrl_t;

    typedef struct packed {
        logic [1 : 0] format;
        logic [1 : 0] source_format;
        logic [2 : 0] rounding_mode;
        logic uses_rounding;
        logic writes_fflags;
        logic [1 : 0] integer_format;
    } fp_ctrl_t;

    typedef enum logic [3 : 0] {
        VFORM_NONE,
        VFORM_VV,
        VFORM_VX,
        VFORM_VI,
        VFORM_VF,
        VFORM_MASK,
        VFORM_SCALAR,
        VFORM_CONFIG,
        VFORM_MEMORY
    } vec_form_e;

    typedef enum logic [1 : 0] {
        VMASK_NONE,
        VMASK_PREDICATE,
        VMASK_EXPLICIT,
        VMASK_CARRY
    } vec_mask_e;

    typedef struct packed {
        logic valid;
        vec_form_e form;
        vec_mask_e mask_kind;
        logic vm;
        logic widening;
        logic narrowing;
        // vs2 is double-width; reduction seeds and accumulators have separate roles.
        logic wide_source;
        logic [2 : 0] extension_factor; // log2(result/source width), zero if unused.
        logic symbolic_group;
        logic explicit_mask_operands;
        logic mask_result;
        logic reduction;
        logic accumulator;
        logic preserve_old;
        logic scalar_result;
        logic [1 : 0] memory_mode;
        logic [2 : 0] nf;
        logic [2 : 0] eew;
        logic eew_is_index;
        logic fault_only_first;
        logic whole_register;
        logic mask_transfer;
        logic [3 : 0] register_count;
        logic configuration;
        logic config_immediate_avl;
        logic config_register;
        logic [10 : 0] vtype_immediate;
        logic [4 : 0] avl_immediate;
        logic [5 : 0] funct6;
        logic [2 : 0] funct3;
        logic [4 : 0] suboperation;
    } vec_ctrl_t;

    typedef struct packed {
        logic valid;
        logic [11 : 0] address;
        logic [1 : 0] operation;
        logic read_intent;
        logic write_intent;
        logic immediate;
    } csr_ctrl_t;

    typedef struct packed {
        logic serialize;
        logic fence;
        logic fence_i;
        logic cache_management;
        logic authorization;
        logic [3 : 0] predecessor;
        logic [3 : 0] successor;
        logic [3 : 0] fence_mode;
    } ordering_ctrl_t;

    typedef struct packed {
        logic fs;
        logic vs;
        logic frm;
        logic fflags;
        logic vxrm;
        logic vxsat;
        logic vtype;
        logic vl;
        logic vstart;
        logic vector_group;
        logic csr_permissions;
        logic ordered_csr;
        logic privilege;
    } state_dep_t;

    typedef struct packed {
        logic valid;
        xlen_t cause;
        logic raw_valid;
        raw_instr_t raw;
        logic fault_addr_valid;
        pc_t fault_addr;
    } decode_exception_t;

    typedef struct packed {
        fetched_instr_t fetched;
        opcode_e opcode;
        instr_disposition_e disposition;
        exec_class_e exec_class;
        fu_class_e fu_class;
        arch_operand_t [2 : 0] src;
        arch_operand_t dst;
        arch_operand_t mask_src;
        arch_operand_t old_dst;
        xlen_t immediate;
        imm_kind_e immediate_kind;
        int_ctrl_t int_ctrl;
        mem_ctrl_t mem_ctrl;
        fp_ctrl_t fp_ctrl;
        vec_ctrl_t vec_ctrl;
        csr_ctrl_t csr_ctrl;
        ordering_ctrl_t ordering;
        state_dep_t state_dependencies;
        decode_exception_t exception;
    } decoded_instr_t;

    typedef struct packed {
        logic matched;
        decoded_instr_t instruction;
    } family_result_t;
    typedef decoded_instr_t[RENAME_WIDTH - 1 : 0] decoded_bundle_t;
    typedef decoded_instr_t[DECODE_WIDTH - 1 : 0] decode_input_bundle_t;
    typedef logic[count_width(RENAME_WIDTH) - 1 : 0] decode_out_count_t;
    typedef struct packed {
        instr_id_t instr_id;
        stream_id_t stream_id;
        pc_t pc;
        ftq_ref_t ftq_ref;
        control_flow_e authoritative_cf;
        ras_action_e authoritative_ras;
        logic exception_only;
        logic cancel_indirect_wait;
        logic rebuild_ras;
        logic restart_valid;
        pc_t restart_pc;
        logic require_backend_resolution;
    } decode_correction_t;

    // New L4 implementation default, not a frozen architectural parameter.
    localparam int unsigned DECODE_BUFFER_ENTRIES = 2 * DECODE_WIDTH;

    typedef logic[count_width(DECODE_BUFFER_ENTRIES) - 1 : 0] decode_cancel_count_t;
    typedef fetched_instr_t[DECODE_BUFFER_ENTRIES - 1 : 0] decode_cancel_bundle_t;

    function automatic arch_operand_t operand
        (input reg_class_e cls,
         input logic [4 : 0] idx);
        return'{valid: 1'b1, reg_class: cls, index: idx};
    endfunction

    function automatic ras_action_e classify_ras
        (input control_flow_e cf,
         input logic [4 : 0] rd, rs1);
        logic d, s;
        d = (rd == 5'd1 || rd == 5'd5);
        s = (rs1 == 5'd1 || rs1 == 5'd5);
        if (cf == CF_DIRECT_JUMP)
            return d ? RAS_PUSH : RAS_NONE;
        if (cf != CF_INDIRECT_JUMP)
            return RAS_NONE;
        if (d && s && rd != rs1)
            return RAS_POP_PUSH;
        if (d)
            return RAS_PUSH;
        return s ? RAS_POP : RAS_NONE;
    endfunction
endpackage
`default_nettype wire
