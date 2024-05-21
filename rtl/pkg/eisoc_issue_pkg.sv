`default_nettype none
package eisoc_issue_pkg;
    import eisoc_config_pkg::*;
    import eisoc_types_pkg::*;
    import eisoc_isa_pkg::*;
    import eisoc_opcode_pkg::*;
    import eisoc_decode_pkg::*;
    import eisoc_backend_pkg::*;
    import eisoc_rename_pkg::*;
    import eisoc_rob_pkg::*;
    /* verilator lint_off UNUSEDPARAM */
    localparam int BRANCH_BASE=NUM_INT_ALUS;
    localparam int MUL_BASE=BRANCH_BASE+NUM_BRANCH_UNITS;
    localparam int DIV_BASE=MUL_BASE+NUM_INT_MUL;
    localparam int FP_BASE=DIV_BASE+NUM_INT_DIV;
    localparam int FPDIV_BASE=FP_BASE+NUM_FP_FMA;
    localparam int AGU_BASE=FPDIV_BASE+NUM_FP_DIV_SQRT;
    localparam int HEAD_BASE=AGU_BASE+NUM_AGUS;
    localparam int INPUT_RECORDS=HEAD_BASE+NUM_CSR_UNITS;
    localparam int SCALAR_IQ_SLOTS=INT_IQ_DEPTH+FP_IQ_DEPTH+MEM_IQ_DEPTH;
    /* verilator lint_on UNUSEDPARAM */
    typedef enum logic[1:0] {INPUT_FREE,INPUT_REQUEST,INPUT_VALUES} input_state_e;
    typedef struct packed { logic valid; work_ref_t work; renamed_instr_t instruction; } issue_entry_t;
    typedef struct packed {
        work_ref_t work;
        renamed_instr_t instruction;
        logic[2:0][63:0] values;
        logic[2:0] value_valid;
        logic[2:0][index_width(INT_PRF_READ_PORTS+FP_PRF_READ_PORTS)-1:0] read_port;
    } execution_input_t;
    typedef execution_input_t[INPUT_RECORDS-1:0] execution_inputs_t;
    typedef issue_entry_t[SCALAR_IQ_SLOTS-1:0] issue_entries_t;
    typedef input_state_e[INPUT_RECORDS-1:0] input_states_t;
    /* verilator lint_off UNUSEDSIGNAL */
    function automatic logic destination_compatible(decoded_instr_t d,int dest);
        // Ordered SYS work (including CBO with FU_LSU classification) stays in head service.
        if(d.exec_class==EXEC_SYS)return dest>=HEAD_BASE;
        case(d.fu_class)
            FU_ALU:return dest<BRANCH_BASE;
            FU_BRANCH:return dest>=BRANCH_BASE && dest<MUL_BASE;
            FU_MUL:return dest>=MUL_BASE && dest<DIV_BASE;
            FU_DIV:return dest>=DIV_BASE && dest<FP_BASE;
            FU_FP:begin
                if(d.opcode inside {OP_FDIV_S,OP_FDIV_D,OP_FSQRT_S,OP_FSQRT_D})
                    return dest>=FPDIV_BASE && dest<AGU_BASE;
                return dest>=FP_BASE && dest<FPDIV_BASE;
            end
            FU_LSU:return dest>=AGU_BASE && dest<HEAD_BASE;
            FU_CSR:return dest>=HEAD_BASE;
            default:return d.exec_class==EXEC_SYS && dest>=HEAD_BASE;
        endcase
    endfunction
    function automatic int queue_class(int slot);
        if(slot<INT_IQ_DEPTH)return 0;
        if(slot<INT_IQ_DEPTH+FP_IQ_DEPTH)return 1;
        return 2;
    endfunction
    /* verilator lint_on UNUSEDSIGNAL */
endpackage
`default_nettype wire
