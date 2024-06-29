`default_nettype none

module eisoc_execution
    import eisoc_config_pkg::*;
    import eisoc_types_pkg::*;
    import eisoc_frontend_pkg::*;
    import eisoc_rename_pkg::*;
    import eisoc_rob_pkg::*;
    import eisoc_issue_pkg::*;
    import eisoc_execution_pkg::*;
(
    input logic clk_i,
    input logic rst_ni,
    input logic [INPUT_RECORDS-1:0] input_valid_i,
    output logic [INPUT_RECORDS-1:0] input_ready_o,
    input execution_inputs_t input_i,
    input logic [INPUT_RECORDS-1:0] input_cancel_i,
    input execution_contexts_t contexts_i,
    input rob_banks_t banks_i,
    input logic recovery_fire_i,
    input recovery_t recovery_i,

    output logic [INPUT_RECORDS-1:0] result_valid_o,
    input logic [INPUT_RECORDS-1:0] result_ready_i,
    output execution_results_t result_o,
    output logic [NUM_BRANCH_UNITS-1:0] resolution_valid_o,
    input logic [NUM_BRANCH_UNITS-1:0] resolution_ready_i,
    output rob_resolution_t [NUM_BRANCH_UNITS-1:0] resolution_o,
    output logic [NUM_AGUS-1:0] memory_valid_o,
    input logic [NUM_AGUS-1:0] memory_ready_i,
    output memory_request_t [NUM_AGUS-1:0] memory_o,

    output logic head_valid_o,
    input logic head_ready_i,
    output execution_input_t head_o,
    output logic head_cancel_o,
    input logic head_result_valid_i,
    output logic head_result_ready_o,
    input execution_result_t head_result_i
);
    logic [INPUT_RECORDS-1:0] cancel_input;

    /* verilator lint_off UNUSEDSIGNAL */
    function automatic logic live(work_ref_t owner);
        rob_entry_t entry;
        entry = banks_i[bank_of(int'(owner.parent.index))][row_of(int'(owner.parent.index))];
        return work_matches(entry, owner) && !entry.fault.recorded
            && !(recovery_fire_i && killed(recovery_i, owner.instr_id));
    endfunction
    /* verilator lint_on UNUSEDSIGNAL */

    // Accepted faults suppress new scheduler handoff on the same edge. Active
    // registered work is cancelled by the updated ROB before it can publish a
    // later result. Result/fault bank arbitration is authoritative at acceptance.
    for (genvar d = 0; d < INPUT_RECORDS; d++) begin : g_input_cancel
        assign cancel_input[d] = input_cancel_i[d] || !live(input_i[d].work);
    end

    for (genvar d = 0; d < NUM_INT_ALUS; d++) begin : g_alu
        execution_input_t active;
        eisoc_int_alu u_alu(
            .clk_i, .rst_ni, .input_valid_i(input_valid_i[d]), .input_ready_o(input_ready_o[d]),
            .input_i(input_i[d]), .input_cancel_i(cancel_input[d]),
            .active_cancel_i(!live(active.work)), .result_cancel_i(!live(result_o[d].completion.work)),
            .result_valid_o(result_valid_o[d]), .result_ready_i(result_ready_i[d]), .result_o(result_o[d]),
            .active_o(active)
        );
        /* verilator lint_off UNUSEDSIGNAL */
        logic unused_active;
        assign unused_active = ^active;
        /* verilator lint_on UNUSEDSIGNAL */
    end

    for (genvar unit_index = 0; unit_index < NUM_BRANCH_UNITS; unit_index++) begin : g_branch
        localparam int D = BRANCH_BASE + unit_index;
        execution_input_t active;
        eisoc_branch_unit u_branch(
            .clk_i, .rst_ni, .input_valid_i(input_valid_i[D]), .input_ready_o(input_ready_o[D]),
            .input_i(input_i[D]), .input_cancel_i(cancel_input[D]), .active_o(active),
            .active_cancel_i(!live(active.work)), .result_cancel_i(!live(result_o[D].completion.work)),
            .resolution_cancel_i(!live(resolution_o[unit_index].work)),
            .result_valid_o(result_valid_o[D]), .result_ready_i(result_ready_i[D]), .result_o(result_o[D]),
            .resolution_valid_o(resolution_valid_o[unit_index]), .resolution_ready_i(resolution_ready_i[unit_index]),
            .resolution_o(resolution_o[unit_index])
        );
        /* verilator lint_off UNUSEDSIGNAL */
        logic unused_active;
        assign unused_active = ^active;
        /* verilator lint_on UNUSEDSIGNAL */
    end

    for (genvar unit_index = 0; unit_index < NUM_INT_MUL; unit_index++) begin : g_mul
        localparam int D = MUL_BASE + unit_index;
        logic [3:0] occupied, cancel;
        work_ref_t [3:0] owners;
        for (genvar stage = 0; stage < 4; stage++) begin : g_cancel
            assign cancel[stage] = occupied[stage] && !live(owners[stage]);
        end
        eisoc_int_mul u_mul(
            .clk_i, .rst_ni, .input_valid_i(input_valid_i[D]), .input_ready_o(input_ready_o[D]),
            .input_i(input_i[D]), .input_cancel_i(cancel_input[D]), .cancel_i(cancel),
            .occupied_o(occupied), .owners_o(owners),
            .result_valid_o(result_valid_o[D]), .result_ready_i(result_ready_i[D]), .result_o(result_o[D])
        );
    end

    for (genvar unit_index = 0; unit_index < NUM_INT_DIV; unit_index++) begin : g_div
        localparam int D = DIV_BASE + unit_index;
        logic occupied;
        execution_input_t owner;
        eisoc_int_div u_div(
            .clk_i, .rst_ni, .input_valid_i(input_valid_i[D]), .input_ready_o(input_ready_o[D]),
            .input_i(input_i[D]), .input_cancel_i(cancel_input[D]), .cancel_i(occupied && !live(owner.work)),
            .occupied_o(occupied), .owner_o(owner),
            .result_valid_o(result_valid_o[D]), .result_ready_i(result_ready_i[D]), .result_o(result_o[D])
        );
        /* verilator lint_off UNUSEDSIGNAL */
        logic unused_owner;
        assign unused_owner = ^owner;
        /* verilator lint_on UNUSEDSIGNAL */
    end

    for (genvar unit_index = 0; unit_index < NUM_FP_FMA; unit_index++) begin : g_fp
        localparam int D = FP_BASE + unit_index;
        logic [5:0] occupied, cancel;
        work_ref_t [5:0] owners;
        for (genvar stage = 0; stage < 6; stage++) begin : g_cancel
            assign cancel[stage] = occupied[stage] && !live(owners[stage]);
        end
        eisoc_fp_unit u_fp(
            .clk_i, .rst_ni, .input_valid_i(input_valid_i[D]), .input_ready_o(input_ready_o[D]),
            .input_i(input_i[D]), .context_i(contexts_i[input_i[D].work.parent.index]),
            .input_cancel_i(cancel_input[D]), .cancel_i(cancel), .occupied_o(occupied), .owners_o(owners),
            .result_valid_o(result_valid_o[D]), .result_ready_i(result_ready_i[D]), .result_o(result_o[D])
        );
    end

    for (genvar unit_index = 0; unit_index < NUM_FP_DIV_SQRT; unit_index++) begin : g_fp_div
        localparam int D = FPDIV_BASE + unit_index;
        logic occupied;
        execution_input_t owner;
        eisoc_fp_div_sqrt u_fp_div(
            .clk_i, .rst_ni, .input_valid_i(input_valid_i[D]), .input_ready_o(input_ready_o[D]),
            .input_i(input_i[D]), .context_i(contexts_i[input_i[D].work.parent.index]),
            .input_cancel_i(cancel_input[D]), .cancel_i(occupied && !live(owner.work)),
            .occupied_o(occupied), .owner_o(owner),
            .result_valid_o(result_valid_o[D]), .result_ready_i(result_ready_i[D]), .result_o(result_o[D])
        );
        /* verilator lint_off UNUSEDSIGNAL */
        logic unused_owner;
        assign unused_owner = ^owner;
        /* verilator lint_on UNUSEDSIGNAL */
    end

    for (genvar unit_index = 0; unit_index < NUM_AGUS; unit_index++) begin : g_agu
        localparam int D = AGU_BASE + unit_index;
        execution_input_t active;
        eisoc_agu u_agu(
            .clk_i, .rst_ni, .input_valid_i(input_valid_i[D]), .input_ready_o(input_ready_o[D]),
            .input_i(input_i[D]), .input_cancel_i(cancel_input[D]), .active_o(active),
            .active_cancel_i(!live(active.work)), .result_cancel_i(!live(result_o[D].completion.work)),
            .memory_cancel_i(!live(memory_o[unit_index].owner)),
            .result_valid_o(result_valid_o[D]), .result_ready_i(result_ready_i[D]), .result_o(result_o[D]),
            .memory_valid_o(memory_valid_o[unit_index]), .memory_ready_i(memory_ready_i[unit_index]),
            .memory_o(memory_o[unit_index])
        );
        /* verilator lint_off UNUSEDSIGNAL */
        logic unused_active;
        assign unused_active = ^active;
        /* verilator lint_on UNUSEDSIGNAL */
    end

    assign head_valid_o = input_valid_i[HEAD_BASE] && !cancel_input[HEAD_BASE];
    assign head_o = input_i[HEAD_BASE];
    assign head_cancel_o = input_cancel_i[HEAD_BASE];
    assign input_ready_o[HEAD_BASE] = head_ready_i && !cancel_input[HEAD_BASE];
    assign result_valid_o[HEAD_BASE] = head_result_valid_i;
    assign result_o[HEAD_BASE] = head_result_i;
    assign head_result_ready_o = result_ready_i[HEAD_BASE];

    initial assert (NUM_CSR_UNITS == 1) else $fatal(1, "EX singleton head service required");
endmodule

`default_nettype wire
