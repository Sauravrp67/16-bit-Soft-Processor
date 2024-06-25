`default_nettype none

module eisoc_agu
    import eisoc_types_pkg::*;
    import eisoc_isa_pkg::*;
    import eisoc_decode_pkg::*;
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
    input  logic memory_cancel_i,
    output execution_input_t active_o,

    output logic result_valid_o,
    input  logic result_ready_i,
    output execution_result_t result_o,

    output logic memory_valid_o,
    input  logic memory_ready_i,
    output memory_request_t memory_o
);

    logic active_valid_q, result_valid_q, memory_valid_q;
    execution_input_t active_q;
    execution_result_t result_q, calculated_result;
    memory_request_t memory_q, calculated_memory;
    logic result_space, memory_space, transfer;

    assign active_o = active_q;
    assign result_o = result_q;
    assign memory_o = memory_q;
    // A recovery-edge report may drain; authoritative acceptance rejects killed work.
    // Cancellation clears this retained record at the edge without a ready/valid loop.
    assign result_valid_o = rst_ni && result_valid_q;
    assign memory_valid_o = rst_ni && memory_valid_q && !memory_cancel_i;
    assign result_space = !result_valid_q || result_ready_i || result_cancel_i;
    assign memory_space = !memory_valid_q || memory_ready_i || memory_cancel_i;
    assign transfer = active_valid_q && !active_cancel_i && result_space && memory_space;
    assign input_ready_o = rst_ni && !input_cancel_i
        && (!active_valid_q || active_cancel_i || transfer);

    always_comb begin
        calculated_result = ordinary_result(active_q);
        calculated_result.completion.result_valid = 1'b0;
        calculated_memory = '0;
        calculated_memory.owner = active_q.work;
        calculated_memory.kind = active_q.instruction.decoded.mem_ctrl.atomic
            ? SERVICE_AMO : (active_q.instruction.decoded.mem_ctrl.store ? SERVICE_STORE : SERVICE_LOAD);
        calculated_memory.memory = active_q.instruction.decoded.mem_ctrl;
        calculated_memory.ordering = active_q.instruction.decoded.ordering;
        calculated_memory.opcode = active_q.instruction.decoded.opcode;
        calculated_memory.address = active_q.values[0]
            + active_q.instruction.decoded.immediate;
        calculated_memory.store_value = active_q.values[1];
        calculated_memory.destination = active_q.instruction.scalar_mapping.new_mapping;
        calculated_memory.destination_valid = active_q.instruction.scalar_mapping.valid;
        calculated_memory.fp_load = active_q.instruction.decoded.dst.reg_class == REG_FP;

        // Byte enables describe logical bytes starting at address, not a bus beat.
        for (int byte_index = 0; byte_index < 8; byte_index++) begin
            calculated_memory.byte_enable[byte_index]
                = byte_index < (1 << active_q.instruction.decoded.mem_ctrl.size_log2);
        end
    end

    always_ff @(posedge clk_i) begin
        if (!rst_ni) begin
            active_valid_q <= 1'b0;
            result_valid_q <= 1'b0;
            memory_valid_q <= 1'b0;
            active_q <= '0;
            result_q <= '0;
            memory_q <= '0;
        end else begin
            if (result_ready_i || result_cancel_i) begin
                result_valid_q <= 1'b0;
            end
            if (memory_ready_i || memory_cancel_i) begin
                memory_valid_q <= 1'b0;
            end
            if (active_cancel_i || transfer) begin
                active_valid_q <= 1'b0;
            end
            if (transfer) begin
                result_q <= calculated_result;
                result_valid_q <= 1'b1;
                memory_q <= calculated_memory;
                memory_valid_q <= 1'b1;
            end
            if (input_valid_i && input_ready_o) begin
                active_q <= input_i;
                active_valid_q <= 1'b1;
            end
        end
    end

endmodule

`default_nettype wire
