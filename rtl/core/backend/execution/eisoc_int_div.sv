`default_nettype none

module eisoc_int_div
    import eisoc_types_pkg::*;
    import eisoc_opcode_pkg::*;
    import eisoc_issue_pkg::*;
    import eisoc_execution_pkg::*;
(
    input  logic clk_i,
    input  logic rst_ni,

    input  logic input_valid_i,
    output logic input_ready_o,
    input  execution_input_t input_i,
    input  logic input_cancel_i,
    input  logic cancel_i,

    output logic occupied_o,
    output execution_input_t owner_o,
    output logic result_valid_o,
    input  logic result_ready_i,
    output execution_result_t result_o
);

    typedef enum logic [2:0] {
        DIV_IDLE,
        DIV_PREPARE,
        DIV_ITERATE,
        DIV_FINISH,
        DIV_RESULT
    } state_e;

    state_e state_q;
    execution_input_t request_q;
    execution_result_t result_q;

    logic [63:0] divisor_q, quotient_q;
    logic [64:0] remainder_q;
    logic [6:0] remaining_q;
    logic negative_quotient_q, negative_remainder_q;
    logic word_q, select_remainder_q;
    logic special_q;
    logic [63:0] special_value_q;

    logic signed_op, word_op;
    logic sign_a, sign_b;
    logic [63:0] a, b, magnitude_a, magnitude_b;
    logic [64:0] trial, next_remainder;
    logic quotient_bit;
    logic [63:0] corrected, formatted;

    assign input_ready_o = rst_ni && state_q == DIV_IDLE && !input_cancel_i;
    assign occupied_o = state_q != DIV_IDLE;
    assign owner_o = request_q;
    // A recovery-edge report may drain; authoritative acceptance rejects killed work.
    // Cancellation clears this retained record at the edge without a ready/valid loop.
    assign result_valid_o = rst_ni && state_q == DIV_RESULT;
    assign result_o = result_q;

    always_comb begin
        signed_op = request_q.instruction.decoded.opcode
            inside {OP_DIV, OP_REM, OP_DIVW, OP_REMW};
        word_op = request_q.instruction.decoded.int_ctrl.word_op;
        a = word_op ? {32'b0, request_q.values[0][31:0]} : request_q.values[0];
        b = word_op ? {32'b0, request_q.values[1][31:0]} : request_q.values[1];
        sign_a = signed_op && (word_op ? a[31] : a[63]);
        sign_b = signed_op && (word_op ? b[31] : b[63]);
        magnitude_a = sign_a ? -a : a;
        magnitude_b = sign_b ? -b : b;

        if (word_op) begin
            magnitude_a[63:32] = '0;
            magnitude_b[63:32] = '0;
        end

        trial = {remainder_q[63:0], quotient_q[63]};
        quotient_bit = trial >= {1'b0, divisor_q};
        next_remainder = quotient_bit ? trial - {1'b0, divisor_q} : trial;
        corrected = select_remainder_q ? remainder_q[63:0] : quotient_q;

        if ((select_remainder_q && negative_remainder_q)
            || (!select_remainder_q && negative_quotient_q)) begin
            corrected = -corrected;
        end
        if (special_q) begin
            corrected = special_value_q;
        end

        formatted = word_q ? {{32{corrected[31]}}, corrected[31:0]} : corrected;
    end

    always_ff @(posedge clk_i) begin
        if (!rst_ni) begin
            state_q <= DIV_IDLE;
            request_q <= '0;
            result_q <= '0;
            divisor_q <= '0;
            quotient_q <= '0;
            remainder_q <= '0;
            remaining_q <= '0;
            negative_quotient_q <= 1'b0;
            negative_remainder_q <= 1'b0;
            word_q <= 1'b0;
            select_remainder_q <= 1'b0;
            special_q <= 1'b0;
            special_value_q <= '0;
        end else if (cancel_i && state_q != DIV_IDLE) begin
            state_q <= DIV_IDLE;
        end else begin
            case (state_q)
                DIV_IDLE: begin
                    if (input_valid_i && input_ready_o) begin
                        request_q <= input_i;
                        state_q <= DIV_PREPARE;
                    end
                end
                DIV_PREPARE: begin
                    divisor_q <= magnitude_b;
                    quotient_q <= word_op ? {magnitude_a[31:0], 32'b0} : magnitude_a;
                    remainder_q <= '0;
                    remaining_q <= word_op ? 7'd32 : 7'd64;
                    word_q <= word_op;
                    negative_quotient_q <= sign_a ^ sign_b;
                    negative_remainder_q <= sign_a;
                    select_remainder_q <= request_q.instruction.decoded.opcode
                        inside {OP_REM, OP_REMU, OP_REMW, OP_REMUW};
                    special_q <= b == 0;
                    special_value_q <= request_q.instruction.decoded.opcode
                        inside {OP_REM, OP_REMU, OP_REMW, OP_REMUW} ? a : 64'hffffffffffffffff;
                    state_q <= b == 0 ? DIV_FINISH : DIV_ITERATE;
                end
                DIV_ITERATE: begin
                    // synthesis translate_off
                    assert (remainder_q < {1'b0, divisor_q})
                        else $fatal(1, "EX divide remainder invariant");
                    // synthesis translate_on
                    remainder_q <= next_remainder;
                    quotient_q <= {quotient_q[62:0], quotient_bit};
                    remaining_q <= remaining_q - 1'b1;
                    if (remaining_q == 1) begin
                        state_q <= DIV_FINISH;
                    end
                end
                DIV_FINISH: begin
                    result_q <= ordinary_result(request_q);
                    result_q.completion.result_value <= formatted;
                    state_q <= DIV_RESULT;
                end
                DIV_RESULT: begin
                    if (result_ready_i) begin
                        state_q <= DIV_IDLE;
                    end
                end
                default: state_q <= DIV_IDLE;
            endcase
        end
    end

endmodule

`default_nettype wire
