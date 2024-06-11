`default_nettype none

package eisoc_fp_arithmetic_pkg;

    import eisoc_types_pkg::*;

    localparam int FP_MAG_BITS = 168;
    typedef logic [FP_MAG_BITS-1:0] fp_magnitude_t;
    typedef logic signed [13:0] fp_exponent_t;

    typedef struct packed {
        logic sign;
        logic zero;
        logic infinity;
        logic nan;
        logic signaling;
        logic subnormal;
        logic [52:0] significand;
        fp_exponent_t scale;
    } fp_unpacked_t;

    typedef struct packed {
        xlen_t value;
        logic [4:0] flags;
    } fp_value_t;

    function automatic xlen_t fp_canonical(logic single_precision);
        return single_precision ? 64'hffffffff7fc00000 : 64'h7ff8000000000000;
    endfunction

    function automatic xlen_t fp_box(xlen_t bits, logic single_precision);
        return single_precision ? {32'hffffffff, bits[31:0]} : bits;
    endfunction

    function automatic xlen_t fp_checked_bits(xlen_t bits, logic single_precision);
        return single_precision && bits[63:32] != 32'hffffffff
            ? fp_canonical(1'b1) : bits;
    endfunction

    function automatic fp_unpacked_t fp_unpack(xlen_t bits, logic single_precision);
        fp_unpacked_t result;
        xlen_t checked_bits;
        logic [10:0] exponent;
        logic [51:0] fraction;

        checked_bits = fp_checked_bits(bits, single_precision);
        result = '0;
        result.sign = single_precision ? checked_bits[31] : checked_bits[63];
        exponent = single_precision ? {3'b0, checked_bits[30:23]} : checked_bits[62:52];
        fraction = single_precision ? {29'b0, checked_bits[22:0]} : checked_bits[51:0];
        result.infinity = exponent == (single_precision ? 11'd255 : 11'd2047) && fraction == 0;
        result.nan = exponent == (single_precision ? 11'd255 : 11'd2047) && fraction != 0;
        result.signaling = result.nan && !(single_precision ? fraction[22] : fraction[51]);
        result.zero = exponent == 0 && fraction == 0;
        result.subnormal = exponent == 0 && fraction != 0;
        result.significand = {1'b0, fraction};
        if (exponent != 0 && !result.nan && !result.infinity) begin
            if (single_precision) begin
                result.significand[23] = 1'b1;
            end else begin
                result.significand[52] = 1'b1;
            end
        end
        result.scale = exponent == 0
            ? (single_precision ? -14'sd149 : -14'sd1074)
            : 14'(int'(exponent) - (single_precision ? 150 : 1075));

        return result;
    endfunction

    function automatic logic fp_increment(
        logic sign,
        logic [2:0] mode,
        logic low_bit,
        logic guard,
        logic sticky
    );
        case (mode)
            3'd0: return guard && (sticky || low_bit);
            3'd1: return 1'b0;
            3'd2: return sign && (guard || sticky);
            3'd3: return !sign && (guard || sticky);
            3'd4: return guard;
            default: return 1'b0;
        endcase
    endfunction

    function automatic int fp_leading(fp_magnitude_t magnitude);
        int result;

        result = -1;
        for (int bit_index = 0; bit_index < FP_MAG_BITS; bit_index++) begin
            if (magnitude[bit_index]) begin
                result = bit_index;
            end
        end
        return result;
    endfunction

    function automatic logic fp_low_nonzero(fp_magnitude_t magnitude, int count);
        logic result;

        result = 1'b0;
        for (int bit_index = 0; bit_index < FP_MAG_BITS; bit_index++) begin
            if (bit_index < count) begin
                result |= magnitude[bit_index];
            end
        end
        return result;
    endfunction

    // Both decisions use the original exact magnitude or qualified signed-tail
    // representative. Precision-only rounding never feeds the value rounder.
    function automatic fp_value_t fp_round(
        logic sign,
        fp_magnitude_t magnitude,
        fp_exponent_t scale,
        logic single_precision,
        logic [2:0] mode
    );
        fp_value_t result;
        int precision, minimum_exponent, maximum_exponent, bias;
        int leading, exponent, precision_drop, final_drop;
        logic [10:0] encoded_exponent;
        fp_magnitude_t precision_word, final_word;
        logic precision_guard, precision_sticky, precision_add, precision_carry;
        logic final_guard, final_sticky, final_add, inexact, tiny, infinity;
        xlen_t encoded;

        result = '0;
        precision = single_precision ? 24 : 53;
        minimum_exponent = single_precision ? -126 : -1022;
        maximum_exponent = single_precision ? 127 : 1023;
        bias = single_precision ? 127 : 1023;
        leading = fp_leading(magnitude);
        exponent = leading + int'(scale);
        precision_drop = leading - precision + 1;
        precision_word = magnitude;
        precision_guard = 1'b0;
        precision_sticky = 1'b0;

        if (precision_drop > 0) begin
            precision_word = magnitude >> precision_drop;
            precision_guard = magnitude[precision_drop - 1];
            precision_sticky = fp_low_nonzero(magnitude, precision_drop - 1);
        end else begin
            precision_word = magnitude << -precision_drop;
        end

        precision_add = fp_increment(sign, mode, precision_word[0],
            precision_guard, precision_sticky);
        precision_carry = precision_add
            && precision_word == ((FP_MAG_BITS'(1) << precision) - 1'b1);
        tiny = exponent + int'(precision_carry) < minimum_exponent;

        final_drop = precision_drop;
        if (minimum_exponent - precision + 1 - int'(scale) > final_drop) begin
            final_drop = minimum_exponent - precision + 1 - int'(scale);
        end
        final_word = magnitude;
        final_guard = 1'b0;
        final_sticky = 1'b0;

        if (final_drop > 0) begin
            final_word = magnitude >> final_drop;
            if (final_drop <= FP_MAG_BITS) begin
                final_guard = magnitude[final_drop - 1];
            end
            final_sticky = fp_low_nonzero(magnitude, final_drop - 1);
        end else begin
            final_word = magnitude << -final_drop;
        end

        inexact = final_guard || final_sticky;
        final_add = fp_increment(sign, mode, final_word[0], final_guard, final_sticky);
        final_word += FP_MAG_BITS'(final_add);
        if (exponent < minimum_exponent) begin
            exponent = minimum_exponent;
        end
        if (final_word[precision]) begin
            final_word >>= 1;
            exponent++;
        end

        encoded = '0;
        encoded_exponent = final_word[precision - 1] ? 11'(exponent + bias) : 11'b0;
        if (single_precision) begin
            encoded[31] = sign;
            encoded[30:23] = 8'(encoded_exponent);
            encoded[22:0] = final_word[22:0];
        end else begin
            encoded[63] = sign;
            encoded[62:52] = 11'(encoded_exponent);
            encoded[51:0] = final_word[51:0];
        end
        result.flags[0] = inexact;
        result.flags[1] = inexact && tiny;

        if (exponent > maximum_exponent && magnitude != 0) begin
            infinity = mode inside {3'd0, 3'd4}
                || (mode == 3'd3 && !sign) || (mode == 3'd2 && sign);
            encoded = single_precision
                ? (infinity ? 64'h000000007f800000 : 64'h000000007f7fffff)
                : (infinity ? 64'h7ff0000000000000 : 64'h7fefffffffffffff);
            if (single_precision) begin
                encoded[31] = sign;
            end else begin
                encoded[63] = sign;
            end
            result.flags = 5'b00101;
        end
        if (magnitude == 0) begin
            encoded = '0;
            if (single_precision) begin
                encoded[31] = sign;
            end else begin
                encoded[63] = sign;
            end
            result.flags = '0;
        end
        result.value = fp_box(encoded, single_precision);

        return result;
    endfunction

    /* verilator lint_off UNUSEDSIGNAL */
    function automatic fp_value_t fp_to_integer(
        fp_unpacked_t operand,
        logic word_result,
        logic unsigned_result,
        logic [2:0] mode
    );
        fp_value_t result;
        fp_magnitude_t magnitude, rounded;
        fp_magnitude_t upper;
        int shift, width;
        logic guard, sticky, invalid, sign;

        result = '0;
        width = word_result ? 32 : 64;
        magnitude = FP_MAG_BITS'(operand.significand);
        shift = -int'(operand.scale);
        guard = 1'b0;
        sticky = 1'b0;
        rounded = magnitude;
        sign = operand.sign && !operand.nan;
        invalid = operand.nan || operand.infinity;

        if (shift > 0) begin
            rounded >>= shift;
            if (shift <= FP_MAG_BITS) begin
                guard = magnitude[shift - 1];
            end
            sticky = fp_low_nonzero(magnitude, shift - 1);
        end else begin
            if (-shift >= FP_MAG_BITS - 53 && magnitude != 0) begin
                invalid = 1'b1;
            end
            rounded <<= -shift;
        end

        rounded += FP_MAG_BITS'(fp_increment(sign, mode, rounded[0], guard, sticky));
        upper = unsigned_result
            ? ((FP_MAG_BITS'(1) << width) - 1'b1)
            : ((FP_MAG_BITS'(1) << (width - 1)) - FP_MAG_BITS'(!sign));
        invalid |= rounded > upper || (unsigned_result && sign && rounded != 0);

        if (invalid) begin
            if (unsigned_result) begin
                result.value = sign ? 64'b0 : (word_result ? 64'h00000000ffffffff : 64'hffffffffffffffff);
            end else if (sign) begin
                result.value = word_result ? 64'h0000000080000000 : 64'h8000000000000000;
            end else begin
                result.value = word_result ? 64'h000000007fffffff : 64'h7fffffffffffffff;
            end
            result.flags[4] = 1'b1;
        end else begin
            result.value = sign ? -rounded[63:0] : rounded[63:0];
            result.flags[0] = guard || sticky;
        end
        if (word_result) begin
            result.value = {{32{result.value[31]}}, result.value[31:0]};
        end

        return result;
    endfunction

    /* verilator lint_on UNUSEDSIGNAL */

    typedef struct packed {
        logic sign;
        fp_magnitude_t magnitude;
        fp_exponent_t scale;
    } fp_exact_t;

    function automatic fp_exact_t fp_align_sum(
        fp_magnitude_t a,
        fp_exponent_t scale_a,
        logic sign_a,
        fp_magnitude_t b,
        fp_exponent_t scale_b,
        logic sign_b,
        logic single_precision,
        logic [2:0] mode
    );
        fp_exact_t result;
        int lead_a, lead_b, leading, unit_scale, shift_a, shift_b, window;
        fp_magnitude_t aligned_a, aligned_b;
        logic tail_a, tail_b;
        logic signed [FP_MAG_BITS:0] signed_a, signed_b, sum, representative;
        logic signed [2:0] tail;

        lead_a = a == 0 ? -10000 : fp_leading(a) + int'(scale_a);
        lead_b = b == 0 ? -10000 : fp_leading(b) + int'(scale_b);
        leading = lead_a > lead_b ? lead_a : lead_b;
        window = single_precision ? 76 : 163;
        unit_scale = leading - window + 1;
        shift_a = unit_scale - int'(scale_a);
        shift_b = unit_scale - int'(scale_b);
        aligned_a = shift_a > 0 ? a >> shift_a : a << -shift_a;
        aligned_b = shift_b > 0 ? b >> shift_b : b << -shift_b;
        tail_a = shift_a > 0 && fp_low_nonzero(a, shift_a);
        tail_b = shift_b > 0 && fp_low_nonzero(b, shift_b);
        signed_a = $signed({1'b0, aligned_a});
        signed_b = $signed({1'b0, aligned_b});
        if (sign_a) signed_a = -signed_a;
        if (sign_b) signed_b = -signed_b;
        tail = (tail_a ? (sign_a ? -3'sd1 : 3'sd1) : 3'sd0)
            + (tail_b ? (sign_b ? -3'sd1 : 3'sd1) : 3'sd0);
        sum = signed_a + signed_b;
        representative = (sum <<< 1) + (FP_MAG_BITS+1)'(tail);

        result.sign = representative < 0;
        result.magnitude = FP_MAG_BITS'(result.sign ? -representative : representative);
        result.scale = 14'(unit_scale - 1);
        if (representative == 0) begin
            result.sign = sign_a == sign_b ? sign_a : mode == 3'd2;
        end
        if (a == 0 && b == 0) begin
            result.magnitude = '0;
            result.scale = '0;
        end

        return result;
    endfunction

    function automatic fp_exact_t fp_normalize(fp_exact_t input_value);
        fp_exact_t result;
        int shift;

        result = input_value;
        shift = FP_MAG_BITS - 1 - fp_leading(input_value.magnitude);
        if (input_value.magnitude != 0) begin
            result.magnitude <<= shift;
            result.scale = 14'(int'(input_value.scale) - shift);
        end
        return result;
    endfunction

endpackage

`default_nettype wire
