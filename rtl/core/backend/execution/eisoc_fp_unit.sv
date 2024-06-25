`default_nettype none

module eisoc_fp_unit
    import eisoc_rob_pkg::*;
    import eisoc_issue_pkg::*;
    import eisoc_execution_pkg::*;
    import eisoc_fp_pipeline_pkg::*;
(
    input  logic clk_i,
    input  logic rst_ni,

    input  logic input_valid_i,
    output logic input_ready_o,
    input  execution_input_t input_i,
    input  execution_context_t context_i,
    input  logic input_cancel_i,

    input  logic [5:0] cancel_i,
    output logic [5:0] occupied_o,
    output work_ref_t [5:0] owners_o,

    output logic result_valid_o,
    input  logic result_ready_i,
    output execution_result_t result_o
);

    logic [5:0] valid_q;
    fp_pipeline_record_t [5:0] records_q;
    logic [5:0] ready, finished;
    logic [4:0] transfer;
    logic locked_q;
    logic [2:0] selected_q;
    int selected;

    assign occupied_o = valid_q;
    for (genvar stage = 0; stage < 6; stage++) begin : g_owners
        assign owners_o[stage] = records_q[stage].input_record.work;
    end

    always_comb begin
        selected = -1;
        finished = '0;
        for (int stage = 1; stage < 6; stage++) begin
            finished[stage] = records_q[stage].terminal_stage == 3'(stage);
            if (valid_q[stage] && finished[stage]) begin
                selected = stage;
            end
        end
        if (locked_q && valid_q[selected_q]) begin
            selected = int'(selected_q);
        end

        result_valid_o = rst_ni && selected >= 0;
        result_o = '0;
        if (selected >= 0) begin
            result_o = fp_result(records_q[selected]);
        end

    end

    always_comb begin
        logic space;
        ready = '0;
        space = 1'b0;
        for (int stage = 5; stage >= 0; stage--) begin
            space = !valid_q[stage] || cancel_i[stage]
                || (finished[stage] ? (selected == stage && result_ready_i) : space);
            ready[stage] = space;
        end
        for (int stage = 0; stage < 5; stage++) begin
            transfer[stage] = valid_q[stage] && !cancel_i[stage]
                && !finished[stage] && ready[stage + 1];
        end
        input_ready_o = rst_ni && ready[0] && !input_cancel_i;
    end

    always_ff @(posedge clk_i) begin
        if (!rst_ni) begin
            valid_q <= '0;
            locked_q <= 1'b0;
            selected_q <= '0;
            for (int stage = 0; stage < 6; stage++) begin
                records_q[stage] <= '0;
            end
        end else begin
            if (result_valid_o && !result_ready_i) begin
                locked_q <= 1'b1;
                selected_q <= 3'(selected);
            end else begin
                locked_q <= 1'b0;
            end

            for (int stage = 1; stage < 6; stage++) begin
                if (ready[stage]) begin
                    valid_q[stage] <= transfer[stage - 1];
                    if (transfer[stage - 1]) begin
                        records_q[stage] <= fp_step(records_q[stage - 1], stage);
                    end
                end
            end
            if (ready[0]) begin
                valid_q[0] <= input_valid_i && !input_cancel_i;
                if (input_valid_i && !input_cancel_i) begin
                    records_q[0] <= '0;
                    records_q[0].input_record <= input_i;
                    records_q[0].mode <= context_i.effective_rm_valid ? context_i.effective_rm : 3'd0;
                end
            end

            // synthesis translate_off
            if (input_valid_i && input_ready_o && input_i.instruction.decoded.fp_ctrl.uses_rounding) begin
                assert (context_i.valid && context_i.owner == input_i.work
                    && context_i.effective_rm_valid && context_i.effective_rm <= 4)
                    else $fatal(1, "EX missing captured rounding context");
            end
            // synthesis translate_on
        end
    end

    /* verilator lint_off UNUSEDSIGNAL */
    logic unused_context_fields;
    assign unused_context_fields = ^context_i;
    /* verilator lint_on UNUSEDSIGNAL */

endmodule

`default_nettype wire
