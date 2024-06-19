`default_nettype none

module tb_integer_execution;
    import eisoc_config_pkg::*;
    import eisoc_types_pkg::*;
    import eisoc_isa_pkg::*;
    import eisoc_opcode_pkg::*;
    import eisoc_frontend_pkg::*;
    import eisoc_decode_pkg::*;
    import eisoc_backend_pkg::*;
    import eisoc_rename_pkg::*;
    import eisoc_rob_pkg::*;
    import eisoc_issue_pkg::*;
    import eisoc_execution_pkg::*;

    logic clk = 0;
    logic reset_n = 0;
    logic [2:0] input_valid, input_ready, result_valid, result_ready;
    execution_input_t request;
    execution_result_t [2:0] result;
    execution_input_t alu_active, div_active;
    logic [3:0] mul_occupied;
    work_ref_t [3:0] mul_owners;
    logic div_occupied;

    always #5 clk <= ~clk;

    eisoc_int_alu u_alu(
        .clk_i(clk), .rst_ni(reset_n),
        .input_valid_i(input_valid[0]), .input_ready_o(input_ready[0]), .input_i(request),
        .input_cancel_i(1'b0), .active_cancel_i(1'b0), .result_cancel_i(1'b0),
        .result_valid_o(result_valid[0]), .result_ready_i(result_ready[0]),
        .result_o(result[0]), .active_o(alu_active)
    );

    eisoc_int_mul u_mul(
        .clk_i(clk), .rst_ni(reset_n),
        .input_valid_i(input_valid[1]), .input_ready_o(input_ready[1]), .input_i(request),
        .input_cancel_i(1'b0), .cancel_i('0),
        .occupied_o(mul_occupied), .owners_o(mul_owners),
        .result_valid_o(result_valid[1]), .result_ready_i(result_ready[1]),
        .result_o(result[1])
    );

    eisoc_int_div u_div(
        .clk_i(clk), .rst_ni(reset_n),
        .input_valid_i(input_valid[2]), .input_ready_o(input_ready[2]), .input_i(request),
        .input_cancel_i(1'b0), .cancel_i(1'b0),
        .occupied_o(div_occupied), .owner_o(div_active),
        .result_valid_o(result_valid[2]), .result_ready_i(result_ready[2]),
        .result_o(result[2])
    );

    initial begin
        string vector_path;
        int file_handle, scanned, operation, unit_index, length, latency, count;
        logic [63:0] a, b, immediate, pc, expected;
        execution_result_t held;

        input_valid = '0;
        result_ready = '0;
        request = '0;
        count = 0;

        if (!$value$plusargs("vectors=%s", vector_path)) begin
            $fatal(1, "missing vectors");
        end
        file_handle = $fopen(vector_path, "r");
        assert (file_handle != 0) else $fatal(1, "cannot open vectors");

        repeat (2) @(negedge clk);
        reset_n = 1'b1;

        while (!$feof(file_handle)) begin
            scanned = $fscanf(file_handle, "%d %h %h %h %h %d %h\n",
                operation, a, b, immediate, pc, length, expected);
            if (scanned != 7) begin
                $fatal(1, "invalid vector record");
            end

            request = '0;
            request.work.instr_id = instr_id_t'(count) + 64'd1;
            request.work.parent.generation = 1;
            request.instruction.scalar_mapping.valid = 1'b1;
            request.instruction.scalar_mapping.new_mapping.reg_class = REG_INT;
            request.instruction.scalar_mapping.new_mapping.index = 32;
            request.instruction.scalar_mapping.new_mapping.generation = 1;
            request.instruction.decoded.opcode = opcode_e'(operation);
            request.instruction.decoded.fetched.pc = pc;
            request.instruction.decoded.fetched.length = length == 2 ? ILEN_16 : ILEN_32;
            request.instruction.decoded.immediate = immediate;
            request.instruction.decoded.int_ctrl.word_op = request.instruction.decoded.opcode
                inside {OP_ADDW, OP_ADDIW, OP_SUBW, OP_SLLW, OP_SLLIW, OP_SRLW, OP_SRLIW,
                        OP_SRAW, OP_SRAIW, OP_MULW, OP_DIVW, OP_DIVUW, OP_REMW, OP_REMUW};
            request.instruction.decoded.immediate_kind = request.instruction.decoded.opcode
                inside {OP_ADDI, OP_ANDI, OP_ORI, OP_XORI, OP_SLTI, OP_SLTIU,
                        OP_SLLI, OP_SRLI, OP_SRAI, OP_ADDIW, OP_SLLIW, OP_SRLIW, OP_SRAIW}
                ? IMM_I : IMM_NONE;
            request.values[0] = a;
            request.values[1] = b;
            request.value_valid = 3'b011;
            unit_index = 0;
            if (request.instruction.decoded.opcode inside {OP_MUL, OP_MULH, OP_MULHU, OP_MULHSU, OP_MULW}) begin
                unit_index = 1;
            end
            if (request.instruction.decoded.opcode inside {OP_DIV, OP_DIVU, OP_REM, OP_REMU,
                                                           OP_DIVW, OP_DIVUW, OP_REMW, OP_REMUW}) begin
                unit_index = 2;
            end

            while (!input_ready[unit_index]) @(negedge clk);
            input_valid[unit_index] = 1'b1;
            @(negedge clk);
            input_valid = '0;
            latency = 0;

            while (!result_valid[unit_index]) begin
                @(negedge clk);
                latency++;
                assert (latency <= 66) else $fatal(1, "EX result deadline");
            end

            assert (result[unit_index].completion.result_value == expected)
                else $fatal(1, "EX numerical mismatch op=%0d a=%h b=%h expected=%h actual=%h",
                    operation, a, b, expected, result[unit_index].completion.result_value);
            assert (result[unit_index].completion.work == request.work)
                else $fatal(1, "EX result identity mismatch");
            if (unit_index == 0) assert (latency == 1) else $fatal(1, "EX ALU latency");
            if (unit_index == 1) assert (latency == 3) else $fatal(1, "EX multiplier latency");

            held = result[unit_index];
            if (count % 127 == 0) begin
                repeat (9) begin
                    @(negedge clk);
                    assert (result_valid[unit_index] && result[unit_index] == held)
                        else $fatal(1, "EX stalled result changed");
                end
            end

            result_ready[unit_index] = 1'b1;
            @(negedge clk);
            result_ready = '0;
            count++;
        end

        $fclose(file_handle);
        $display("PASS integer execution vectors=%0d", count);
        $finish;
    end

    /* verilator lint_off UNUSEDSIGNAL */
    logic unused_observers;
    assign unused_observers = ^{alu_active, div_active, mul_occupied, mul_owners, div_occupied};
    /* verilator lint_on UNUSEDSIGNAL */

endmodule

`default_nettype wire
