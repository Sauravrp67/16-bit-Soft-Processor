`default_nettype none

module tb_architectural_commit;
    import eisoc_config_pkg::*;
    import eisoc_types_pkg::*;
    import eisoc_isa_pkg::*;
    import eisoc_opcode_pkg::*;
    import eisoc_decode_pkg::*;
    import eisoc_frontend_integration_pkg::*;
    import eisoc_backend_pkg::*;
    import eisoc_rename_pkg::*;
    import eisoc_rob_pkg::*;
    import eisoc_execution_pkg::*;

    logic clk_i, rst_ni;
    pc_t reset_pc_i;
    rob_head_bundle_t heads_i;
    parent_effects_t parent_effects_i;
    logic [ROB_ENTRIES-1:0] effect_complete_i;
    logic block_i, synchronization_capacity_i;
    retire_count_t effects_capacity_o, final_count_i;
    logic [COMMIT_WIDTH-1:0] publication_o;
    retirement_effects_t effects_o;
    logic [ROB_ENTRIES-1:0] retired_rows_o;
    logic synchronization_valid_o, synchronization_publish_o;
    parent_effect_t synchronization_o;
    logic trap_publish_i;
    pc_t trap_target_i, committed_next_pc_o;
    csr_ctrl_t request;
    /* verilator lint_off UNUSEDSIGNAL */
    prepared_csr_t prepared;
    /* verilator lint_on UNUSEDSIGNAL */
    logic illegal;
    architectural_event_t trap;
    /* verilator lint_off UNUSEDSIGNAL */
    xlen_t status, mie, mip, mtvec, mepc, cycles, instret;
    logic [2:0] frm;
    logic [4:0] flags;
    logic [PMP_ENTRIES-1:0][7:0] pmpcfg;
    logic [PMP_ENTRIES-1:0][PADDR_WIDTH-3:0] pmpaddr;
    /* verilator lint_on UNUSEDSIGNAL */
    int checks, seed, rng;
    xlen_t expected_instret;
    pc_t expected_pc;
    logic [4:0] expected_flags;

    eisoc_commit dut(.*);
    eisoc_csr_file u_csr(
        .clk_i, .rst_ni, .request_i(request), .source_i(64'd0), .time_i(64'd0),
        .external_pending_i(1'b0), .timer_pending_i(1'b0), .prepared_o(prepared), .illegal_o(illegal),
        .retirement_i(publication_o), .effects_i(effects_o), .trap_publish_i, .trap_i(trap),
        .mstatus_o(status), .mie_o(mie), .mip_o(mip), .mtvec_o(mtvec), .mepc_o(mepc),
        .frm_o(frm), .fflags_o(flags), .cycle_o(cycles), .instret_o(instret), .pmpcfg_o(pmpcfg), .pmpaddr_o(pmpaddr)
    );

    function automatic int unsigned random_word();
        rng ^= rng << 13; rng ^= rng >> 17; rng ^= rng << 5;
        return unsigned'(rng);
    endfunction

    task automatic check(bit condition, string message);
        checks++;
        assert (condition) else $fatal(1, "CM COMMIT %s", message);
    endtask

    task automatic tick();
        #3; clk_i = 1;
        #3; clk_i = 0;
        #1;
    endtask

    task automatic entries(int ordinal);
        for (int lane = 0; lane < COMMIT_WIDTH; lane++) begin
            heads_i[lane] = '0;
            heads_i[lane].occupied = 1;
            heads_i[lane].live = 1;
            heads_i[lane].generation = 1;
            heads_i[lane].instruction.parent.index = rob_idx_t'(lane);
            heads_i[lane].instruction.parent.generation = 1;
            heads_i[lane].instruction.decoded.fetched.instr_id = instr_id_t'(ordinal) + instr_id_t'(lane);
            heads_i[lane].instruction.decoded.exec_class = EXEC_INT;
            parent_effects_i[lane] = '0;
            parent_effects_i[lane].allocated = 1;
            parent_effects_i[lane].owner = initial_work(heads_i[lane].instruction);
            parent_effects_i[lane].payload.present[EFFECT_NEXT_PC] = 1;
            parent_effects_i[lane].payload.next_pc = 64'h1_80000000 + 64'(ordinal) * 4 + 64'(lane) * 2;
            parent_effects_i[lane].payload.present[EFFECT_FLAGS] = 1;
            parent_effects_i[lane].payload.fflags = 5'(random_word());
        end
        effect_complete_i = '1;
    endtask

    initial begin
        int eligible, accepted;
        logic [COMMIT_WIDTH-1:0] expected_mask;
        logic [ROB_ENTRIES-1:0] expected_rows;

        clk_i = 0; rst_ni = 0;
        checks = 0; seed = 1;
        if ($value$plusargs("seed=%d", seed)) begin end
        rng = seed;
        reset_pc_i = 64'h80000000;
        final_count_i = 0; block_i = 0; synchronization_capacity_i = 1;
        trap_publish_i = 0; trap_target_i = 0; trap = '0; request = '0;
        for (int row = 0; row < ROB_ENTRIES; row++) parent_effects_i[row] = '0;
        for (int lane = 0; lane < COMMIT_WIDTH; lane++) heads_i[lane] = '0;
        effect_complete_i = '0;
        expected_instret = 0; expected_pc = reset_pc_i; expected_flags = 0;
        tick(); rst_ni = 1;
        check(committed_next_pc_o == expected_pc && instret == 0 && flags == 0, "architectural reset");
        // Enable FP state through a legal singleton mstatus retirement first.
        entries(0);
        heads_i[0].instruction.decoded.exec_class = EXEC_SYS;
        parent_effects_i[0].payload.present = '0;
        parent_effects_i[0].payload.present[EFFECT_NEXT_PC] = 1;
        parent_effects_i[0].payload.present[EFFECT_CSR] = 1;
        parent_effects_i[0].payload.csr.valid = 1;
        parent_effects_i[0].payload.csr.permission_ok = 1;
        parent_effects_i[0].payload.csr.warl_applied = 1;
        parent_effects_i[0].payload.csr.address = 12'h300;
        parent_effects_i[0].payload.csr.write_intent = 1;
        parent_effects_i[0].payload.csr.prepared_value = 64'h3800;
        final_count_i = 1;
        #1;
        check(publication_o[0] && $countones(publication_o) == 1,
            "common final acceptance publishes exactly F owners");
        expected_instret = 1;
        expected_pc = parent_effects_i[0].payload.next_pc;
        tick(); final_count_i = 0;
        check(status[14:13] == 1, "FP state enabled by retired CSR");
        for (int step = 0; step < 10000; step++) begin
            entries(step * COMMIT_WIDTH);
            eligible = int'(random_word() % (COMMIT_WIDTH + 1));
            if (eligible < COMMIT_WIDTH) effect_complete_i[eligible] = 0;
            block_i = step % 31 == 0;
            if (block_i) eligible = 0;
            #1;
            check(int'(effects_capacity_o) == eligible, "oldest contiguous prepared effect prefix");
            accepted = int'(random_word() % unsigned'(eligible + 1));
            final_count_i = retire_count_t'(accepted);
            expected_mask = '0; expected_rows = '0;
            for (int lane = 0; lane < accepted; lane++) begin
                expected_mask[lane] = 1;
                expected_rows[lane] = 1;
                expected_flags |= parent_effects_i[lane].payload.fflags;
                expected_pc = parent_effects_i[lane].payload.next_pc;
            end
            expected_instret += 64'(accepted);
            #1;
            check(publication_o == expected_mask && retired_rows_o == expected_rows,
                "common final acceptance publishes exactly F owners");
            tick(); final_count_i = 0;
            check(flags == expected_flags && instret == expected_instret && committed_next_pc_o == expected_pc,
                "only final retirement folds flags counters and actual next PC");
        end
        block_i = 0;
        entries(100000);
        heads_i[0].instruction.decoded.exec_class = EXEC_SYS;
        parent_effects_i[0].payload.present = '0;
        parent_effects_i[0].payload.present[EFFECT_NEXT_PC] = 1;
        parent_effects_i[0].payload.present[EFFECT_CSR] = 1;
        parent_effects_i[0].payload.csr.valid = 1;
        parent_effects_i[0].payload.csr.permission_ok = 1;
        parent_effects_i[0].payload.csr.warl_applied = 1;
        parent_effects_i[0].payload.csr.address = 12'h001;
        parent_effects_i[0].payload.csr.write_intent = 1;
        parent_effects_i[0].payload.csr.prepared_value = 0;
        repeat (23) begin
            #1;
            check(effects_capacity_o == 1 && flags == expected_flags && instret == expected_instret,
                "prepared singleton CSR has no architectural effect before F");
            tick();
        end
        final_count_i = 1;
        expected_pc = parent_effects_i[0].payload.next_pc;
        tick(); final_count_i = 0;
        expected_flags = 0; expected_instret++;
        check(flags == 0 && instret == expected_instret && committed_next_pc_o == expected_pc,
            "retired CSR write clears accrued flags in program order");

        entries(100100);
        heads_i[0].instruction.decoded.exec_class = EXEC_SYS;
        parent_effects_i[0].payload.present[EFFECT_SYSTEM] = 1;
        parent_effects_i[0].payload.system_effect.kind = SYSTEM_PMP_SYNC;
        synchronization_capacity_i = 0;
        #1;
        check(effects_capacity_o == 0 && synchronization_valid_o && !synchronization_publish_o,
            "PMP offer waits for secured recovery capacity");
        synchronization_capacity_i = 1;
        #1;
        check(effects_capacity_o == 1 && synchronization_o == parent_effects_i[0], "singleton synchronization retention");
        final_count_i = 1;
        #1;
        check(synchronization_publish_o, "PMP publication tied to final F one");
        expected_pc = parent_effects_i[0].payload.next_pc;
        expected_flags |= parent_effects_i[0].payload.fflags;
        expected_instret++;
        tick(); final_count_i = 0;
        check(flags == expected_flags && instret == expected_instret, "singleton effect conservation");

        block_i = 1;
        trap.kind = EVENT_INTERRUPT;
        trap.mepc = expected_pc;
        trap.cause = 64'h800000000000000b;
        trap.status_mask = 64'h88;
        trap.status_value = 0;
        trap_target_i = 64'h2_80000100;
        trap_publish_i = 1;
        tick(); trap_publish_i = 0;
        check(committed_next_pc_o == trap_target_i && mepc == expected_pc && instret == expected_instret,
            "trap F zero updates committed target and precise mepc without retirement");
        check(!illegal && !prepared.valid && frm == 0, "inactive CSR preparation is inert");
        $display("PASS architectural commit checks=%0d retired=%0d seed=%0d", checks, expected_instret, seed);
        $finish;
    end
endmodule
`default_nettype wire
