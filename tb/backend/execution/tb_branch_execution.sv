`default_nettype none

module tb_branch_execution;
    import eisoc_config_pkg::*;
    import eisoc_types_pkg::*;
    import eisoc_isa_pkg::*;
    import eisoc_opcode_pkg::*;
    import eisoc_rob_pkg::*;
    import eisoc_issue_pkg::*;
    import eisoc_execution_pkg::*;

    logic clk_i, rst_ni, input_valid_i, input_ready_o, input_cancel_i;
    logic active_cancel_i, result_cancel_i, resolution_cancel_i;
    logic result_valid_o, result_ready_i, resolution_valid_o, resolution_ready_i;
    execution_input_t input_i, active_o;
    execution_result_t result_o;
    rob_resolution_t resolution_o;
    int checked;

    eisoc_branch_unit dut(.*);

    task automatic tick();
        #3; clk_i = 1;
        #3; clk_i = 0;
        #1;
    endtask

    task automatic check(bit condition, string message);
        assert (condition) else $fatal(1, "EX BRANCH %s case=%0d", message, checked);
    endtask

    task automatic accept_input();
        input_valid_i = 1;
        #1;
        check(input_ready_o, "secured input acceptance");
        tick();
        input_valid_i = 0;
        check(active_o == input_i, "complete active identity retained");
        tick();
        check(result_valid_o && resolution_valid_o, "independent contributions generated");
    endtask

    initial begin
        string path;
        int handle, scanned, length;
        logic [15:0] operation;
        logic [63:0] a, b, immediate, pc, expected_link, expected_target, expected_next;
        logic expected_taken;
        execution_result_t saved_result;
        rob_resolution_t saved_resolution;

        clk_i = 0;
        rst_ni = 0;
        input_valid_i = 0;
        input_cancel_i = 0;
        active_cancel_i = 0;
        result_cancel_i = 0;
        resolution_cancel_i = 0;
        result_ready_i = 0;
        resolution_ready_i = 0;
        input_i = '0;
        checked = 0;
        tick(); rst_ni = 1;
        check($value$plusargs("vectors=%s", path), "missing branch reference");
        handle = $fopen(path, "r");
        check(handle != 0, "open branch reference");
        while (!$feof(handle)) begin
            scanned = $fscanf(handle, "%d %h %h %h %h %d %h %h %h %h\n",
                operation, a, b, immediate, pc, length, expected_taken,
                expected_link, expected_target, expected_next);
            check(scanned == 10, "reference record format");
            input_i = '0;
            input_i.work.instr_id = instr_id_t'(checked) + 64'd1;
            input_i.work.parent.generation = 1;
            input_i.instruction.decoded.opcode = opcode_e'(operation);
            input_i.instruction.decoded.fetched.pc = pc;
            input_i.instruction.decoded.fetched.length = length == 2 ? ILEN_16 : ILEN_32;
            input_i.instruction.decoded.immediate = immediate;
            input_i.instruction.scalar_mapping.valid = input_i.instruction.decoded.opcode inside {OP_JAL, OP_JALR};
            input_i.values[0] = a;
            input_i.values[1] = b;
            accept_input();
            check(result_o.completion.work == input_i.work && resolution_o.work == input_i.work,
                "link and resolution owner identities");
            check(result_o.completion.result_value == expected_link, "full-width original-length link");
            check(resolution_o.actual_taken == expected_taken && resolution_o.actual_target == expected_target
                && resolution_o.actual_next_pc == expected_next, "independent branch numerical reference");
            saved_result = result_o;
            saved_resolution = resolution_o;
            if (checked % 2 == 0) begin
                resolution_ready_i = 1;
                tick();
                resolution_ready_i = 0;
                repeat (7) begin
                    check(result_valid_o && result_o == saved_result && !resolution_valid_o,
                        "resolution acceptance must not clear stalled link");
                    tick();
                end
                result_ready_i = 1;
                tick();
                result_ready_i = 0;
            end else begin
                result_ready_i = 1;
                tick();
                result_ready_i = 0;
                repeat (7) begin
                    check(resolution_valid_o && resolution_o == saved_resolution && !result_valid_o,
                        "link acceptance must not clear stalled resolution");
                    tick();
                end
                resolution_ready_i = 1;
                tick();
                resolution_ready_i = 0;
            end
            checked++;
        end

        // Matching input cancellation prevents transfer even when consumer is free.
        input_cancel_i = 1;
        input_valid_i = 1;
        #1;
        check(!input_ready_o, "input cancellation wins handshake");
        tick();
        input_valid_i = 0;
        input_cancel_i = 0;
        tick();
        check(!result_valid_o && !resolution_valid_o, "cancelled offer cannot execute");

        // Kill an active instruction before either contribution exists.
        input_valid_i = 1;
        tick();
        input_valid_i = 0;
        active_cancel_i = 1;
        tick();
        active_cancel_i = 0;
        check(!result_valid_o && !resolution_valid_o, "active cancellation suppresses outputs");

        // A fault suppresses ordinary resolution immediately. Result ingress drains
        // with authoritative backend qualification; it is removed on this edge.
        accept_input();
        resolution_cancel_i = 1;
        result_cancel_i = 1;
        #1;
        check(!resolution_valid_o, "faulted resolution never reaches predictor");
        tick();
        resolution_cancel_i = 0;
        result_cancel_i = 0;
        check(!result_valid_o && !resolution_valid_o, "retained contributions cancelled exactly once");
        $display("PASS branch numerical and ownership vectors=%0d", checked);
        $finish;
    end
endmodule
`default_nettype wire
