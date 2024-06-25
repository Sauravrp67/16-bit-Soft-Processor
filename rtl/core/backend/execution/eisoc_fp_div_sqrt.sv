`default_nettype none

module eisoc_fp_div_sqrt
    import eisoc_types_pkg::*;
    import eisoc_opcode_pkg::*;
    import eisoc_issue_pkg::*;
    import eisoc_execution_pkg::*;
    import eisoc_fp_arithmetic_pkg::*;
    import eisoc_fp_pipeline_pkg::*;
(
    input  logic clk_i,
    input  logic rst_ni,

    input  logic input_valid_i,
    output logic input_ready_o,
    input  execution_input_t input_i,
    input  execution_context_t context_i,
    input  logic input_cancel_i,
    input  logic cancel_i,

    output logic occupied_o,
    output execution_input_t owner_o,
    output logic result_valid_o,
    input  logic result_ready_i,
    output execution_result_t result_o
);

    localparam int MAX_ARITHMETIC_LATENCY = eisoc_config_pkg::FP_DIV_SQRT_LATENCY;

    typedef enum logic [2:0] {
        FP_IDLE,
        FP_PREPARE,
        FP_ITERATE,
        FP_FINISH,
        FP_RESULT
    } state_e;

    state_e state_q;
    execution_input_t request_q;
    logic [2:0] mode_q;
    logic single_q, sqrt_q, sign_q, special_q;
    fp_value_t special_value_q;
    logic [57:0] remainder_q, divisor_q;
    logic [55:0] quotient_q;
    logic [111:0] radicand_q;
    logic [5:0] remaining_q, digits_q;
    fp_exponent_t exponent_q;
    execution_result_t result_q;

    fp_unpacked_t a, b;
    int precision, leading_a, leading_b, exponent_a, exponent_b;
    logic is_single, is_sqrt, result_sign;
    logic [57:0] normalized_a, normalized_b, numerator;
    logic [57:0] trial, subtractor, next_remainder;
    logic digit;
    logic special;
    fp_value_t special_value, finished_value;
    fp_pipeline_record_t finished_record;

    assign input_ready_o = rst_ni && state_q == FP_IDLE && !input_cancel_i;
    assign occupied_o = state_q != FP_IDLE;
    assign owner_o = request_q;
    // A recovery-edge report may drain; authoritative acceptance rejects killed work.
    // Cancellation clears this retained record at the edge without a ready/valid loop.
    assign result_valid_o = rst_ni && state_q == FP_RESULT;
    assign result_o = result_q;

    always_comb begin
        is_single = request_q.instruction.decoded.fp_ctrl.format == 0;
        is_sqrt = request_q.instruction.decoded.opcode inside {OP_FSQRT_S, OP_FSQRT_D};
        precision = is_single ? 24 : 53;
        a = fp_unpack(request_q.values[0], is_single);
        b = fp_unpack(request_q.values[1], is_single);
        leading_a = fp_leading(FP_MAG_BITS'(a.significand));
        leading_b = fp_leading(FP_MAG_BITS'(b.significand));
        normalized_a = 58'(a.significand) << (precision - 1 - leading_a);
        normalized_b = 58'(b.significand) << (precision - 1 - leading_b);
        exponent_a = int'(a.scale) + leading_a;
        exponent_b = int'(b.scale) + leading_b;
        result_sign = is_sqrt ? a.sign : a.sign ^ b.sign;
        numerator = normalized_a;
        special = 1'b0;
        special_value = '0;

        if (a.nan || (!is_sqrt && b.nan)) begin
            special = 1'b1;
            special_value.value = fp_canonical(is_single);
            special_value.flags[4] = a.signaling || (!is_sqrt && b.signaling);
        end else if ((is_sqrt && a.sign && !a.zero)
            || (!is_sqrt && ((a.zero && b.zero) || (a.infinity && b.infinity)))) begin
            special = 1'b1;
            special_value.value = fp_canonical(is_single);
            special_value.flags[4] = 1'b1;
        end else if (a.infinity || (!is_sqrt && b.zero)) begin
            special = 1'b1;
            special_value.value = is_single ? {32'hffffffff, result_sign, 8'hff, 23'b0}
                : {result_sign, 11'h7ff, 52'b0};
            special_value.flags[3] = !is_sqrt && b.zero && !a.infinity && !a.zero;
        end else if (a.zero || (!is_sqrt && b.infinity)) begin
            special = 1'b1;
            special_value.value = is_single ? {32'hffffffff, result_sign, 31'b0}
                : {result_sign, 63'b0};
        end

        if (is_sqrt) begin
            if (exponent_a[0]) begin
                numerator <<= 1;
                exponent_a--;
            end
        end else if (normalized_a < normalized_b) begin
            numerator <<= 1;
            exponent_a--;
        end

        trial = sqrt_q ? ((remainder_q << 2) | {56'b0, radicand_q[111:110]})
            : remainder_q << 1;
        subtractor = sqrt_q ? ((58'(quotient_q) << 2) | 58'd1) : divisor_q;
        digit = trial >= subtractor;
        next_remainder = digit ? trial - subtractor : trial;
        finished_value = fp_round(sign_q,
            (FP_MAG_BITS'(quotient_q) << 1) | FP_MAG_BITS'(remainder_q != 0),
            14'(int'(exponent_q) - int'(digits_q)), single_q, mode_q);
        if (special_q) begin
            finished_value = special_value_q;
        end
        finished_record = '0;
        finished_record.input_record = request_q;
        finished_record.numerical = finished_value;
    end

    always_ff @(posedge clk_i) begin
        if (!rst_ni) begin
            state_q <= FP_IDLE;
            request_q <= '0;
            mode_q <= '0;
            single_q <= 1'b0;
            sqrt_q <= 1'b0;
            sign_q <= 1'b0;
            special_q <= 1'b0;
            special_value_q <= '0;
            remainder_q <= '0;
            divisor_q <= '0;
            quotient_q <= '0;
            radicand_q <= '0;
            remaining_q <= '0;
            digits_q <= '0;
            exponent_q <= '0;
            result_q <= '0;
        end else if (cancel_i && state_q != FP_IDLE) begin
            state_q <= FP_IDLE;
        end else begin
            case (state_q)
                FP_IDLE: begin
                    if (input_valid_i && input_ready_o) begin
                        request_q <= input_i;
                        mode_q <= context_i.effective_rm;
                        state_q <= FP_PREPARE;
                    end
                end
                FP_PREPARE: begin
                    single_q <= is_single;
                    sqrt_q <= is_sqrt;
                    sign_q <= result_sign;
                    special_q <= special;
                    special_value_q <= special_value;
                    digits_q <= 6'(precision + 2);
                    remaining_q <= 6'(precision + (is_sqrt ? 2 : 1));
                    divisor_q <= normalized_b;
                    remainder_q <= is_sqrt ? 58'b0 : numerator - normalized_b;
                    quotient_q <= is_sqrt ? 56'b0 : 56'd1;
                    radicand_q <= 112'(numerator) << (111 - precision);
                    exponent_q <= 14'(is_sqrt ? exponent_a / 2 : exponent_a - exponent_b);
                    state_q <= special ? FP_FINISH : FP_ITERATE;
                end
                FP_ITERATE: begin
                    quotient_q <= {quotient_q[54:0], digit};
                    remainder_q <= next_remainder;
                    radicand_q <= radicand_q << 2;
                    remaining_q <= remaining_q - 1'b1;
                    if (remaining_q == 1) begin
                        state_q <= FP_FINISH;
                    end
                    // synthesis translate_off
                    if (!sqrt_q) begin
                        assert (remainder_q < divisor_q) else $fatal(1, "EX FP division recurrence");
                    end else begin
                        assert (remainder_q < ((58'(quotient_q) << 1) + 1'b1))
                            else $fatal(1, "EX FP square-root recurrence");
                    end
                    // synthesis translate_on
                end
                FP_FINISH: begin
                    result_q <= fp_result(finished_record);
                    state_q <= FP_RESULT;
                end
                FP_RESULT: begin
                    if (result_ready_i) begin
                        state_q <= FP_IDLE;
                    end
                end
                default: state_q <= FP_IDLE;
            endcase
            // synthesis translate_off
            if (input_valid_i && input_ready_o) begin
                assert (context_i.valid && context_i.owner == input_i.work
                    && context_i.effective_rm_valid && context_i.effective_rm <= 4)
                    else $fatal(1, "EX iterative FP context");
            end
            // synthesis translate_on
        end
    end

    /* verilator lint_off UNUSEDSIGNAL */
    logic unused_context;
    assign unused_context = ^{context_i, MAX_ARITHMETIC_LATENCY, a, b};
    /* verilator lint_on UNUSEDSIGNAL */

endmodule

`default_nettype wire
