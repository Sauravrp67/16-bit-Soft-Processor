`default_nettype none
module tb_core_scalar;
    import eisoc_config_pkg::*;
    import eisoc_types_pkg::*;
    import eisoc_isa_pkg::*;
    import eisoc_opcode_pkg::*;
    import eisoc_frontend_pkg::*;
    import eisoc_decode_pkg::*;
    import eisoc_fetch_pkg::*;
    import eisoc_predictor_pkg::*;
    import eisoc_frontend_integration_pkg::*;
    import eisoc_backend_pkg::*;
    import eisoc_rename_pkg::*;
    import eisoc_rob_pkg::*;
    import eisoc_dispatch_pkg::*;
    import eisoc_issue_pkg::*;
    import eisoc_execution_pkg::*;
    /* verilator lint_off UNUSEDSIGNAL */
    logic clk_i;
    logic rst_ni;
    pc_t reset_pc_i;
    logic single_live_i;
    dispatch_credits_t memory_credits_i;
    xlen_t time_i;
    logic external_pending_i;
    logic timer_pending_i;

    logic access_valid_o;
    logic access_ready_i;
    pc_t access_pc_o;
    fetch_parcel_mask_t executable_i;
    logic cache_valid_o;
    logic cache_ready_i;
    fetch_block_req_t cache_o;
    logic response_valid_i;
    logic response_ready_o;
    fetch_block_rsp_t response_i;
    logic cache_sync_valid_o;
    logic cache_sync_ready_i;
    logic cache_sync_done_i;

    logic memory_probe_valid_o;
    memory_request_t memory_probe_o;
    logic classification_valid_i;
    service_kind_e classification_kind_i;
    logic classification_authorization_i;
    logic classification_irrevocable_i;
    logic memory_valid_o;
    logic memory_ready_i;
    memory_request_t memory_o;
    logic memory_cancel_o;
    logic memory_response_valid_i;
    logic memory_response_ready_o;
    service_ref_t memory_response_reference_i;
    rob_completion_t memory_response_i;
    logic clear_lr_valid_o;
    logic clear_lr_ready_i;

    logic replay_valid_i;
    logic replay_ready_o;
    backend_recovery_t replay_i;
    retire_count_t retired_count_o;
    pc_t committed_next_pc_o;
    xlen_t mstatus_o;
    xlen_t mie_o;
    xlen_t mtvec_o;
    xlen_t mepc_o;
    xlen_t cycle_o;
    xlen_t instret_o;
    logic [4:0] fflags_o;
    logic [2:0] frm_o;
    logic [PMP_ENTRIES-1:0][7:0] pmpcfg_o;
    logic [PMP_ENTRIES-1:0][PADDR_WIDTH-3:0] pmpaddr_o;
    logic protocol_error_o;
    logic exhaustion_o;
    frontend_status_t frontend_status_o;
    /* verilator lint_on UNUSEDSIGNAL */
    eisoc_core_scalar dut(.*);
    typedef struct packed {fetch_block_rsp_t response; int due;} cache_job_t;
    typedef struct packed {memory_request_t request; int due; int accepted_cycle;} memory_job_t;
    cache_job_t cache_jobs[$];
    memory_job_t memory_jobs[$];
    logic [31:0] program_words[256];
    int program_word_count;
    logic [63:0] memory_value;
    bit architectural_owner[instr_id_t];
    int cycle, target, retired, admitted, cancelled, seed, rng;
    int cache_selected, memory_selected, golden_handle, scanned;
    bit stop_fetch, drain_requested, drain_accepted;
    int stop_cycle;
    localparam int ARITHMETIC_MAX = 66;
    localparam int DRAIN_BOUND = 16 * (ROB_ENTRIES + INPUT_RECORDS + 1) * (ARITHMETIC_MAX + 64 + 16);
    pc_t expected_committed_pc;

    function automatic int unsigned random_word();
        rng ^= rng << 13;
        rng ^= rng >> 17;
        rng ^= rng << 5;
        return unsigned'(rng);
    endfunction
    task automatic tick();
        #5; clk_i = 1;
        #5; clk_i = 0;
        #1;
    endtask
    task automatic check(bit predicate, string message);
        assert (predicate) else $fatal(1, "SCALAR %s cycle=%0d retired=%0d", message, cycle, retired);
    endtask
    initial begin : waveform
        string wave;
        if ($value$plusargs("WAVE=%s", wave)) begin $dumpfile(wave); $dumpvars(0, tb_core_scalar); end
    end

    initial begin
        string directory;
        string trace_path;
        int trace_handle, trap_handle, trap_count, irq_case;
        bit irq_sent, irq_admission;
        xlen_t trap_pc, trap_cause, trap_value, trap_target;
        cache_job_t cache_job;
        memory_job_t memory_job;
        bit cache_accept, cache_response_accept, memory_accept, memory_response_accept;
        bit replay_accept;
        int accepted_admissions;
        dispatch_admissions_t captured_admissions;
        pc_t reference_pc, reference_next;
        logic [31:0] reference_word;
        logic reference_write, reference_bank;
        logic [5:0] reference_flags;
        logic [4:0] reference_rd;
        xlen_t reference_value, actual_value;
        /* verilator lint_off UNUSEDSIGNAL */
        rob_entry_t retiring;
        /* verilator lint_on UNUSEDSIGNAL */
        logic cleanup_accept;
        instr_id_t cleanup_owner;
        int live_loads, live_stores;

        clk_i = 0;
        rst_ni = 0;
        reset_pc_i = pc_t'(RESET_VECTOR);
        single_live_i = 0;
        memory_credits_i = '0;
        time_i = 0;
        external_pending_i = 0;
        timer_pending_i = 0;
        access_ready_i = 0;
        executable_i = '1;
        cache_ready_i = 0;
        response_valid_i = 0;
        response_i = '0;
        cache_sync_ready_i = 1;
        cache_sync_done_i = 0;
        classification_valid_i = 0;
        classification_kind_i = SERVICE_LOAD;
        classification_authorization_i = 0;
        classification_irrevocable_i = 0;
        memory_ready_i = 0;
        memory_response_valid_i = 0;
        memory_response_reference_i = '0;
        memory_response_i = '0;
        clear_lr_ready_i = 1;
        replay_valid_i = 0;
        replay_i = '0;
        memory_value = 0;
        seed = 1;
        target = 1000;
        if ($value$plusargs("seed=%d", seed)) begin end
        if ($value$plusargs("target=%d", target)) begin end
        check($value$plusargs("program=%s", directory), "missing program directory");
        program_word_count = 32;
        if ($value$plusargs("PROGRAM_WORDS=%d", program_word_count)) begin end
        check(program_word_count > 0 && program_word_count <= 256, "program storage bound");
        $readmemh({directory, "/program.hex"}, program_words, 0, program_word_count - 1);
        golden_handle = $fopen({directory, "/retirement.vec"}, "r");
        check(golden_handle != 0, "open independent retirement reference");
        trace_handle = 0;
        if ($value$plusargs("RETIRE_TRACE=%s", trace_path)) begin
            trace_handle = $fopen(trace_path, "w");
            check(trace_handle != 0, "open retirement trace");
        end
        trap_handle = $fopen({directory, "/traps.vec"}, "r");
        trap_count = 0;
        irq_case = 0; irq_sent = 0; irq_admission = 0;
        if ($value$plusargs("IRQ_CASE=%d", irq_case)) begin end
        single_live_i = irq_case != 0;
        rng = seed;
        retired = 0; admitted = 0; cancelled = 0; cycle = 0;
        stop_fetch = 0; drain_requested = 0; drain_accepted = 0; stop_cycle = 0;
        cache_selected = -1; memory_selected = -1;
        expected_committed_pc = reset_pc_i;
        tick(); rst_ni = 1;

        for (cycle = 0; cycle < target * 200 + 20000; cycle++) begin
            if (stop_fetch) check(cycle - stop_cycle <= DRAIN_BOUND, "normative drain bound");
            if (irq_case != 0 && !irq_sent && retired >= 40) begin
                check(retired == 40, "deterministic singleton CSR interrupt boundary");
                timer_pending_i = irq_case inside {1, 3};
                external_pending_i = irq_case inside {2, 3};
            end
            access_ready_i = !stop_fetch;
            cache_ready_i = cycle % 16 == 0 || random_word() % 5 != 0;
            cache_sync_done_i = cache_sync_valid_o;
            memory_ready_i = cycle % 16 == 0 || random_word() % 4 != 0;
            classification_valid_i = memory_probe_valid_o;
            classification_kind_i = memory_probe_o.kind;
            // This bounded verification LSU serializes memory visibility at head.
            // Address preparation remains speculative in the actual AGUs.
            classification_authorization_i = memory_probe_o.kind inside {SERVICE_LOAD, SERVICE_STORE, SERVICE_AMO, SERVICE_CBO, SERVICE_FENCE};
            classification_irrevocable_i = memory_probe_o.kind inside {SERVICE_STORE, SERVICE_AMO, SERVICE_CBO};
            live_loads = 0; live_stores = 0;
            for (int bank = 0; bank < ROB_BANKS; bank++) begin
                for (int row = 0; row < ROB_ROWS; row++) begin
                    if (dut.banks[bank][row].occupied) begin
                        if (dut.banks[bank][row].instruction.decoded.mem_ctrl.load) live_loads++;
                        if (dut.banks[bank][row].instruction.decoded.mem_ctrl.store) live_stores++;
                    end
                end
            end
            memory_credits_i = '0;
            memory_credits_i.lq = count_width(LQ_ENTRIES)'(live_loads < LQ_ENTRIES ? LQ_ENTRIES - live_loads : 0);
            memory_credits_i.sq = count_width(SQ_ENTRIES)'(live_stores < SQ_ENTRIES ? SQ_ENTRIES - live_stores : 0);
            memory_credits_i.atomic_service = 1;
            if (!response_valid_i) begin
                cache_selected = -1;
                for (int job = 0; job < cache_jobs.size(); job++) begin
                    if (cache_selected < 0 && cache_jobs[job].due <= cycle) cache_selected = job;
                end
                if (cache_selected >= 0) begin response_valid_i = 1; response_i = cache_jobs[cache_selected].response; end
            end
            if (!memory_response_valid_i) begin
                memory_selected = -1;
                for (int job = 0; job < memory_jobs.size(); job++) begin
                    bit older_store;
                    older_store = 0;
                    if (memory_jobs[job].request.kind == SERVICE_LOAD) begin
                        for (int bank = 0; bank < ROB_BANKS; bank++) begin
                            for (int row = 0; row < ROB_ROWS; row++) begin
                                if (dut.banks[bank][row].live && dut.banks[bank][row].instruction.decoded.mem_ctrl.store
                                    && dut.banks[bank][row].instruction.decoded.fetched.instr_id < memory_jobs[job].request.owner.instr_id)
                                    older_store = 1;
                            end
                        end
                    end
                    if (memory_selected < 0 && memory_jobs[job].due <= cycle && !older_store) memory_selected = job;
                end
                if (memory_selected >= 0) begin
                    check(cycle - memory_jobs[memory_selected].accepted_cycle <= 64, "declared LSU response bound");
                    memory_response_valid_i = 1;
                    memory_response_reference_i = '{owner:memory_jobs[memory_selected].request.owner,
                        kind:memory_jobs[memory_selected].request.kind, subindex:1'b0};
                    memory_response_i = '0;
                    memory_response_i.work = memory_jobs[memory_selected].request.owner;
                    memory_response_i.memory_complete = 1;
                    memory_response_i.ordered_complete = memory_jobs[memory_selected].request.authorized;
                    memory_response_i.result_valid = memory_jobs[memory_selected].request.destination_valid;
                    memory_response_i.destination = memory_jobs[memory_selected].request.destination;
                    if (memory_jobs[memory_selected].request.fp_load
                        && memory_jobs[memory_selected].request.memory.size_log2 == 2)
                        memory_response_i.result_value = {32'hffffffff, memory_value[31:0]};
                    else begin
                        case (memory_jobs[memory_selected].request.memory.size_log2)
                            0: memory_response_i.result_value = memory_jobs[memory_selected].request.memory.sign_extend
                                ? {{56{memory_value[7]}}, memory_value[7:0]} : {56'b0, memory_value[7:0]};
                            1: memory_response_i.result_value = memory_jobs[memory_selected].request.memory.sign_extend
                                ? {{48{memory_value[15]}}, memory_value[15:0]} : {48'b0, memory_value[15:0]};
                            2: memory_response_i.result_value = memory_jobs[memory_selected].request.memory.sign_extend
                                ? {{32{memory_value[31]}}, memory_value[31:0]} : {32'b0, memory_value[31:0]};
                            default: memory_response_i.result_value = memory_value;
                        endcase
                    end
                end
            end
            if (stop_fetch && !drain_requested && cycle > stop_cycle + 200 && dut.occupancy == 0 && dut.staging_count == 0) begin
                drain_requested = 1;
                replay_valid_i = 1;
                replay_i = '0;
                replay_i.rename_command.authorized = 1;
                replay_i.rename_command.retained_references_discharged = 1;
                replay_i.rename_command.kind = RENAME_COMMITTED;
                replay_i.rename_command.scope.scope = REC_ARCHITECTURAL;
                replay_i.rename_command.scope.cause = REC_REPLAY;
            end
            #2;
            check(!protocol_error_o && !exhaustion_o && !frontend_status_o.release_error, "core protocol");
            check(committed_next_pc_o == expected_committed_pc, "committed next PC");
            for (int lane = 0; lane < int'(retired_count_o); lane++) begin
                scanned = $fscanf(golden_handle, "%h %h %h %h %h %h %h %h\n", reference_pc, reference_word,
                    reference_write, reference_bank, reference_rd, reference_value, reference_flags, reference_next);
                check(scanned == 8, "retirement reference exhausted");
                retiring = dut.retirement_heads[lane];
                check(retiring.instruction.decoded.fetched.pc == reference_pc
                    && retiring.instruction.decoded.fetched.raw == reference_word, "independent instruction/PC sequence");
                check(architectural_owner.exists(retiring.instruction.decoded.fetched.instr_id) != 0, "retirement parent ownership");
                architectural_owner.delete(retiring.instruction.decoded.fetched.instr_id);
                check(retiring.instruction.scalar_mapping.valid == reference_write, "architectural destination validity");
                actual_value = 0;
                if (reference_write) begin
                    check(retiring.instruction.scalar_mapping.arch_index == reference_rd
                        && (retiring.instruction.scalar_mapping.reg_class == REG_FP) == reference_bank, "architectural destination identity");
                    if (reference_bank) actual_value = dut.u_core.u_scheduling.u_prf.floating_q[retiring.instruction.scalar_mapping.new_mapping.index];
                    else actual_value = dut.u_core.u_scheduling.u_prf.integer_q[retiring.instruction.scalar_mapping.new_mapping.index];
                    if (actual_value != reference_value)
                        $display("retire PC=%h raw=%h expected=%h actual=%h", reference_pc, reference_word, reference_value, actual_value);
                    check(actual_value == reference_value, "independent architectural register value");
                end
                if (reference_flags[0]) check(dut.published_effects[lane].present[EFFECT_FLAGS]
                    && dut.published_effects[lane].fflags == reference_flags[5:1], "precise retained FP flags");
                if (trace_handle != 0)
                    $fdisplay(trace_handle, "%016h %08h %01h %01h %02h %016h %02h %016h",
                        retiring.instruction.decoded.fetched.pc, retiring.instruction.decoded.fetched.raw,
                        reference_write, reference_bank, reference_rd, actual_value, reference_flags,
                        dut.published_effects[lane].next_pc);
                expected_committed_pc = reference_next;
                retired++;
            end
            if (retired >= target && !stop_fetch) begin stop_fetch = 1; stop_cycle = cycle; end
            if (dut.trap_publish) begin
                check(trap_handle != 0, "unexpected architectural trap");
                scanned = $fscanf(trap_handle, "%h %h %h %h\n", trap_pc, trap_cause, trap_value, trap_target);
                check(scanned == 4, "trap reference exhausted");
                check(retired_count_o == 0, "trap publication excludes retirement");
                check(dut.event_payload.mepc == trap_pc && dut.event_payload.cause == trap_cause
                    && dut.event_payload.target == trap_target, "independent precise trap boundary");
                check((dut.event_payload.trap_value_valid ? dut.event_payload.trap_value : 64'b0)
                    == trap_value, "independent precise trap value");
                expected_committed_pc = trap_target;
                trap_count++;
            end
            cleanup_accept = dut.cleanup_valid;
            cleanup_owner = dut.cleanup.producer.instr_id;
            accepted_admissions = int'(dut.admission_count);
            captured_admissions = dut.admissions;
            cache_accept = cache_valid_o && cache_ready_i;
            cache_response_accept = response_valid_i && response_ready_o;
            memory_accept = memory_valid_o && memory_ready_i;
            memory_response_accept = memory_response_valid_i && memory_response_ready_o;
            replay_accept = replay_valid_i && replay_ready_o;
            irq_admission = dut.event_admitted && (timer_pending_i || external_pending_i);
            cache_job = '0;
            cache_job.response.request_id = cache_o.request_id;
            cache_job.due = cycle + 1 + int'(random_word() % 11);
            for (int parcel = 0; parcel < FETCH_PARCELS; parcel++) begin
                pc_t address;
                logic [31:0] word_value;
                address = pc_t'(cache_o.block_addr) + 64'(parcel * 2);
                word_value = program_words[int'(((address - reset_pc_i) / 4) % 64'(program_word_count))];
                cache_job.response.data_valid[parcel] = cache_o.requested_parcels[parcel];
                cache_job.response.data[parcel*16 +: 16] = address[1] ? word_value[31:16] : word_value[15:0];
            end
            memory_job.request = memory_o;
            memory_job.due = cycle + 1 + int'(random_word() % 13);
            memory_job.accepted_cycle = cycle;
            tick();
            if (irq_admission) begin
                irq_sent = 1; timer_pending_i = 0; external_pending_i = 0;
            end
            if (cleanup_accept && architectural_owner.exists(cleanup_owner) != 0) begin
                architectural_owner.delete(cleanup_owner); cancelled++;
            end
            for (int lane = 0; lane < accepted_admissions; lane++) begin
                check(architectural_owner.exists(captured_admissions[lane].work.instr_id) == 0, "duplicate admission");
                architectural_owner[captured_admissions[lane].work.instr_id] = 1; admitted++;
            end
            if (cache_response_accept) begin cache_jobs.delete(cache_selected); response_valid_i = 0; end
            if (cache_accept) cache_jobs.push_back(cache_job);
            if (memory_response_accept) begin memory_jobs.delete(memory_selected); memory_response_valid_i = 0; end
            if (memory_accept) begin
                memory_jobs.push_back(memory_job);
                if (memory_job.request.kind == SERVICE_STORE) begin
                    for (int byte_index = 0; byte_index < 8; byte_index++) begin
                        if (memory_job.request.byte_enable[byte_index])
                            memory_value[byte_index * 8 +: 8] = memory_job.request.store_value[byte_index * 8 +: 8];
                    end
                end
            end
            if (replay_accept) begin replay_valid_i = 0; drain_accepted = 1; end
            if (drain_accepted && !dut.recovery_active && dut.occupancy == 0 && dut.staging_count == 0
                && cache_jobs.size() == 0 && memory_jobs.size() == 0
                && frontend_status_o.transactions_drained && int'(frontend_status_o.free_ftq) == FTQ_ENTRIES
                && !dut.u_core.u_frontend.u_predictor.busy && dut.u_core.u_frontend.u_predictor.training_empty) begin
                check(retired >= target, "required retirement population");
                check(architectural_owner.num() == 0 && admitted == retired + cancelled, "parent conservation at drain");
                for (int slot = 0; slot < SCALAR_IQ_SLOTS; slot++) check(!dut.observed_entries[slot].valid, "empty IQ drain");
                for (int dest = 0; dest < INPUT_RECORDS; dest++) check(dut.observed_states[dest] == INPUT_FREE, "free operand records");
                check(dut.rat == dut.rrat, "committed and speculative map drain");
                for (int index = 0; index < BR_CHECKPOINTS; index++)
                    check(!dut.checkpoints[index].valid, "checkpoint drain");
                for (int bank = 0; bank < 2; bank++) begin
                    int allocated;
                    allocated = 0;
                    for (int index = 0; index < SCALAR_CAPACITY; index++) begin
                        allocated += int'(dut.owners[bank][index].allocated);
                        check(!dut.owners[bank][index].producer_valid, "physical producer drain");
                    end
                    check(allocated == 32, "committed allocation conservation");
                end
                check(dut.unit_valid == 0 && dut.producer_valid == 0 && dut.arbiter_valid == 0,
                    "retained execution and completion drain");
                check(!dut.event_active && !dut.irreversible_pending, "event and service drain");
                if (trap_handle != 0) check(trap_count > 0, "precise trap coverage");
                if (trace_handle != 0) $fclose(trace_handle);
                $display("PASS architectural traps=%0d", trap_count);
                $display("PASS integrated scalar retired=%0d admitted=%0d cancelled=%0d cycles=%0d seed=%0d", retired, admitted, cancelled, cycle, seed);
                $finish;
            end
        end
        $fatal(1, "SCALAR bounded progress deadline");
    end
endmodule
`default_nettype wire
