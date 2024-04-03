`default_nettype none

module eisoc_imm_gen
    (input logic [31 : 0] instruction_i,
     input eisoc_decode_pkg::imm_kind_e kind_i,
     output eisoc_types_pkg::xlen_t immediate_o);

    import eisoc_types_pkg::*;
    import eisoc_decode_pkg::*;

    logic unused_opcode;

    assign unused_opcode = ^instruction_i[6 : 0];

    always_comb begin
        immediate_o = '0;
        case (kind_i)
            IMM_I:
                immediate_o = {{52{instruction_i[31]}}, instruction_i[31 : 20]};
            IMM_S:
                immediate_o = {
                    {52{instruction_i[31]}}, instruction_i[31 : 25], instruction_i[11 : 7]};
            IMM_B:
                immediate_o = {{51{instruction_i[31]}}, instruction_i[31],     instruction_i[7],
                               instruction_i[30 : 25],  instruction_i[11 : 8], 1'b0};
            IMM_U:
                immediate_o = {{32{instruction_i[31]}}, instruction_i[31 : 12], 12'b0};
            IMM_J:
                immediate_o = {{43{instruction_i[31]}}, instruction_i[31],
                               instruction_i[19 : 12],  instruction_i[20],
                               instruction_i[30 : 21],  1'b0};
            IMM_SHAMT:
                immediate_o = instruction_i[3] ? {59'b0, instruction_i[24 : 20]}
                                               : {58'b0, instruction_i[25 : 20]};
            IMM_CSR_UIMM, IMM_UIMM5:
                immediate_o = {59'b0, instruction_i[19 : 15]};
            IMM_VI_SIGNED:
                immediate_o = {{59{instruction_i[19]}}, instruction_i[19 : 15]};
            IMM_VTYPE:
                immediate_o = instruction_i[31] ? {54'b0, instruction_i[29 : 20]}
                                                : {53'b0, instruction_i[30 : 20]};
            default:
                immediate_o = '0;
        endcase
    end
endmodule
`default_nettype wire
