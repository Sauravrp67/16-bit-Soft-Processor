`default_nettype none

module eisoc_int_mul
    import eisoc_types_pkg::*;
    import eisoc_opcode_pkg::*;
    import eisoc_rob_pkg::*;
    import eisoc_issue_pkg::*;
    import eisoc_execution_pkg::*;
(
    input  logic clk_i,
    input  logic rst_ni,

    input  logic input_valid_i,
    output logic input_ready_o,
    input  execution_input_t input_i,
    input  logic input_cancel_i,

    input  logic [3:0] cancel_i,
    output logic [3:0] occupied_o,
    output work_ref_t [3:0] owners_o,

    output logic result_valid_o,
    input  logic result_ready_i,
    output execution_result_t result_o
);

    logic [3:0] valid_q;
    logic ready0, ready1, ready2, ready3;
    execution_input_t input_q;
    execution_result_t partial_meta_q, sum_meta_q, result_q;
    opcode_e partial_opcode_q, sum_opcode_q;

    logic [3:0][63:0] partial_q;
    logic [63:0] a_q, b_q;
    logic sign_a_q, sign_b_q;
    logic [127:0] sum_q, carry_q;
    logic [127:0] compressor_sum, compressor_carry;
    logic [127:0] temporary_sum, temporary_carry;
    logic [5:0][127:0] terms;
    logic [127:0] full_product;
    execution_result_t selected;

    assign occupied_o = valid_q;
    assign owners_o[0] = input_q.work;
    assign owners_o[1] = partial_meta_q.completion.work;
    assign owners_o[2] = sum_meta_q.completion.work;
    assign owners_o[3] = result_q.completion.work;

    assign ready3 = !valid_q[3] || result_ready_i || cancel_i[3];
    assign ready2 = !valid_q[2] || ready3 || cancel_i[2];
    assign ready1 = !valid_q[1] || ready2 || cancel_i[1];
    assign ready0 = !valid_q[0] || ready1 || cancel_i[0];
    assign input_ready_o = rst_ni && ready0 && !input_cancel_i;
    // A recovery-edge report may drain; authoritative acceptance rejects killed work.
    // Cancellation clears this retained record at the edge without a ready/valid loop.
    assign result_valid_o = rst_ni && valid_q[3];
    assign result_o = result_q;

    always_comb begin
        terms[0] = {64'b0, partial_q[0]};
        terms[1] = {32'b0, partial_q[1], 32'b0};
        terms[2] = {32'b0, partial_q[2], 32'b0};
        terms[3] = {partial_q[3], 64'b0};
        terms[4] = sign_a_q ? -{b_q, 64'b0} : 128'b0;
        terms[5] = sign_b_q ? -{a_q, 64'b0} : 128'b0;
        compressor_sum = '0;
        compressor_carry = '0;
        temporary_sum = '0;
        temporary_carry = '0;

        for (int term = 0; term < 6; term++) begin
            temporary_sum = compressor_sum ^ compressor_carry ^ terms[term];
            temporary_carry = ((compressor_sum & compressor_carry)
                | (compressor_sum & terms[term]) | (compressor_carry & terms[term])) << 1;
            compressor_sum = temporary_sum;
            compressor_carry = temporary_carry;
        end

        full_product = sum_q + carry_q;
        selected = sum_meta_q;
        case (sum_opcode_q)
            OP_MULH, OP_MULHU, OP_MULHSU:
                selected.completion.result_value = full_product[127:64];
            OP_MULW:
                selected.completion.result_value = {{32{full_product[31]}}, full_product[31:0]};
            default:
                selected.completion.result_value = full_product[63:0];
        endcase
    end

    always_ff @(posedge clk_i) begin
        if (!rst_ni) begin
            valid_q <= '0;
            input_q <= '0;
            partial_meta_q <= '0;
            sum_meta_q <= '0;
            result_q <= '0;
            partial_opcode_q <= OP_INVALID;
            sum_opcode_q <= OP_INVALID;
            partial_q <= '0;
            a_q <= '0;
            b_q <= '0;
            sign_a_q <= 1'b0;
            sign_b_q <= 1'b0;
            sum_q <= '0;
            carry_q <= '0;
        end else begin
            if (ready0) begin
                valid_q[0] <= input_valid_i && !input_cancel_i;
                if (input_valid_i && !input_cancel_i) begin
                    input_q <= input_i;
                end
            end

            if (ready1) begin
                valid_q[1] <= valid_q[0] && !cancel_i[0];
                if (valid_q[0] && !cancel_i[0]) begin
                    partial_q[0] <= input_q.values[0][31:0] * input_q.values[1][31:0];
                    partial_q[1] <= input_q.values[0][31:0] * input_q.values[1][63:32];
                    partial_q[2] <= input_q.values[0][63:32] * input_q.values[1][31:0];
                    partial_q[3] <= input_q.values[0][63:32] * input_q.values[1][63:32];
                    a_q <= input_q.values[0];
                    b_q <= input_q.values[1];
                    sign_a_q <= input_q.values[0][63]
                        && input_q.instruction.decoded.opcode inside {OP_MULH, OP_MULHSU};
                    sign_b_q <= input_q.values[1][63]
                        && input_q.instruction.decoded.opcode == OP_MULH;
                    partial_opcode_q <= input_q.instruction.decoded.opcode;
                    partial_meta_q <= ordinary_result(input_q);
                end
            end

            if (ready2) begin
                valid_q[2] <= valid_q[1] && !cancel_i[1];
                if (valid_q[1] && !cancel_i[1]) begin
                    sum_q <= compressor_sum;
                    carry_q <= compressor_carry;
                    sum_meta_q <= partial_meta_q;
                    sum_opcode_q <= partial_opcode_q;
                end
            end

            if (ready3) begin
                valid_q[3] <= valid_q[2] && !cancel_i[2];
                if (valid_q[2] && !cancel_i[2]) begin
                    result_q <= selected;
                end
            end
        end
    end

endmodule

`default_nettype wire
