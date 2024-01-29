`default_nettype none

package eisoc_isa_pkg;

    import eisoc_types_pkg::*;

    typedef enum logic [1 : 0] {
        REG_NONE = 2'b00,
        REG_INT = 2'b01,
        REG_FP = 2'b10,
        REG_VEC = 2'b11
    } reg_class_e;

    typedef struct packed {
        logic valid;
        reg_class_e reg_class;
        arch_reg_idx_t index;
    } arch_operand_t;

    typedef enum logic [1 : 0] {
        ILEN_UNKNOWN = 2'b00,
        ILEN_16 = 2'b01,
        ILEN_32 = 2'b10,
        ILEN_UNSUPPORTED = 2'b11
    } instr_len_e;

    function automatic logic instr_length_supported
        (input instr_len_e length);
        return length == ILEN_16 || length == ILEN_32;
    endfunction

    // Zero is an explicit unavailable length, never an instruction advancement.

    // Callers must test instr_length_supported before advancing a PC.

    function automatic logic [2 : 0] instr_length_bytes
        (input instr_len_e length);
        case (length)
            ILEN_16:
                return 3'd2;
            ILEN_32:
                return 3'd4;
            default:
                return 3'd0;
        endcase
    endfunction

    typedef enum logic [1 : 0] {
        DISP_INVALID = 2'b00,
        DISP_EXEC = 2'b01,
        DISP_HINT = 2'b10,
        DISP_EXCEPTION = 2'b11
    } instr_disposition_e;

    typedef enum logic [2 : 0] {
        EXEC_NONE = 3'd0,
        EXEC_INT = 3'd1,
        EXEC_FP = 3'd2,
        EXEC_MEM = 3'd3,
        EXEC_VEC = 3'd4,
        EXEC_SYS = 3'd5
    } exec_class_e;

    // Complete operation IDs and decoded records are L4.01 work.
endpackage
`default_nettype wire
