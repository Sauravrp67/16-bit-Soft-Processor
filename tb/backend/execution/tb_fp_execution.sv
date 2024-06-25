`default_nettype none

module tb_fp_execution;
    import eisoc_config_pkg::*;
    import eisoc_types_pkg::*;
    import eisoc_isa_pkg::*;
    import eisoc_opcode_pkg::*;
    import eisoc_decode_pkg::*;
    import eisoc_rob_pkg::*;
    import eisoc_issue_pkg::*;
    import eisoc_execution_pkg::*;

    logic clk = 0;
    logic reset_n = 0;
    logic [1:0] input_valid, input_ready, result_valid, result_ready;
    execution_input_t request;
    execution_context_t context_value;
    execution_result_t [1:0] result;
    logic [5:0] pipeline_occupied;
    work_ref_t [5:0] pipeline_owners;
    logic iterative_occupied;
    execution_input_t iterative_owner;

    always #5 clk <= ~clk;

    eisoc_fp_unit u_pipeline(
        .clk_i(clk), .rst_ni(reset_n),
        .input_valid_i(input_valid[0]), .input_ready_o(input_ready[0]),
        .input_i(request), .context_i(context_value), .input_cancel_i(1'b0),
        .cancel_i('0), .occupied_o(pipeline_occupied), .owners_o(pipeline_owners),
        .result_valid_o(result_valid[0]), .result_ready_i(result_ready[0]), .result_o(result[0])
    );

    eisoc_fp_div_sqrt u_iterative(
        .clk_i(clk), .rst_ni(reset_n),
        .input_valid_i(input_valid[1]), .input_ready_o(input_ready[1]),
        .input_i(request), .context_i(context_value), .input_cancel_i(1'b0),
        .cancel_i(1'b0), .occupied_o(iterative_occupied), .owner_o(iterative_owner),
        .result_valid_o(result_valid[1]), .result_ready_i(result_ready[1]), .result_o(result[1])
    );

    initial begin
        string vector_path;
        int file_handle, scanned, operation, unit_index, latency, count;
        int flags_valid, rounding, mode, expected_flags;
        logic [1:0] format_value, source_format, integer_format;
        logic [63:0] a, b, c, expected;
        execution_result_t held;

        input_valid = '0;
        result_ready = '0;
        request = '0;
        context_value = '0;
        count = 0;
        if (!$value$plusargs("vectors=%s", vector_path)) $fatal(1, "missing FP vectors");
        file_handle = $fopen(vector_path, "r");
        assert (file_handle != 0) else $fatal(1, "cannot open FP vectors");
        repeat (2) @(negedge clk);
        reset_n = 1'b1;

        while (!$feof(file_handle)) begin
            scanned = $fscanf(file_handle, "%d %d %d %d %d %d %h %h %h %d %h %d\n",
                operation, format_value, source_format, integer_format, flags_valid, rounding,
                a, b, c, mode, expected, expected_flags);
            if (scanned != 12) $fatal(1, "invalid FP vector");
            request = '0;
            request.work.instr_id = instr_id_t'(count) + 64'd1;
            request.work.parent.generation = 1;
            request.instruction.scalar_mapping.valid = 1'b1;
            request.instruction.scalar_mapping.new_mapping.reg_class = REG_FP;
            request.instruction.scalar_mapping.new_mapping.index = 32;
            request.instruction.scalar_mapping.new_mapping.generation = 1;
            request.instruction.decoded.opcode = opcode_e'(operation);
            request.instruction.decoded.fp_ctrl.format = 2'(format_value);
            request.instruction.decoded.fp_ctrl.source_format = 2'(source_format);
            request.instruction.decoded.fp_ctrl.integer_format = 2'(integer_format);
            request.instruction.decoded.fp_ctrl.uses_rounding = rounding != 0;
            request.instruction.decoded.fp_ctrl.writes_fflags = flags_valid != 0;
            request.values[0] = a;
            request.values[1] = b;
            request.values[2] = c;
            request.value_valid = '1;
            context_value = '0;
            context_value.valid = 1'b1;
            context_value.owner = request.work;
            context_value.effective_rm_valid = rounding != 0;
            context_value.effective_rm = 3'(mode);
            unit_index = request.instruction.decoded.opcode
                inside {OP_FDIV_S, OP_FDIV_D, OP_FSQRT_S, OP_FSQRT_D} ? 1 : 0;

            while (!input_ready[unit_index]) @(negedge clk);
            input_valid[unit_index] = 1'b1;
            @(negedge clk);
            input_valid = '0;
            // Later CSR/context traffic must not change an accepted operation.
            context_value.effective_rm = 3'((mode + 1) % 5);
            context_value.owner.instr_id = request.work.instr_id + 64'd1;
            latency = 0;
            while (!result_valid[unit_index]) begin
                @(negedge clk);
                latency++;
                assert (latency <= FP_DIV_SQRT_LATENCY) else $fatal(1, "EX FP arithmetic deadline");
            end
            assert (result[unit_index].completion.result_value == expected
                && result[unit_index].effects.fflags == 5'(expected_flags))
                else $fatal(1, "EX FP mismatch op=%0d rm=%0d a=%h b=%h c=%h expected=%h/%h actual=%h/%h",
                    operation, mode, a, b, c, expected, expected_flags,
                    result[unit_index].completion.result_value, result[unit_index].effects.fflags);
            assert (result[unit_index].completion.work == request.work)
                else $fatal(1, "EX FP owner mismatch");
            assert (result[unit_index].effects.present[EFFECT_FLAGS] == (flags_valid != 0))
                else $fatal(1, "EX FP flag validity mismatch");

            held = result[unit_index];
            if (count % 127 == 0) begin
                repeat (9) begin
                    @(negedge clk);
                    assert (result_valid[unit_index] && result[unit_index] == held)
                        else $fatal(1, "EX stalled FP result changed");
                end
            end
            result_ready[unit_index] = 1'b1;
            @(negedge clk);
            result_ready = '0;
            count++;
        end

        $fclose(file_handle);
        $display("PASS FP execution vectors=%0d", count);
        $finish;
    end

    /* verilator lint_off UNUSEDSIGNAL */
    logic unused_observers;
    assign unused_observers = ^{pipeline_occupied, pipeline_owners, iterative_occupied, iterative_owner};
    /* verilator lint_on UNUSEDSIGNAL */

endmodule

`default_nettype wire
