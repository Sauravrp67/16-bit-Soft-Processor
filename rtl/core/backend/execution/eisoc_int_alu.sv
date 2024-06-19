`default_nettype none

module eisoc_int_alu
    import eisoc_config_pkg::*;
    import eisoc_types_pkg::*;
    import eisoc_isa_pkg::*;
    import eisoc_opcode_pkg::*;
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

    output logic result_valid_o,
    input  logic result_ready_i,
    output execution_result_t result_o,
    output execution_input_t active_o
);

    logic active_valid_q;
    execution_input_t active_q;
    logic result_valid_q;
    execution_result_t result_q;

    logic result_space;
    logic transfer;
    execution_result_t calculated;
    xlen_t a, b, value;
    logic [31:0] word_value;
    logic [5:0] shift;
    logic [4:0] word_shift;

    assign active_o = active_q;
    assign result_o = result_q;
    // A recovery-edge report may drain; authoritative acceptance rejects killed work.
    // Cancellation clears this retained record at the edge without a ready/valid loop.
    assign result_valid_o = rst_ni && result_valid_q;
    assign result_space = !result_valid_q || result_ready_i || result_cancel_i;
    assign transfer = active_valid_q && !active_cancel_i && result_space;
    assign input_ready_o = rst_ni && !input_cancel_i
        && (!active_valid_q || active_cancel_i || transfer);

    always_comb begin
        a = active_q.values[0];
        b = active_q.instruction.decoded.immediate_kind == IMM_NONE
            ? active_q.values[1] : active_q.instruction.decoded.immediate;
        shift = b[5:0];
        word_shift = b[4:0];
        value = '0;
        word_value = '0;
        calculated = ordinary_result(active_q);

        case (active_q.instruction.decoded.opcode)
            OP_ADD, OP_ADDI: value = a + b;
            OP_SUB: value = a - b;
            OP_AND, OP_ANDI: value = a & b;
            OP_OR, OP_ORI: value = a | b;
            OP_XOR, OP_XORI: value = a ^ b;
            OP_SLT, OP_SLTI: value = {63'b0, $signed(a) < $signed(b)};
            OP_SLTU, OP_SLTIU: value = {63'b0, a < b};
            OP_SLL, OP_SLLI: value = a << shift;
            OP_SRL, OP_SRLI: value = a >> shift;
            OP_SRA, OP_SRAI: value = $unsigned($signed(a) >>> shift);
            OP_LUI: value = active_q.instruction.decoded.immediate;
            OP_AUIPC: value = active_q.instruction.decoded.fetched.pc
                + active_q.instruction.decoded.immediate;
            OP_ADDW, OP_ADDIW: word_value = a[31:0] + b[31:0];
            OP_SUBW: word_value = a[31:0] - b[31:0];
            OP_SLLW, OP_SLLIW: word_value = a[31:0] << word_shift;
            OP_SRLW, OP_SRLIW: word_value = a[31:0] >> word_shift;
            OP_SRAW, OP_SRAIW: word_value = $unsigned($signed(a[31:0]) >>> word_shift);
            default: value = '0;
        endcase

        if (active_q.instruction.decoded.int_ctrl.word_op) begin
            value = {{32{word_value[31]}}, word_value};
        end

        calculated.completion.result_value = value;
    end

    always_ff @(posedge clk_i) begin
        if (!rst_ni) begin
            active_valid_q <= 1'b0;
            active_q <= '0;
            result_valid_q <= 1'b0;
            result_q <= '0;
        end else begin
            if (result_ready_i || result_cancel_i) begin
                result_valid_q <= 1'b0;
            end
            if (active_cancel_i || transfer) begin
                active_valid_q <= 1'b0;
            end
            if (transfer) begin
                result_q <= calculated;
                result_valid_q <= 1'b1;
            end
            if (input_valid_i && input_ready_o) begin
                active_q <= input_i;
                active_valid_q <= 1'b1;
            end
        end
    end

endmodule

`default_nettype wire
