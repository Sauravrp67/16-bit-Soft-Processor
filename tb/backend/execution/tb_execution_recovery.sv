`default_nettype none
module tb_execution_recovery;
    import eisoc_config_pkg::*;
    import eisoc_types_pkg::*;
    import eisoc_isa_pkg::*;
    import eisoc_frontend_pkg::*;
    import eisoc_opcode_pkg::*;
    import eisoc_backend_pkg::*;
    import eisoc_rename_pkg::*;
    import eisoc_rob_pkg::*;
    import eisoc_issue_pkg::*;
    import eisoc_execution_pkg::*;

    logic clk_i = 0;
    logic rst_ni;
    logic [INPUT_RECORDS-1:0] input_valid_i, input_ready_o, input_cancel_i;
    execution_inputs_t input_i;
    execution_contexts_t contexts_i;
    rob_banks_t banks_i;
    logic recovery_fire_i;
    recovery_t recovery_i;
    logic [INPUT_RECORDS-1:0] result_valid_o, result_ready_i;
    execution_results_t result_o;
    /* verilator lint_off UNUSEDSIGNAL */
    logic [NUM_BRANCH_UNITS-1:0] resolution_valid_o;
    rob_resolution_t [NUM_BRANCH_UNITS-1:0] resolution_o;
    logic [NUM_AGUS-1:0] memory_valid_o;
    memory_request_t [NUM_AGUS-1:0] memory_o;
    logic head_valid_o, head_cancel_o, head_result_ready_o;
    execution_input_t head_o;
    /* verilator lint_on UNUSEDSIGNAL */
    int checks, cases_run;

    eisoc_execution dut(.clk_i, .rst_ni, .input_valid_i, .input_ready_o, .input_i,
        .input_cancel_i, .contexts_i, .banks_i, .recovery_fire_i, .recovery_i,
        .result_valid_o, .result_ready_i, .result_o, .resolution_valid_o,
        .resolution_ready_i('0), .resolution_o, .memory_valid_o, .memory_ready_i('0),
        .memory_o, .head_valid_o, .head_ready_i(1'b0), .head_o, .head_cancel_o,
        .head_result_valid_i(1'b0), .head_result_ready_o, .head_result_i('0));

    task automatic tick;
        #3; clk_i = 1;
        #3; clk_i = 0;
        #1;
    endtask

    task automatic check(input logic condition, input string description);
        checks++;
        assert (condition) else $fatal(1, "EX RECOVERY %s case=%0d", description, cases_run);
    endtask

    task automatic prepare(input int destination, input int slot, input instr_id_t identity, input opcode_e opcode);
        input_i[destination] = '0;
        input_i[destination].work.parent.index = rob_idx_t'(slot);
        input_i[destination].work.parent.generation = generation_t'(cases_run) + generation_t'(1);
        input_i[destination].work.instr_id = identity;
        input_i[destination].instruction.parent = input_i[destination].work.parent;
        input_i[destination].instruction.decoded.fetched.instr_id = identity;
        input_i[destination].instruction.decoded.opcode = opcode;
        input_i[destination].instruction.scalar_mapping.valid = 1;
        input_i[destination].instruction.decoded.fp_ctrl.format = 1;
        input_i[destination].instruction.decoded.fp_ctrl.uses_rounding = 1;
        input_i[destination].instruction.decoded.fp_ctrl.writes_fflags = 1;
        input_i[destination].value_valid = '1;
        input_i[destination].values[0] = opcode inside {OP_ADD, OP_MUL, OP_DIV} ? 64'd2 : 64'h3ff0000000000000;
        input_i[destination].values[1] = opcode inside {OP_ADD, OP_MUL, OP_DIV} ? 64'd3 : 64'h4008000000000000;
        input_i[destination].values[2] = 64'h3ff0000000000000;
        banks_i[bank_of(slot)][row_of(slot)].occupied = 1;
        banks_i[bank_of(slot)][row_of(slot)].live = 1;
        banks_i[bank_of(slot)][row_of(slot)].generation = input_i[destination].work.parent.generation;
        banks_i[bank_of(slot)][row_of(slot)].instruction = input_i[destination].instruction;
        contexts_i[slot].valid = 1;
        contexts_i[slot].owner = input_i[destination].work;
        contexts_i[slot].effective_rm_valid = 1;
    endtask

    initial begin
        int destination, survivor;
        opcode_e opcode;
        execution_result_t retained;
        checks = 0; cases_run = 0;
        for (int family = 0; family < 8; family++) begin
            case (family)
                0: begin destination = 0; opcode = OP_ADD; end
                1: begin destination = MUL_BASE; opcode = OP_MUL; end
                2: begin destination = DIV_BASE; opcode = OP_DIV; end
                3: begin destination = FP_BASE; opcode = OP_FADD_D; end
                4: begin destination = FP_BASE; opcode = OP_FMUL_D; end
                5: begin destination = FP_BASE; opcode = OP_FMADD_D; end
                6: begin destination = FPDIV_BASE; opcode = OP_FDIV_D; end
                default: begin destination = FPDIV_BASE; opcode = OP_FSQRT_D; end
            endcase
            survivor = destination == 0 ? 1 : 0;
            for (int delay = 0; delay <= 66; delay++) begin
                rst_ni = 0; input_valid_i = '0; input_cancel_i = '0; result_ready_i = '0;
                recovery_fire_i = 0; recovery_i = '0;
                for (int d = 0; d < INPUT_RECORDS; d++) input_i[d] = '0;
                for (int index = 0; index < ROB_ENTRIES; index++) begin
                    contexts_i[index] = '0;
                    banks_i[bank_of(index)][row_of(index)] = '0;
                end
                tick(); rst_ni = 1;
                prepare(destination, 1, 20, opcode);
                prepare(survivor, 0, 10, OP_ADD);
                input_valid_i[destination] = 1; input_cancel_i[destination] = 1;
                tick(); input_cancel_i[destination] = 0;
                check(!result_valid_o[destination], "input cancellation prevents allocation");
                input_valid_i[survivor] = 1;
                #1; check(input_ready_o[destination] && input_ready_o[survivor], "fresh retained capacity");
                tick(); input_valid_i = '0;
                repeat (delay) tick();
                recovery_i = '{cause:REC_REPLAY, scope:REC_ARCHITECTURAL, boundary_valid:1'b1,
                    boundary:64'd20, boundary_inclusive:1'b1, redirect_valid:1'b0, redirect_pc:'0};
                recovery_fire_i = 1;
                tick(); recovery_fire_i = 0;
                banks_i[bank_of(1)][row_of(1)].live = 0;
                check(!result_valid_o[destination], "active or retained killed result cleared");
                check(result_valid_o[survivor] && result_o[survivor].completion.result_value == 5,
                    "older result survives selective cancellation");
                retained = result_o[survivor];
                repeat (7) begin
                    tick();
                    check(!result_valid_o[destination], "no late killed result reappears");
                    check(result_valid_o[survivor] && result_o[survivor] == retained,
                        "surviving retained result stable");
                end
                result_ready_i[survivor] = 1; tick();
                check(result_valid_o == 0, "execution ownership drains exactly once");
                cases_run++;
            end
        end
        $display("PASS execution recovery cases=%0d checks=%0d", cases_run, checks);
        $finish;
    end
endmodule
`default_nettype wire
