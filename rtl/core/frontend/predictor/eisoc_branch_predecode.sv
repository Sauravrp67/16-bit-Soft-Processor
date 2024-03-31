`default_nettype none
module eisoc_branch_predecode
    (input eisoc_types_pkg::raw_instr_t raw_i,
     input eisoc_isa_pkg::instr_len_e length_i,
     input logic [3 : 0] raw_byte_valid_i,
     output eisoc_predictor_pkg::branch_predecode_t result_o);
    import eisoc_types_pkg::*;
    import eisoc_isa_pkg::*;
    import eisoc_frontend_pkg::*;
    import eisoc_decode_pkg::*;
    import eisoc_predictor_pkg::*;
    raw_instr_t expanded, canonical;
    logic compressed, legal, hint, available;
    eisoc_rvc_decompress u_rvc(raw_i[15 : 0],
                               expanded,
                               compressed,
                               legal,
                               hint);
    assign canonical = length_i == ILEN_16 ? expanded : raw_i;
    always_comb begin
        available =
            (length_i == ILEN_16 && raw_byte_valid_i[1 : 0] == 2'b11 && compressed && legal) ||
            (length_i == ILEN_32 && raw_byte_valid_i == 4'b1111 && raw_i[1 : 0] == 2'b11 &&
             raw_i[4 : 2] != 3'b111);
        result_o = '0;
        result_o.valid = available;
        result_o.length = length_i;
        result_o.rd = canonical[11 : 7];
        result_o.rs1 = canonical[19 : 15];
        if (available && !(length_i == ILEN_16 && hint)) begin
            case (canonical[6 : 0])
                7'h63:
                    if (canonical[14 : 12] inside {3'd0, 3'd1, 3'd4, 3'd5, 3'd6, 3'd7}) begin
                        result_o.cf_type = CF_CONDITIONAL;
                        result_o.immediate = {{51{canonical[31]}}, canonical[31],     canonical[7],
                                              canonical[30 : 25],  canonical[11 : 8], 1'b0};
                    end
                7'h6f: begin
                    result_o.cf_type = CF_DIRECT_JUMP;
                    result_o.immediate = {{43{canonical[31]}}, canonical[31],
                                          canonical[19 : 12],  canonical[20],
                                          canonical[30 : 21],  1'b0};
                end
                7'h67:
                    if (canonical[14 : 12] == 0) begin
                        result_o.cf_type = CF_INDIRECT_JUMP;
                        result_o.immediate = {{52{canonical[31]}}, canonical[31 : 20]};
                    end
                default:
                    ;
            endcase
            result_o.ras_action = classify_ras(result_o.cf_type, result_o.rd, result_o.rs1);
        end
    end
endmodule
`default_nettype wire
