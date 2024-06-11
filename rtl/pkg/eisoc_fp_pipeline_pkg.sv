`default_nettype none

package eisoc_fp_pipeline_pkg;

    import eisoc_types_pkg::*;
    import eisoc_isa_pkg::*;
    import eisoc_opcode_pkg::*;
    import eisoc_decode_pkg::*;
    import eisoc_issue_pkg::*;
    import eisoc_execution_pkg::*;
    import eisoc_fp_arithmetic_pkg::*;

    typedef struct packed {
        execution_input_t input_record;
        logic [2:0] mode;
        logic single_precision;
        logic [2:0] terminal_stage;
        fp_unpacked_t a, b, c;
        fp_exact_t left, right, value;
        logic special;
        fp_value_t numerical;
    } fp_pipeline_record_t;

    function automatic logic fp_fused(opcode_e op);
        return op inside {OP_FMADD_S, OP_FMADD_D, OP_FMSUB_S, OP_FMSUB_D,
            OP_FNMSUB_S, OP_FNMSUB_D, OP_FNMADD_S, OP_FNMADD_D};
    endfunction

    function automatic logic fp_multiply(opcode_e op);
        return op inside {OP_FMUL_S, OP_FMUL_D};
    endfunction

    function automatic logic fp_add(opcode_e op);
        return op inside {OP_FADD_S, OP_FADD_D, OP_FSUB_S, OP_FSUB_D};
    endfunction

    function automatic logic fp_from_integer(opcode_e op);
        return op inside {OP_FCVT_S_W, OP_FCVT_S_WU, OP_FCVT_S_L, OP_FCVT_S_LU,
            OP_FCVT_D_W, OP_FCVT_D_WU, OP_FCVT_D_L, OP_FCVT_D_LU};
    endfunction

    function automatic logic fp_into_integer(opcode_e op);
        return op inside {OP_FCVT_W_S, OP_FCVT_WU_S, OP_FCVT_L_S, OP_FCVT_LU_S,
            OP_FCVT_W_D, OP_FCVT_WU_D, OP_FCVT_L_D, OP_FCVT_LU_D};
    endfunction

    function automatic fp_pipeline_record_t fp_prepare(fp_pipeline_record_t incoming);
        fp_pipeline_record_t result;
        opcode_e op;
        xlen_t a_bits, b_bits, a_magnitude, b_magnitude;
        logic less, equal, sign, choose_a;
        logic [5:0] class_bit;

        result = incoming;
        op = incoming.input_record.instruction.decoded.opcode;
        result.single_precision = incoming.input_record.instruction.decoded.fp_ctrl.format == 0;
        result.a = fp_unpack(incoming.input_record.values[0],
            incoming.input_record.instruction.decoded.fp_ctrl.source_format == 0);
        result.b = fp_unpack(incoming.input_record.values[1], result.single_precision);
        result.c = fp_unpack(incoming.input_record.values[2], result.single_precision);
        result.terminal_stage = fp_fused(op) ? 3'd5 : fp_multiply(op) ? 3'd4
            : (fp_add(op) || fp_from_integer(op) || fp_into_integer(op)
                || op inside {OP_FCVT_S_D, OP_FCVT_D_S}) ? 3'd3 : 3'd1;
        result.numerical = '0;
        result.special = result.terminal_stage == 1;
        a_bits = fp_checked_bits(incoming.input_record.values[0], result.single_precision);
        b_bits = fp_checked_bits(incoming.input_record.values[1], result.single_precision);
        a_magnitude = result.single_precision ? {33'b0, a_bits[30:0]} : {1'b0, a_bits[62:0]};
        b_magnitude = result.single_precision ? {33'b0, b_bits[30:0]} : {1'b0, b_bits[62:0]};
        equal = (result.a.zero && result.b.zero)
            || (result.a.sign == result.b.sign && a_magnitude == b_magnitude);
        less = !(result.a.zero && result.b.zero)
            && (result.a.sign != result.b.sign ? result.a.sign
                : result.a.sign ? a_magnitude > b_magnitude : a_magnitude < b_magnitude);
        sign = result.b.sign;
        choose_a = 1'b0;
        class_bit = 0;

        case (op)
            OP_FMV_X_W: result.numerical.value
                = {{32{incoming.input_record.values[0][31]}}, incoming.input_record.values[0][31:0]};
            OP_FMV_X_D, OP_FMV_D_X: result.numerical.value = incoming.input_record.values[0];
            OP_FMV_W_X: result.numerical.value = fp_box(incoming.input_record.values[0], 1'b1);
            OP_FSGNJ_S, OP_FSGNJ_D, OP_FSGNJN_S, OP_FSGNJN_D, OP_FSGNJX_S, OP_FSGNJX_D: begin
                if (op inside {OP_FSGNJN_S, OP_FSGNJN_D}) sign = !result.b.sign;
                if (op inside {OP_FSGNJX_S, OP_FSGNJX_D}) sign = result.a.sign ^ result.b.sign;
                result.numerical.value = a_bits;
                if (result.single_precision) result.numerical.value[31] = sign;
                else result.numerical.value[63] = sign;
            end
            OP_FCLASS_S, OP_FCLASS_D: begin
                if (result.a.nan) class_bit = result.a.signaling ? 8 : 9;
                else if (result.a.infinity) class_bit = result.a.sign ? 0 : 7;
                else if (result.a.zero) class_bit = result.a.sign ? 3 : 4;
                else if (result.a.subnormal) class_bit = result.a.sign ? 2 : 5;
                else class_bit = result.a.sign ? 1 : 6;
                result.numerical.value[class_bit] = 1'b1;
            end
            OP_FEQ_S, OP_FEQ_D, OP_FLT_S, OP_FLT_D, OP_FLE_S, OP_FLE_D: begin
                if (result.a.nan || result.b.nan) begin
                    result.numerical.flags[4] = op inside {OP_FEQ_S, OP_FEQ_D}
                        ? result.a.signaling || result.b.signaling : 1'b1;
                end else begin
                    result.numerical.value[0] = op inside {OP_FEQ_S, OP_FEQ_D} ? equal
                        : op inside {OP_FLT_S, OP_FLT_D} ? less : less || equal;
                end
            end
            OP_FMIN_S, OP_FMIN_D, OP_FMAX_S, OP_FMAX_D: begin
                result.numerical.flags[4] = result.a.signaling || result.b.signaling;
                if (result.a.nan && result.b.nan) begin
                    result.numerical.value = fp_canonical(result.single_precision);
                end else begin
                    choose_a = result.b.nan || (!result.a.nan
                        && (op inside {OP_FMIN_S, OP_FMIN_D} ? less : !less));
                    if (result.a.zero && result.b.zero) begin
                        choose_a = op inside {OP_FMIN_S, OP_FMIN_D} ? result.a.sign : !result.a.sign;
                    end
                    result.numerical.value = choose_a ? a_bits : b_bits;
                end
            end
            default: begin end
        endcase

        return result;
    endfunction

    function automatic fp_pipeline_record_t fp_product_or_convert(fp_pipeline_record_t incoming);
        fp_pipeline_record_t result;
        opcode_e op;
        logic product_sign, addend_sign, invalid, nan, infinity, infinity_sign;
        logic [105:0] product;
        logic [63:0] integer_value;
        logic integer_sign;

        result = incoming;
        op = incoming.input_record.instruction.decoded.opcode;
        product = incoming.a.significand * incoming.b.significand;
        product_sign = incoming.a.sign ^ incoming.b.sign;
        addend_sign = incoming.c.sign;
        invalid = 1'b0;
        nan = 1'b0;
        infinity = 1'b0;
        infinity_sign = 1'b0;
        integer_value = incoming.input_record.values[0];
        integer_sign = 1'b0;
        result.left = '0;
        result.right = '0;

        if (fp_add(op)) begin
            addend_sign = incoming.b.sign ^ (op inside {OP_FSUB_S, OP_FSUB_D});
            result.left = '{sign:incoming.a.sign, magnitude:FP_MAG_BITS'(incoming.a.significand), scale:incoming.a.scale};
            result.right = '{sign:addend_sign, magnitude:FP_MAG_BITS'(incoming.b.significand), scale:incoming.b.scale};
            invalid = incoming.a.signaling || incoming.b.signaling
                || (incoming.a.infinity && incoming.b.infinity && incoming.a.sign != addend_sign);
            nan = incoming.a.nan || incoming.b.nan;
            infinity = incoming.a.infinity || incoming.b.infinity;
            infinity_sign = incoming.a.infinity ? incoming.a.sign : addend_sign;
        end else if (fp_multiply(op) || fp_fused(op)) begin
            if (op inside {OP_FNMSUB_S, OP_FNMSUB_D, OP_FNMADD_S, OP_FNMADD_D})
                product_sign = !product_sign;
            if (op inside {OP_FMSUB_S, OP_FMSUB_D, OP_FNMADD_S, OP_FNMADD_D})
                addend_sign = !addend_sign;
            result.left = '{sign:product_sign, magnitude:FP_MAG_BITS'(product),
                scale:14'(incoming.a.scale + incoming.b.scale)};
            if (fp_fused(op)) begin
                result.right = '{sign:addend_sign, magnitude:FP_MAG_BITS'(incoming.c.significand), scale:incoming.c.scale};
            end
            invalid = incoming.a.signaling || incoming.b.signaling
                || (incoming.a.zero && incoming.b.infinity) || (incoming.a.infinity && incoming.b.zero);
            nan = incoming.a.nan || incoming.b.nan;
            infinity = incoming.a.infinity || incoming.b.infinity;
            infinity_sign = product_sign;
            if (fp_fused(op)) begin
                invalid |= incoming.c.signaling
                    || (!nan && infinity && incoming.c.infinity && product_sign != addend_sign);
                nan |= incoming.c.nan;
                if (!infinity) infinity_sign = addend_sign;
                infinity |= incoming.c.infinity;
            end
        end else if (fp_from_integer(op)) begin
            if (!incoming.input_record.instruction.decoded.fp_ctrl.integer_format[1]) begin
                integer_value = incoming.input_record.instruction.decoded.fp_ctrl.integer_format[0]
                    ? {32'b0, integer_value[31:0]} : {{32{integer_value[31]}}, integer_value[31:0]};
            end
            integer_sign = !incoming.input_record.instruction.decoded.fp_ctrl.integer_format[0]
                && integer_value[63];
            if (integer_sign) integer_value = -integer_value;
            result.value = '{sign:integer_sign,
                magnitude:FP_MAG_BITS'(integer_value), scale:14'sd0};
        end else if (fp_into_integer(op)) begin
            result.numerical = fp_to_integer(incoming.a,
                !incoming.input_record.instruction.decoded.fp_ctrl.integer_format[1],
                incoming.input_record.instruction.decoded.fp_ctrl.integer_format[0], incoming.mode);
            result.special = 1'b1;
        end else begin
            result.value = '{sign:incoming.a.sign, magnitude:FP_MAG_BITS'(incoming.a.significand), scale:incoming.a.scale};
            invalid = incoming.a.signaling;
            nan = incoming.a.nan;
            infinity = incoming.a.infinity;
            infinity_sign = incoming.a.sign;
        end

        if (invalid || nan) begin
            result.special = 1'b1;
            result.numerical.value = fp_canonical(incoming.single_precision);
            result.numerical.flags[4] = invalid;
        end else if (infinity) begin
            result.special = 1'b1;
            result.numerical.value = incoming.single_precision
                ? {32'hffffffff, infinity_sign, 8'hff, 23'b0}
                : {infinity_sign, 11'h7ff, 52'b0};
        end

        if (fp_add(op)) begin
            result.value = fp_align_sum(result.left.magnitude, result.left.scale, result.left.sign,
                result.right.magnitude, result.right.scale, result.right.sign,
                incoming.single_precision, incoming.mode);
        end else if (fp_multiply(op)) begin
            result.value = result.left;
        end
        return result;
    endfunction

    function automatic fp_pipeline_record_t fp_step(fp_pipeline_record_t incoming, int stage);
        fp_pipeline_record_t result;

        result = incoming;
        if (stage == 1) begin
            result = fp_prepare(incoming);
        end else if (stage == 2) begin
            result = fp_product_or_convert(incoming);
        end else if (stage == 3 && incoming.terminal_stage == 5) begin
            result.value = fp_align_sum(incoming.left.magnitude, incoming.left.scale, incoming.left.sign,
                incoming.right.magnitude, incoming.right.scale, incoming.right.sign,
                incoming.single_precision, incoming.mode);
        end else if ((stage == 3 && incoming.terminal_stage == 4)
            || (stage == 4 && incoming.terminal_stage == 5)) begin
            result.value = fp_normalize(incoming.value);
        end

        if (stage == int'(result.terminal_stage) && !result.special) begin
            result.numerical = fp_round(result.value.sign, result.value.magnitude,
                result.value.scale, result.single_precision, result.mode);
        end
        return result;
    endfunction

    /* verilator lint_off UNUSEDSIGNAL */
    function automatic execution_result_t fp_result(fp_pipeline_record_t record);
        execution_result_t result;

        result = ordinary_result(record.input_record);
        result.completion.result_value = record.numerical.value;
        result.completion.effect_valid = record.input_record.instruction.decoded.fp_ctrl.writes_fflags;
        result.effects.present[EFFECT_FLAGS] = record.input_record.instruction.decoded.fp_ctrl.writes_fflags;
        result.effects.fflags = record.numerical.flags;
        if (record.numerical.flags != 0) begin
            result.effects.present[EFFECT_FS_DIRTY] = 1'b1;
            result.effects.fs_dirty = 1'b1;
        end
        return result;
    endfunction
    /* verilator lint_on UNUSEDSIGNAL */

endpackage

`default_nettype wire
