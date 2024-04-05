`default_nettype none

module eisoc_instruction_decoder
    (input logic [31 : 0] instruction_i,
     output eisoc_decode_pkg::family_result_t result_o);

    import eisoc_decode_pkg::*;
    import eisoc_isa_pkg::*;

    family_result_t integer_result, memory_result, fp_result, vector_result, system_result;
    eisoc_integer_decode u_integer(instruction_i,
                                   integer_result);
    eisoc_memory_decode u_memory(instruction_i,
                                 memory_result);
    eisoc_fp_decode u_fp(instruction_i,
                         fp_result);
    eisoc_vector_decode u_vector(instruction_i,
                                 vector_result);
    eisoc_system_decode u_system(instruction_i,
                                 system_result);

    always_comb begin
        result_o = '0;
        case (instruction_i[6 : 0])
            7'h03, 7'h07, 7'h23, 7'h27, 7'h2f:
                result_o = memory_result;
            7'h43, 7'h47, 7'h4b, 7'h4f, 7'h53:
                result_o = fp_result;
            7'h57:
                result_o = vector_result;
            7'h0f, 7'h73:
                result_o = system_result;
            default:
                result_o = integer_result;
        endcase
        if (!result_o.matched) begin
            result_o.instruction = '0;
            result_o.instruction.disposition = DISP_EXCEPTION;
            result_o.instruction.exception.valid = 1'b1;
            result_o.instruction.exception.cause = 64'd2;
        end
    end
endmodule
`default_nettype wire
