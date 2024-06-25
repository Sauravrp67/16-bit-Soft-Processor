`default_nettype none

module tb_agu;
    import eisoc_config_pkg::*;
    import eisoc_types_pkg::*;
    import eisoc_isa_pkg::*;
    import eisoc_decode_pkg::*;
    import eisoc_issue_pkg::*;
    import eisoc_execution_pkg::*;

    logic clk_i, rst_ni, input_valid_i, input_ready_o, input_cancel_i;
    logic active_cancel_i, result_cancel_i, memory_cancel_i;
    logic result_valid_o, result_ready_i, memory_valid_o, memory_ready_i;
    execution_input_t input_i, active_o;
    execution_result_t result_o;
    memory_request_t memory_o;
    logic [31:0] instruction;
    family_result_t decoded;
    xlen_t immediate;
    int count;

    eisoc_agu dut(.*);
    eisoc_memory_decode u_decode(.instruction_i(instruction), .result_o(decoded));
    eisoc_imm_gen u_immediate(.instruction_i(instruction), .kind_i(decoded.instruction.immediate_kind), .immediate_o(immediate));

    task automatic tick();
        #3; clk_i = 1;
        #3; clk_i = 0;
        #1;
    endtask

    task automatic check(bit condition, string message);
        assert (condition) else $fatal(1, "EX AGU %s vector=%0d", message, count);
    endtask

    initial begin
        string path;
        int handle, scanned;
        logic [63:0] base, data, expected_address;
        logic [7:0] expected_enable;
        logic store, atomic_operation;
        execution_result_t held_result;
        memory_request_t held_memory;

        clk_i = 0; rst_ni = 0; input_i = '0;
        input_valid_i = 0; input_cancel_i = 0;
        active_cancel_i = 0; result_cancel_i = 0; memory_cancel_i = 0;
        result_ready_i = 0; memory_ready_i = 0;
        instruction = 0; count = 0;
        tick(); rst_ni = 1;
        check($value$plusargs("vectors=%s", path), "missing reference");
        handle = $fopen(path, "r");
        check(handle != 0, "open reference");
        while (!$feof(handle)) begin
            scanned = $fscanf(handle, "%h %h %h %h %h %h %h\n", instruction, base, data,
                expected_address, expected_enable, store, atomic_operation);
            check(scanned == 7, "reference format");
            #1;
            check(decoded.matched, "applicable memory opcode decodes");
            input_i = '0;
            input_i.work.instr_id = instr_id_t'(count) + 64'd1;
            input_i.work.parent.generation = 1;
            input_i.instruction.decoded = decoded.instruction;
            input_i.instruction.decoded.immediate = immediate;
            input_i.instruction.scalar_mapping.valid = decoded.instruction.dst.valid;
            input_i.instruction.scalar_mapping.new_mapping.reg_class = decoded.instruction.dst.reg_class;
            input_i.instruction.scalar_mapping.new_mapping.index = 32;
            input_i.instruction.scalar_mapping.new_mapping.generation = 1;
            input_i.values[0] = base;
            input_i.values[1] = data;
            input_valid_i = 1;
            #1;
            check(input_ready_o, "secured AGU input");
            tick(); input_valid_i = 0;
            check(active_o == input_i, "complete active ownership");
            tick();
            check(memory_valid_o && result_valid_o, "independent preparation and execution contributions");
            check(memory_o.address == expected_address && memory_o.byte_enable == expected_enable,
                "full-width address and logical byte enables");
            check(memory_o.store_value == data && memory_o.owner == input_i.work,
                "copied store bits and work identity");
            check(memory_o.kind == (atomic_operation ? SERVICE_AMO : store ? SERVICE_STORE : SERVICE_LOAD),
                "memory operation service classification");
            check(memory_o.memory == decoded.instruction.mem_ctrl && memory_o.ordering == decoded.instruction.ordering
                && memory_o.opcode == decoded.instruction.opcode, "memory controls and atomic opcode retained");
            check(!result_o.completion.memory_complete && !result_o.completion.result_valid
                && result_o.completion.execution_done && !result_o.completion.ordered_complete,
                "AGU preparation is not LSU completion");
            held_memory = memory_o;
            held_result = result_o;
            if (count % 2 == 0) begin
                result_ready_i = 1;
                tick(); result_ready_i = 0;
                repeat (3) begin
                    check(memory_valid_o && memory_o == held_memory && !result_valid_o,
                        "execution completion cannot discard waiting memory request");
                    tick();
                end
                memory_ready_i = 1;
                tick(); memory_ready_i = 0;
            end else begin
                memory_ready_i = 1;
                tick(); memory_ready_i = 0;
                repeat (3) begin
                    check(result_valid_o && result_o == held_result && !memory_valid_o,
                        "memory request acceptance cannot discard execution contribution");
                    tick();
                end
                result_ready_i = 1;
                tick(); result_ready_i = 0;
            end
            count++;
        end
        input_valid_i = 1;
        tick(); input_valid_i = 0;
        tick();
        memory_cancel_i = 1; memory_ready_i = 1; result_cancel_i = 1;
        #1;
        check(!memory_valid_o, "cancellation wins external memory handshake");
        tick();
        memory_cancel_i = 0; memory_ready_i = 0; result_cancel_i = 0;
        check(!memory_valid_o && !result_valid_o, "cancelled preparation releases both records");
        $display("PASS AGU preparation vectors=%0d", count);
        $finish;
    end
endmodule
`default_nettype wire
