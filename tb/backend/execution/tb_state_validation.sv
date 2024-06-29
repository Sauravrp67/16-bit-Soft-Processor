`default_nettype none

module tb_state_validation;
    import eisoc_config_pkg::*;
    import eisoc_types_pkg::*;
    import eisoc_isa_pkg::*;
    import eisoc_opcode_pkg::*;
    import eisoc_frontend_pkg::*;
    import eisoc_decode_pkg::*;
    import eisoc_backend_pkg::*;
    import eisoc_rename_pkg::*;
    import eisoc_rob_pkg::*;
    import eisoc_execution_pkg::*;

    logic clk_i, rst_ni;
    rob_banks_t banks_i;
    rob_entry_t head_i;
    logic recovery_fire_i, recovery_active_i;
    recovery_t recovery_i;
    xlen_t mstatus_i;
    logic [2:0] frm_i;
    csr_ctrl_t permission_probe_o;
    logic csr_illegal_i, completion_valid_o, completion_ready_i, completion_cancel_o;
    rob_completion_t completion_o;
    execution_contexts_t contexts_o;
    int checks;

    eisoc_state_validation dut(.*);

    task automatic check(bit condition, string message);
        checks++;
        assert (condition) else $fatal(1, "EX CONTEXT %s", message);
    endtask

    task automatic tick();
        #3; clk_i = 1;
        #3; clk_i = 0;
        #1;
    endtask

    task automatic reset();
        rst_ni = 0;
        for (int bank = 0; bank < ROB_BANKS; bank++)
            for (int row = 0; row < ROB_ROWS; row++) banks_i[bank][row] = '0;
        head_i = '0;
        recovery_fire_i = 0; recovery_active_i = 0; recovery_i = '0;
        mstatus_i = 64'h2000; frm_i = 0;
        csr_illegal_i = 0; completion_ready_i = 0;
        tick(); rst_ni = 1;
    endtask

    task automatic parent(int slot, instr_id_t identity, opcode_e opcode);
        rob_entry_t entry;
        entry = '0;
        entry.occupied = 1;
        entry.live = 1;
        entry.generation = 1;
        entry.instruction.parent.index = rob_idx_t'(slot);
        entry.instruction.parent.generation = 1;
        entry.instruction.decoded.fetched.instr_id = identity;
        entry.instruction.decoded.fetched.pc = 64'h1_80000002;
        entry.instruction.decoded.fetched.raw = 32'hdeadbeef;
        entry.instruction.decoded.opcode = opcode;
        entry.required.validation = 1;
        if (opcode == OP_FADD_D) begin
            entry.instruction.decoded.exec_class = EXEC_FP;
            entry.instruction.decoded.state_dependencies.fs = 1;
            entry.instruction.decoded.state_dependencies.frm = 1;
            entry.instruction.decoded.fp_ctrl.uses_rounding = 1;
            entry.instruction.decoded.fp_ctrl.rounding_mode = 7;
        end
        banks_i[bank_of(slot)][row_of(slot)] = entry;
    endtask

    initial begin
        rob_completion_t retained;
        execution_context_t captured;
        bit expected_valid, conflict;
        instr_id_t expected_identity;
        /* verilator lint_off UNUSEDSIGNAL */
        rob_entry_t candidate, csr_writer;
        /* verilator lint_on UNUSEDSIGNAL */

        clk_i = 0; checks = 0;
        reset();
        parent(0, 10, OP_CSRRW);
        banks_i[0][0].instruction.decoded.csr_ctrl.valid = 1;
        banks_i[0][0].instruction.decoded.csr_ctrl.write_intent = 1;
        banks_i[0][0].required.validation = 0;
        head_i = banks_i[0][0];
        parent(1, 20, OP_FADD_D);
        frm_i = 1;
        repeat (19) begin
            tick();
            check(!completion_valid_o && !contexts_o[1].valid,
                "older conflicting CSR writer interlocks validation");
        end
        banks_i[0][0].live = 0;
        frm_i = 4;
        tick();
        check(completion_valid_o && !completion_o.fault.recorded && contexts_o[1].valid
            && contexts_o[1].effective_rm == 4, "capture post-retirement dynamic rounding");
        retained = completion_o;
        captured = contexts_o[1];
        frm_i = 0;
        repeat (17) begin
            check(completion_valid_o && completion_o == retained && contexts_o[1] == captured,
                "captured context and validation payload stable under stalls");
            tick();
        end
        recovery_active_i = 1;
        repeat (5) begin
            #1;
            check(completion_valid_o && completion_o == retained && !completion_cancel_o,
                "surviving published validation offer remains stable during reconstruction");
            tick();
        end
        recovery_active_i = 0;
        completion_ready_i = 1;
        tick(); completion_ready_i = 0;
        banks_i[bank_of(1)][row_of(1)].satisfied.validation = 1;
        repeat (3) tick();
        check(!completion_valid_o && contexts_o[1] == captured, "no duplicate validation after acceptance");
        recovery_i = '{cause:REC_REPLAY, scope:REC_ARCHITECTURAL, boundary_valid:1'b1,
            boundary:64'd20, boundary_inclusive:1'b1, redirect_valid:1'b0, redirect_pc:'0};
        recovery_fire_i = 1;
        tick();
        check(!contexts_o[1].valid, "killed owner releases captured context");

        // Both static reserved rounding modes and dynamic reserved frm fault.
        for (int mode = 0; mode < 8; mode++) begin
            reset(); parent(0, 30, OP_FADD_D);
            frm_i = 3'(mode);
            tick();
            check(completion_valid_o && completion_o.state_validation_complete,
                "validation produces independent state contribution");
            check(completion_o.fault.recorded == (mode > 4), "dynamic reserved rounding semantics");
            if (mode > 4) check(completion_o.fault.cause == 2 && completion_o.fault.selection_complete
                && completion_o.fault.state_complete && completion_o.fault.trap_value == 64'hdeadbeef,
                "illegal rounding retains exact fault evidence");
        end
        reset(); parent(0, 40, OP_FADD_D);
        banks_i[0][0].instruction.decoded.fp_ctrl.rounding_mode = 0;
        frm_i = 7;
        tick();
        check(!completion_o.fault.recorded && contexts_o[0].effective_rm == 0,
            "static rounding does not consume reserved frm");
        reset(); parent(0, 50, OP_FADD_D); mstatus_i = 0;
        tick();
        check(completion_o.fault.recorded && !contexts_o[0].fp_enabled,
            "FS off suppresses FP execution eligibility");

        reset(); parent(1, 60, OP_CSRRS);
        banks_i[bank_of(1)][row_of(1)].instruction.decoded.csr_ctrl.valid = 1;
        banks_i[bank_of(1)][row_of(1)].instruction.decoded.csr_ctrl.address = 12'h300;
        tick();
        check(!completion_valid_o && !permission_probe_o.valid, "CSR permission service requires actual head");
        head_i = banks_i[bank_of(1)][row_of(1)];
        csr_illegal_i = 1;
        #1;
        check(permission_probe_o.valid && permission_probe_o.address == 12'h300,
            "CSR probe preserves request address");
        tick();
        check(completion_o.fault.recorded && completion_o.fault.cause == 2,
            "CSR permission failure becomes precise validation fault");
        for (int system_op = 0; system_op < 2; system_op++) begin
            reset(); parent(0, 70, system_op == 0 ? OP_ECALL : OP_EBREAK);
            tick();
            check(completion_o.fault.recorded && completion_o.fault.state_complete
                && completion_o.fault.cause == (system_op == 0 ? 64'd11 : 64'd3)
                && completion_o.fault.trap_value == (system_op == 0 ? 64'd0 : 64'h1_80000002),
                "ECALL and EBREAK precise selected M-mode fault");
        end
        // Independently scan every possible older writer for each candidate.
        // Permuting slots separates age ordering from physical ROB placement.
        for (int trial = 0; trial < 256; trial++) begin
            reset();
            for (int slot = 0; slot < ROB_ENTRIES; slot++) begin
                parent(slot, 64'(int'(1000 + ((slot * 17 + trial * 13) % ROB_ENTRIES))), OP_FADD_D);
                banks_i[bank_of(slot)][row_of(slot)].live = (slot * 3 + trial) % 5 != 0;
                banks_i[bank_of(slot)][row_of(slot)].satisfied.validation = (slot + trial) % 11 == 0;
                banks_i[bank_of(slot)][row_of(slot)].instruction.decoded.vec_ctrl.valid = (slot + trial) % 13 == 0;
                if (trial % 4 != 0 && (slot + trial) % 7 == 0) begin
                    banks_i[bank_of(slot)][row_of(slot)].instruction.decoded.csr_ctrl.valid = 1;
                    banks_i[bank_of(slot)][row_of(slot)].instruction.decoded.csr_ctrl.write_intent = 1;
                    banks_i[bank_of(slot)][row_of(slot)].required.validation = 0;
                end
            end
            expected_valid = 0;
            expected_identity = '1;
            for (int slot = 0; slot < ROB_ENTRIES; slot++) begin
                candidate = banks_i[bank_of(slot)][row_of(slot)];
                conflict = 0;
                for (int previous = 0; previous < ROB_ENTRIES; previous++) begin
                    csr_writer = banks_i[bank_of(previous)][row_of(previous)];
                    if (csr_writer.live && csr_writer.instruction.decoded.csr_ctrl.valid
                        && csr_writer.instruction.decoded.csr_ctrl.write_intent
                        && csr_writer.instruction.decoded.fetched.instr_id < candidate.instruction.decoded.fetched.instr_id)
                        conflict = 1;
                end
                if (candidate.live && candidate.required.validation && !candidate.satisfied.validation
                    && !candidate.instruction.decoded.vec_ctrl.valid && !conflict
                    && (!expected_valid || candidate.instruction.decoded.fetched.instr_id < expected_identity)) begin
                    expected_valid = 1;
                    expected_identity = candidate.instruction.decoded.fetched.instr_id;
                end
            end
            tick();
            check(completion_valid_o == expected_valid, "linear interlock matches independent pairwise eligibility");
            if (expected_valid)
                check(completion_o.work.instr_id == expected_identity,
                    "linear interlock selects oldest eligible identity across permuted slots");
        end
        $display("PASS state validation checks=%0d", checks);
        $finish;
    end

    /* verilator lint_off UNUSEDSIGNAL */
    logic unused_observers;
    assign unused_observers = ^{permission_probe_o, contexts_o};
    /* verilator lint_on UNUSEDSIGNAL */
endmodule
`default_nettype wire
