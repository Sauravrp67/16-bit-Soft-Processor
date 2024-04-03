`default_nettype none

module eisoc_rvc_decompress
    (input logic [15 : 0] instruction_i,
     output logic [31 : 0] canonical_o,
     output logic compressed_o, legal_o, hint_o);
    logic [4 : 0] rd, rs2, rp, dp;
    logic [11 : 0] imm;
    logic [20 : 0] jump;
    logic [12 : 0] branch;
    logic unused_low_bits;

    assign unused_low_bits = jump[0] ^ branch[0];
    assign rd = instruction_i[11 : 7];
    assign rs2 = instruction_i[6 : 2];
    assign rp = {2'b01, instruction_i[9 : 7]};
    assign dp = {2'b01, instruction_i[4 : 2]};

    function automatic logic [31 : 0] enc_i
        (input logic [6 : 0] op,
         input logic [4 : 0] d,
         input logic [2 : 0] f,
         input logic [4 : 0] s,
         input logic [11 : 0] v);
        return{v, s, f, d, op};
    endfunction

    function automatic logic [31 : 0] enc_r
        (input logic [6 : 0] op,
         input logic [4 : 0] d,
         input logic [2 : 0] f,
         input logic [4 : 0] s,
         input logic [4 : 0] t,
         input logic [6 : 0] fn);
        return{fn, t, s, f, d, op};
    endfunction

    function automatic logic [31 : 0] enc_s
        (input logic [6 : 0] op,
         input logic [2 : 0] f,
         input logic [4 : 0] s,
         input logic [4 : 0] t,
         input logic [11 : 0] v);
        return{v[11 : 5], t, s, f, v[4 : 0], op};
    endfunction

    always_comb begin
        canonical_o = '0;
        legal_o = 1'b1;
        hint_o = 1'b0;
        compressed_o = instruction_i[1 : 0] != 2'b11;
        imm = {{6{instruction_i[12]}}, instruction_i[12], instruction_i[6 : 2]};
        jump = {{9{instruction_i[12]}}, instruction_i[12],
                instruction_i[8],       instruction_i[10 : 9],
                instruction_i[6],       instruction_i[7],
                instruction_i[2],       instruction_i[11],
                instruction_i[5 : 3],   1'b0};
        branch = {{4{instruction_i[12]}},
                  instruction_i[12],
                  instruction_i[6 : 5],
                  instruction_i[2],
                  instruction_i[11 : 10],
                  instruction_i[4 : 3],
                  1'b0};
        case (instruction_i[1 : 0])
            2'b00:
                case (instruction_i[15 : 13])
                    3'd0: begin
                        imm = {2'b0,
                               instruction_i[10 : 7],
                               instruction_i[12 : 11],
                               instruction_i[5],
                               instruction_i[6],
                               2'b0};
                        legal_o = imm != 0;
                        canonical_o = enc_i(7'h13, dp, 3'd0, 5'd2, imm);
                    end
                    3'd1, 3'd2, 3'd3, 3'd5, 3'd6, 3'd7: begin
                        if (instruction_i[14 : 13] == 2'b10)
                            imm = {5'b0, instruction_i[5], instruction_i[12 : 10], instruction_i[6],
                                   2'b0};
                        else
                            imm = {4'b0, instruction_i[6 : 5], instruction_i[12 : 10], 3'b0};
                        if (!instruction_i[15])
                            canonical_o =
                                enc_i(instruction_i[14 : 13] == 2'b01 ? 7'h07 : 7'h03, dp,
                                      instruction_i[14 : 13] == 2'b10 ? 3'd2 : 3'd3, rp, imm);
                        else
                            canonical_o =
                                enc_s(instruction_i[14 : 13] == 2'b01 ? 7'h27 : 7'h23,
                                      instruction_i[14 : 13] == 2'b10 ? 3'd2 : 3'd3, rp, dp, imm);
                    end
                    default:
                        legal_o = 1'b0;
                endcase
            2'b01:
                case (instruction_i[15 : 13])
                    3'd0, 3'd1, 3'd2: begin
                        canonical_o = enc_i(instruction_i[15 : 13] == 3'd1 ? 7'h1b : 7'h13, rd,
                                            3'd0, instruction_i[15 : 13] == 3'd2 ? 5'd0 : rd, imm);
                        if (instruction_i[15 : 13] == 3'd1)
                            legal_o = rd != 0;
                        else
                            hint_o = rd == 0 || (instruction_i[15 : 13] == 3'd0 && imm == 0);
                    end
                    3'd3: begin
                        if (rd == 5'd2) begin
                            imm = {{2{instruction_i[12]}},
                                   instruction_i[12],
                                   instruction_i[4 : 3],
                                   instruction_i[5],
                                   instruction_i[2],
                                   instruction_i[6],
                                   4'b0};
                            canonical_o = enc_i(7'h13, rd, 3'd0, rd, imm);
                        end else begin
                            canonical_o = {{14{instruction_i[12]}},
                                           instruction_i[12],
                                           instruction_i[6 : 2],
                                           rd,
                                           7'h37};
                            hint_o = rd == 0;
                        end
                        legal_o = imm != 0;
                    end
                    3'd4:
                        case (instruction_i[11 : 10])
                            2'd0, 2'd1: begin
                                imm = {instruction_i[10] ? 6'b010000 : 6'b000000, instruction_i[12],
                                       instruction_i[6 : 2]};
                                canonical_o = enc_i(7'h13, rp, 3'd5, rp, imm);
                                hint_o = {instruction_i[12], instruction_i[6 : 2]} == 0;
                            end
                            2'd2:
                                canonical_o = enc_i(7'h13, rp, 3'd7, rp, imm);
                            2'd3: begin
                                if (instruction_i[12]) begin
                                    legal_o = !instruction_i[6];
                                    canonical_o = enc_r(7'h3b, rp, 3'd0, rp, dp,
                                                        instruction_i[5] ? 7'd0 : 7'd32);
                                end else
                                    case (instruction_i[6 : 5])
                                        2'd0:
                                            canonical_o = enc_r(7'h33, rp, 3'd0, rp, dp, 7'd32);
                                        2'd1:
                                            canonical_o = enc_r(7'h33, rp, 3'd4, rp, dp, 7'd0);
                                        2'd2:
                                            canonical_o = enc_r(7'h33, rp, 3'd6, rp, dp, 7'd0);
                                        2'd3:
                                            canonical_o = enc_r(7'h33, rp, 3'd7, rp, dp, 7'd0);
                                    endcase
                            end
                        endcase
                    3'd5:
                        canonical_o = {jump[20],      jump[10 : 1], jump[11],
                                       jump[19 : 12], 5'd0,         7'h6f};
                    3'd6, 3'd7:
                        canonical_o = {branch[12],        branch[10 : 5], 5'd0,       rp,   2'b0,
                                       instruction_i[13], branch[4 : 1],  branch[11], 7'h63};
                endcase
            2'b10:
                case (instruction_i[15 : 13])
                    3'd0: begin
                        imm = {6'b0, instruction_i[12], instruction_i[6 : 2]};
                        canonical_o = enc_i(7'h13, rd, 3'd1, rd, imm);
                        hint_o = rd == 0 || imm == 0;
                    end
                    3'd1, 3'd2, 3'd3: begin
                        if (instruction_i[15 : 13] == 3'd2)
                            imm = {4'b0, instruction_i[3 : 2], instruction_i[12],
                                   instruction_i[6 : 4], 2'b0};
                        else
                            imm = {3'b0, instruction_i[4 : 2], instruction_i[12],
                                   instruction_i[6 : 5], 3'b0};
                        legal_o = instruction_i[15 : 13] == 3'd1 || rd != 0;
                        canonical_o =
                            enc_i(instruction_i[15 : 13] == 3'd1 ? 7'h07 : 7'h03, rd,
                                  instruction_i[15 : 13] == 3'd2 ? 3'd2 : 3'd3, 5'd2, imm);
                    end
                    3'd4: begin
                        if (rs2 == 0) begin
                            if (instruction_i[12] && rd == 0)
                                canonical_o = 32'h00100073;
                            else begin
                                legal_o = rd != 0;
                                canonical_o =
                                    enc_i(7'h67, instruction_i[12] ? 5'd1 : 5'd0, 3'd0, rd, 12'd0);
                            end
                        end else begin
                            canonical_o =
                                enc_r(7'h33, rd, 3'd0, instruction_i[12] ? rd : 5'd0, rs2, 7'd0);
                            hint_o = rd == 0;
                        end
                    end
                    3'd5, 3'd6, 3'd7: begin
                        if (instruction_i[15 : 13] == 3'd6)
                            imm = {4'b0, instruction_i[8 : 7], instruction_i[12 : 9], 2'b0};
                        else
                            imm = {3'b0, instruction_i[9 : 7], instruction_i[12 : 10], 3'b0};
                        canonical_o =
                            enc_s(instruction_i[15 : 13] == 3'd5 ? 7'h27 : 7'h23,
                                  instruction_i[15 : 13] == 3'd6 ? 3'd2 : 3'd3, 5'd2, rs2, imm);
                    end
                    default:
                        legal_o = 1'b0;
                endcase
            default:
                legal_o = 1'b0;
        endcase
        hint_o = hint_o && legal_o;
    end
endmodule
`default_nettype wire
