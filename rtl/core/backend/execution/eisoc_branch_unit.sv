`default_nettype none

module eisoc_branch_unit
    import eisoc_types_pkg::*;
    import eisoc_isa_pkg::*;
    import eisoc_opcode_pkg::*;
    import eisoc_rob_pkg::*;
    import eisoc_issue_pkg::*;
    import eisoc_execution_pkg::*;
(
    input  logic clk_i,
    input  logic rst_ni,

    input  logic input_valid_i,
    output logic input_ready_o,
    input  execution_input_t input_i,
    input  logic input_cancel_i,

    input  logic active_cancel_i,
    input  logic result_cancel_i,
    input  logic resolution_cancel_i,
    output execution_input_t active_o,

    output logic result_valid_o,
    input  logic result_ready_i,
    output execution_result_t result_o,

    output logic resolution_valid_o,
    input  logic resolution_ready_i,
    output rob_resolution_t resolution_o
);

    logic active_valid_q, result_valid_q, resolution_valid_q;
    execution_input_t active_q;
    execution_result_t result_q, calculated;
    rob_resolution_t resolution_q, calculated_resolution;
    logic result_space, resolution_space, transfer;
    logic taken;
    pc_t fallthrough, base, target;

    assign active_o = active_q;
    assign result_o = result_q;
    assign resolution_o = resolution_q;
    // A recovery-edge report may drain; authoritative acceptance rejects killed work.
    // Cancellation clears this retained record at the edge without a ready/valid loop.
    assign result_valid_o = rst_ni && result_valid_q;
    assign resolution_valid_o = rst_ni && resolution_valid_q && !resolution_cancel_i;
    assign result_space = !result_valid_q || result_ready_i || result_cancel_i;
    assign resolution_space = !resolution_valid_q || resolution_ready_i || resolution_cancel_i;
    assign transfer = active_valid_q && !active_cancel_i && result_space && resolution_space;
    assign input_ready_o = rst_ni && !input_cancel_i
        && (!active_valid_q || active_cancel_i || transfer);

    always_comb begin
        fallthrough = active_q.instruction.decoded.fetched.pc
            + 64'(instr_length_bytes(active_q.instruction.decoded.fetched.length));
        base = active_q.instruction.decoded.opcode == OP_JALR
            ? active_q.values[0] : active_q.instruction.decoded.fetched.pc;
        target = base + active_q.instruction.decoded.immediate;
        if (active_q.instruction.decoded.opcode == OP_JALR) begin
            target[0] = 1'b0;
        end

        case (active_q.instruction.decoded.opcode)
            OP_BEQ: taken = active_q.values[0] == active_q.values[1];
            OP_BNE: taken = active_q.values[0] != active_q.values[1];
            OP_BLT: taken = $signed(active_q.values[0]) < $signed(active_q.values[1]);
            OP_BGE: taken = $signed(active_q.values[0]) >= $signed(active_q.values[1]);
            OP_BLTU: taken = active_q.values[0] < active_q.values[1];
            OP_BGEU: taken = active_q.values[0] >= active_q.values[1];
            OP_JAL, OP_JALR: taken = 1'b1;
            default: taken = 1'b0;
        endcase

        calculated = ordinary_result(active_q);
        calculated.completion.result_value = fallthrough;
        calculated_resolution = '0;
        calculated_resolution.work = active_q.work;
        calculated_resolution.actual_taken = taken;
        calculated_resolution.actual_target = target;
        calculated_resolution.actual_next_pc = taken ? target : fallthrough;
    end

    always_ff @(posedge clk_i) begin
        if (!rst_ni) begin
            active_valid_q <= 1'b0;
            result_valid_q <= 1'b0;
            resolution_valid_q <= 1'b0;
            active_q <= '0;
            result_q <= '0;
            resolution_q <= '0;
        end else begin
            if (result_ready_i || result_cancel_i) begin
                result_valid_q <= 1'b0;
            end
            if (resolution_ready_i || resolution_cancel_i) begin
                resolution_valid_q <= 1'b0;
            end
            if (active_cancel_i || transfer) begin
                active_valid_q <= 1'b0;
            end
            if (transfer) begin
                result_q <= calculated;
                result_valid_q <= 1'b1;
                resolution_q <= calculated_resolution;
                resolution_valid_q <= 1'b1;
            end
            if (input_valid_i && input_ready_o) begin
                active_q <= input_i;
                active_valid_q <= 1'b1;
            end
        end
    end

endmodule

`default_nettype wire
