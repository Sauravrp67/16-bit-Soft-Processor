module tb_branch_predictor;
    import eisoc_config_pkg::*;
    import eisoc_types_pkg::*;
    import eisoc_isa_pkg::*;
    import eisoc_frontend_pkg::*;
    import eisoc_decode_pkg::*;
    import eisoc_predictor_pkg::*;
    logic clk = 0, rst = 0, lv = 0, lr, lov, lor = 0, lc, pv = 0, pr, pov, por = 0, pcancel;
    logic tv = 0, tr, ov = 0, orr, rv = 0, cv = 0, cr, xv = 0, xr, restart_valid, restart_ready = 0;
    logic fv = 0, fr, fd, blocked, wait_valid;
    instr_id_t owner = 0, wait_id, next_id = 1;
    btb_lookup_req_t lookup = '0;
    btb_lookup_rsp_t lookup_result, retained_lookup = '0;
    prediction_req_t request = '0;
    prediction_rsp_t response, last_response, saved_response, older_training;
    logic train_during_correction = 0;
    predictor_train_t training = '0;
    recovery_t recovery = '0, restart, fence_scope = '0;
    decode_correction_t correction = '0;
    branch_resolution_t resolution = '0;
    int unsigned seed, random_state;
    int offers = 0, delivered = 0, cancelled = 0, lookups = 0, lookup_delivered = 0,
        lookup_cancelled = 0;
    logic unused_output;
    assign unused_output = ^{
      lookup_result, lc, owner, wait_id
    };
    always
        #5ns clk <= ~clk;
    logic unused_restart_pending, unused_retire_barrier;
    instr_id_t unused_barrier_id;
    resolution_verdict_t unused_resolution_verdict;
    eisoc_branch_predictor u_dut(clk,
                                 rst,
                                 lv,
                                 lr,
                                 lookup,
                                 lov,
                                 lor,
                                 lookup_result,
                                 lc,
                                 pv,
                                 pr,
                                 request,
                                 pov,
                                 por,
                                 response,
                                 pcancel,
                                 tv,
                                 tr,
                                 training,
                                 ov,
                                 orr,
                                 owner,
                                 rv,
                                 recovery,
                                 cv,
                                 cr,
                                 correction,
                                 xv,
                                 xr,
                                 resolution,
                                 restart_valid,
                                 restart_ready,
                                 restart,
                                 fv,
                                 fr,
                                 fence_scope,
                                 fd,
                                 blocked,
                                 wait_valid,
                                 wait_id, unused_restart_pending, unused_retire_barrier, unused_barrier_id, unused_resolution_verdict);
    function automatic int
        unsigned rng();
        random_state ^= random_state << 13;
        random_state ^= random_state >> 17;
        random_state ^= random_state << 5;
        return random_state;
    endfunction
    always @(posedge clk)
        if (rst) begin
            if (lv && lr)
                lookups <= lookups + 1;
            if (lov && lor)
                lookup_delivered <= lookup_delivered + 1;
            if (lc)
                lookup_cancelled <= lookup_cancelled + 1;
            if (pv && pr)
                offers <= offers + 1;
            if (pov && por)
                delivered <= delivered + 1;
            if (pcancel)
                cancelled <= cancelled + 1;
            assert (!(pcancel && pov))
            else
                $fatal(1, "cancel and delivery");
        end
    task automatic settle;
        int cycles;
        cycles = 0;
        while (u_dut.busy || u_dut.phase_q != u_dut.NORMAL) begin
            @(negedge clk);
            #1;
            cycles++;
            assert (cycles < RAS_ACTION_LOG_ENTRIES + 20)
            else
                $fatal(1, "controller progress");
        end
    endtask
    task automatic offer
        (input raw_instr_t raw,
         input instr_len_e length,
         input pc_t pc);
        int cycles;
        cycles = 0;
        @(negedge clk);
        pv = 1;
        request = '{
            instruction: '{
                instr_id: next_id,
                stream_id: 64'd1,
                pc: pc,
                raw: raw,
                raw_byte_valid: length == ILEN_16 ? 4'b0011 : 4'b1111,
                length: length,
                ftq_ref: '0,
                prediction: '0,
                fault: '0
            },
            origin_request_id: 64'd77,
            lookup: retained_lookup
        };
        #1;
        while (!pr) begin
            @(negedge clk);
            #1;
            cycles++;
            assert (cycles < 1000)
            else
                $fatal(1, "request ready");
        end
        @(posedge clk);
        #1;
        @(negedge clk);
        pv = 0;
        next_id++;
        #1;
        assert (pov)
        else
            $fatal(1, "retained result");
        saved_response = response;
    endtask
    task automatic accept_prediction;
        @(negedge clk);
        por = 1;
        #1;
        assert (pov)
        else
            $fatal(1, "response offer");
        last_response = response;
        @(posedge clk);
        #1;
        @(negedge clk);
        por = 0;
    endtask
    task automatic handoff
        (input instr_id_t id);
        @(negedge clk);
        ov = 1;
        owner = id;
        #1;
        assert (orr)
        else
            $fatal(1, "owner handoff");
        @(posedge clk);
        #1;
        @(negedge clk);
        ov = 0;
    endtask
    task automatic train
        (input prediction_rsp_t predicted,
         input bit taken,
         input pc_t target);
        int cycles;
        cycles = 0;
        @(negedge clk);
        tv = 1;
        training = '{
            instr_id: predicted.instruction.instr_id,
            pc: predicted.instruction.pc,
            length: predicted.instruction.length,
            cf_type: predicted.prediction.cf_type,
            actual_taken: taken,
            actual_target: target,
            ras_action: predicted.prediction.ras_action
        };
        #1;
        while (!tr) begin
            @(negedge clk);
            #1;
            cycles++;
            assert (cycles < 1000)
            else
                $fatal(1, "training progress");
        end
        @(posedge clk);
        #1;
        @(negedge clk);
        tv = 0;
    endtask
    task automatic recover
        (input instr_id_t boundary,
         input bit frontend_only);
        @(negedge clk);
        rv = 1;
        por = 1;
        pv = 1;
        tv = 1;
        recovery = '{
            cause: REC_BRANCH,
            scope: frontend_only ? REC_FRONTEND_ONLY : REC_ARCHITECTURAL,
            boundary_valid: 1'b1,
            boundary: boundary,
            boundary_inclusive: 1'b0,
            redirect_valid: 1'b1,
            redirect_pc: 64'h80000000
        };
        #1;
        assert (!tr && !pr && !pov)
        else
            $fatal(1, "recovery transfer precedence");
        @(posedge clk);
        #1;
        @(negedge clk);
        rv = 0;
        por = 0;
        pv = 0;
        tv = 0;
        #1;
        settle();
    endtask
    task automatic lookup_block
        (input pc_t pc);
        @(negedge clk);
        lv = 1;
        lookup = '{pc: pc, request_id: 64'd77, stream_id: 64'd1, ftq_ref: '0};
        #1;
        assert (lr)
        else
            $fatal(1, "lookup ready");
        @(posedge clk);
        #1;
        @(negedge clk);
        lv = 0;
        #1;
        assert (lov && lookup_result.request == lookup)
        else
            $fatal(1, "lookup association");
        retained_lookup = lookup_result;
        repeat (3) begin
            @(negedge clk);
            #1;
            assert (lov && lookup_result == retained_lookup)
            else
                $fatal(1, "lookup stall");
        end
        lor = 1;
        @(posedge clk);
        #1;
        @(negedge clk);
        lor = 0;
    endtask
    task automatic accept_restart
        (input pc_t target,
         input bit redirect);
        int cycles;
        recovery_t held;
        cycles = 0;
        while (!restart_valid) begin
            @(negedge clk);
            #1;
            cycles++;
            assert (cycles < 1000)
            else
                $fatal(1, "restart progress");
        end
        held = restart;
        if (train_during_correction) begin
            train(older_training, 0, older_training.instruction.pc + 4);
            train_during_correction = 0;
        end
        assert (restart.redirect_valid == redirect && (!redirect || restart.redirect_pc == target))
        else
            $fatal(1, "restart address");
        repeat (5) begin
            @(negedge clk);
            #1;
            assert (restart_valid && restart == held && blocked)
            else
                $fatal(1, "retained restart");
        end
        restart_ready = 1;
        @(posedge clk);
        #1;
        @(negedge clk);
        restart_ready = 0;
        #1;
        settle();
    endtask
    task automatic resolve
        (input prediction_rsp_t predicted,
         input bit taken,
         input pc_t next_pc,
         input bit live);
        @(negedge clk);
        xv = 1;
        resolution = '{
            instr_id: predicted.instruction.instr_id,
            actual_taken: taken,
            actual_target: next_pc,
            actual_next_pc: next_pc,
            fault_valid: 1'b0,
            live: live,
            instruction: predicted.instruction
        };
        resolution.instruction.prediction = predicted.prediction;
        #1;
        assert (xr)
        else
            $fatal(1, "resolution admission");
        @(posedge clk);
        #1;
        @(negedge clk);
        xv = 0;
    endtask
    task automatic correct
        (input control_flow_e cf,
         input ras_action_e ras,
         input bit exception_only);
        @(negedge clk);
        cv = 1;
        correction = '{
            instr_id: next_id,
            stream_id: 64'd1,
            pc: 64'h80000100,
            ftq_ref: '0,
            authoritative_cf: cf,
            authoritative_ras: ras,
            exception_only: exception_only,
            cancel_indirect_wait: 1'b1,
            rebuild_ras: 1'b1,
            restart_valid: cf == CF_NONE && !exception_only,
            restart_pc: 64'h80000104,
            require_backend_resolution: cf != CF_NONE
        };
        #1;
        assert (cr && !pr)
        else
            $fatal(1, "correction barrier");
        @(posedge clk);
        #1;
        @(negedge clk);
        cv = 0;
        accept_restart(64'h80000104, cf == CF_NONE && !exception_only);
        last_response = '0;
        last_response.instruction.instr_id = next_id;
        last_response.instruction.pc = 64'h80000100;
        last_response.instruction.length = ILEN_32;
        last_response.prediction.valid = 1;
        last_response.prediction.cf_type = cf;
        last_response.prediction.resolution_required = cf != CF_NONE;
        last_response.prediction.ras_action = ras;
        next_id++;
    endtask
    task automatic check_restart_retirement
        (input int scenario);
        prediction_rsp_t older, branch_record;
        bit taken;
        pc_t target;
        instr_id_t retired_before, younger_id;

        offer(32'h00000063, ILEN_32, 64'h80006020 + 64'(scenario) * 64);
        accept_prediction();
        older = last_response;
        offer(32'h00000063, ILEN_32, older.instruction.pc + 4);
        accept_prediction();
        branch_record = last_response;
        offer(32'h00000063, ILEN_32, older.instruction.pc + 8);
        accept_prediction();
        younger_id = last_response.instruction.instr_id;
        assert (!wait_valid && !branch_record.prediction.resolution_required)
        else
            $fatal(1, "ordinary restart setup");
        taken = !branch_record.prediction.predicted_taken;
        target = branch_record.instruction.pc + (taken ? 64'd32 : 64'd4);
        if (scenario == 1 || scenario == 3)
            train(older, 0, older.instruction.pc + 4);

        @(negedge clk);
        xv = 1;
        resolution = '{
            instr_id: branch_record.instruction.instr_id,
            actual_taken: taken,
            actual_target: target,
            actual_next_pc: target,
            fault_valid: 1'b0,
            live: 1'b1,
            instruction: branch_record.instruction
        };
        resolution.instruction.prediction = branch_record.prediction;
        training = '{
            instr_id: branch_record.instruction.instr_id,
            pc: branch_record.instruction.pc,
            length: ILEN_32,
            cf_type: CF_CONDITIONAL,
            actual_taken: taken,
            actual_target: target,
            ras_action: RAS_NONE
        };
        tv = scenario == 1 || scenario == 3;
        retired_before = u_dut.retired_id_q;
        #1;
        assert (xr && !tr)
        else
            $fatal(1, "same-cycle resolution must block owner retirement");
        if (scenario != 1) begin
            training.instr_id = younger_id;
            #1;
            assert (!tr)
            else
                $fatal(1, "same-cycle resolution must block younger retirement");
        end
        @(posedge clk);
        #1;
        assert (u_dut.retired_id_q == retired_before)
        else
            $fatal(1, "resolution lost retirement ownership");
        @(negedge clk);
        xv = 0;
        #1;
        assert (restart_valid && !wait_valid)
        else
            $fatal(1, "ordinary restart must be retained without wait flag");

        if (scenario != 1 && scenario != 3) begin
            train(older, 0, older.instruction.pc + 4);
            assert (u_dut.retired_id_q == older.instruction.instr_id && restart_valid)
            else
                $fatal(1, "pending restart blocked older retirement");
            training.instr_id = younger_id;
            #1;
            assert (!tr)
            else
                $fatal(1, "pending restart allowed younger retirement");
            training = '{
                instr_id: branch_record.instruction.instr_id,
                pc: branch_record.instruction.pc,
                length: ILEN_32,
                cf_type: CF_CONDITIONAL,
                actual_taken: taken,
                actual_target: target,
                ras_action: RAS_NONE
            };
            tv = 1;
        end
        retired_before = u_dut.retired_id_q;
        repeat (4) begin
            @(negedge clk);
            #1;
            assert (!tr && restart_valid && u_dut.retired_id_q == retired_before)
            else
                $fatal(1, "pending restart owner retired under backpressure");
        end
        if (scenario >= 2) begin
            recover(older.instruction.instr_id, 0);
            assert (!restart_valid && !wait_valid)
            else
                $fatal(1, "older recovery did not cancel obsolete restart");
            repeat (3) begin
                @(negedge clk);
                assert (!restart_valid && u_dut.retired_id_q == retired_before)
                else
                    $fatal(1, "cancelled restart or retirement reappeared");
            end
        end else begin
            accept_restart(target, 1);
            #1;
            assert (tr)
            else
                $fatal(1, "accepted restart did not release surviving owner");
            @(posedge clk);
            #1;
            assert (u_dut.retired_id_q == branch_record.instruction.instr_id)
            else
                $fatal(1, "surviving owner retirement not accepted");
            @(negedge clk);
            tv = 0;
        end
        $display("PASS ordinary restart retirement boundary scenario=%0d", scenario);
    endtask
    initial begin
        if (!$value$plusargs("SEED=%d", seed))
            seed = 2026;
        random_state = seed;
        if ($test$plusargs("TRACE")) begin
            $dumpfile("predictor.fst");
            $dumpvars;
        end
        repeat (2) @(posedge clk)
            ;
        @(negedge clk);
        rst = 1;
        offer(32'h00000063, ILEN_32, 64'h80000000);
        assert (!response.prediction.predicted_taken)
        else
            $fatal(1, "initial BHT");
        // Training changes the table while the selected response remains stalled.
        training = '{
            instr_id: 64'd0,
            pc: 64'h80000000,
            length: ILEN_32,
            cf_type: CF_CONDITIONAL,
            actual_taken: 1'b1,
            actual_target: 64'h80000000,
            ras_action: RAS_NONE
        };
        tv = 1;
        @(posedge clk);
        #1;
        @(negedge clk);
        tv = 0;
        repeat (5) begin
            @(negedge clk);
            #1;
            assert (pov && response == saved_response)
            else
                $fatal(1, "prediction stability");
        end
        accept_prediction();
        offer(32'h00000063, ILEN_32, 64'h80000000);
        assert (response.prediction.predicted_taken)
        else
            $fatal(1, "trained BHT");
        accept_prediction();
        offer(32'h00002081, ILEN_16, 64'h80000002);
        assert (response.prediction.cf_type == CF_NONE)
        else
            $fatal(1, "RV64 ADDIW");
        accept_prediction();
        offer(32'h00009082, ILEN_16, 64'h80000006);
        assert (response.prediction.indirect_wait && response.prediction.ras_action == RAS_PUSH)
        else
            $fatal(1, "compressed call");
        accept_prediction();
        handoff(last_response.instruction.instr_id);
        @(negedge clk);
        tv = 1;
        training = '{
            instr_id: last_response.instruction.instr_id,
            pc: last_response.instruction.pc,
            length: last_response.instruction.length,
            cf_type: CF_INDIRECT_JUMP,
            actual_taken: 1'b1,
            actual_target: 64'h80001000,
            ras_action: RAS_PUSH
        };
        #1;
        assert (!tr)
        else
            $fatal(1, "wait owner retired before restart");
        resolve(last_response, 1, 64'h80001000, 1);
        accept_restart(64'h80001000, 1);
        assert (!wait_valid)
        else
            $fatal(1, "wait release");
        assert (tr)
        else
            $fatal(1, "restart must release owner retirement");
        @(posedge clk);
        #1;
        @(negedge clk);
        tv = 0;
        assert (!u_dut.training_empty)
        else
            $fatal(1, "pending committed training setup");
        rv = 1;
        recovery = '{
            cause: REC_BRANCH,
            scope: REC_ARCHITECTURAL,
            boundary_valid: 1'b1,
            boundary: last_response.instruction.instr_id,
            boundary_inclusive: 1'b0,
            redirect_valid: 1'b1,
            redirect_pc: 64'h80001000
        };
        @(posedge clk);
        #1;
        @(negedge clk);
        rv = 0;
        #1;
        settle();
        lookup_block(64'h80000006);
        assert (retained_lookup.candidate.hit &&
                retained_lookup.candidate.entry.target == 64'h80001000)
        else
            $fatal(1, "recovery lost retired training");
        resolve(last_response, 1, 64'h80001000, 1);
        #1;
        assert (!restart_valid)
        else
            $fatal(1, "duplicate retired resolution");
        offer(32'h00008067, ILEN_32, 64'h80001000);
        assert (response.prediction.predicted_target == 64'h80000008 &&
                response.prediction.target_source == TARGET_RAS)
        else
            $fatal(1, "compressed link");
        accept_prediction();
        recover(last_response.instruction.instr_id - 1, 0);
        offer(32'h00008067, ILEN_32, 64'h80001000);
        assert (response.prediction.predicted_target == 64'h80000008)
        else
            $fatal(1, "return recovery");
        accept_prediction();
        handoff(last_response.instruction.instr_id);
        train(last_response, 1, 64'h80000008);
        lookup_block(64'h80001000);
        assert (retained_lookup.candidate.hit)
        else
            $fatal(1, "retired BTB update");
        offer(32'h00008067, ILEN_32, 64'h80001000);
        assert (response.prediction.target_source == TARGET_BTB)
        else
            $fatal(1, "BTB return fallback");
        accept_prediction();
        recover(last_response.instruction.instr_id - 1, 0);
        retained_lookup = '0;
        offer(32'h00000063, ILEN_32, 64'h80002002);
        accept_prediction();
        handoff(last_response.instruction.instr_id);
        older_training = last_response;
        train_during_correction = 1;
        correct(CF_NONE, RAS_NONE, 0);
        correct(CF_CONDITIONAL, RAS_NONE, 0);
        assert (wait_valid)
        else
            $fatal(1, "conditional resolution obligation");
        handoff(last_response.instruction.instr_id);
        resolve(last_response, 0, 64'h80000104, 1);
        accept_restart(64'h80000104, 1);
        correct(CF_DIRECT_JUMP, RAS_PUSH, 0);
        assert (wait_valid)
        else
            $fatal(1, "direct resolution obligation");
        handoff(last_response.instruction.instr_id);
        resolve(last_response, 1, 64'h80000104, 1);
        accept_restart(64'h80000104, 1);
        train(last_response, 1, 64'h80000104);
        offer(32'h000100e7, ILEN_32, 64'h80000800);
        accept_prediction();
        assert (wait_valid)
        else
            $fatal(1, "invalid indirect owner setup");
        next_id--;
        correct(CF_NONE, RAS_NONE, 1);
        assert (!wait_valid)
        else
            $fatal(1, "exception orphan wait");
        correct(CF_NONE, RAS_NONE, 0);
        offer(32'h0000006f, ILEN_32, 64'h80000200);
        recover(next_id - 2, 0);
        assert (!pov)
        else
            $fatal(1, "pending response cancellation");
        resolve(saved_response, 1, 64'h80000200, 0);
        assert (!restart_valid)
        else
            $fatal(1, "stale resolution");
        begin
            ras_log_count_t before_count;
            before_count = u_dut.unused_log_count;
            offer(32'h000000ef, ILEN_32, 64'h80000300);
            @(negedge clk);
            cv = 1;
            pv = 1;
            correction = '{
                instr_id: last_response.instruction.instr_id,
                stream_id: 64'd1,
                pc: 64'h80000100,
                ftq_ref: '0,
                authoritative_cf: CF_NONE,
                authoritative_ras: RAS_NONE,
                exception_only: 1'b0,
                cancel_indirect_wait: 1'b0,
                rebuild_ras: 1'b1,
                restart_valid: 1'b1,
                restart_pc: 64'h80000104,
                require_backend_resolution: 1'b0
            };
            #1;
            assert (cr && !pr && !pov && pcancel)
            else
                $fatal(1, "correction wins over prediction");
            @(posedge clk);
            #1;
            @(negedge clk);
            cv = 0;
            pv = 0;
            accept_restart(64'h80000104, 1);
            assert (u_dut.unused_log_count == before_count)
            else
                $fatal(1, "cancelled prediction mutated RAS");
        end
        @(negedge clk);
        cv = 1;
        correction = '{
            instr_id: next_id,
            stream_id: 64'd1,
            pc: 64'h80000600,
            ftq_ref: '0,
            authoritative_cf: CF_DIRECT_JUMP,
            authoritative_ras: RAS_PUSH,
            exception_only: 1'b0,
            cancel_indirect_wait: 1'b0,
            rebuild_ras: 1'b1,
            restart_valid: 1'b0,
            restart_pc: 64'h80000604,
            require_backend_resolution: 1'b1
        };
        #1;
        assert (cr)
        else
            $fatal(1, "retained correction setup");
        @(posedge clk);
        #1;
        @(negedge clk);
        cv = 0;
        rv = 1;
        recovery = '{
            cause: REC_BRANCH,
            scope: REC_ARCHITECTURAL,
            boundary_valid: 1'b1,
            boundary: next_id - 1,
            boundary_inclusive: 1'b0,
            redirect_valid: 1'b1,
            redirect_pc: 64'h80000000
        };
        @(posedge clk);
        #1;
        @(negedge clk);
        rv = 0;
        next_id++;
        #1;
        settle();
        assert (!restart_valid && !wait_valid)
        else
            $fatal(1, "killed correction retained obligation");
        // Hold a new correction until the preceding recovery releases its receiver.
        @(negedge clk);
        rv = 1;
        @(posedge clk);
        #1;
        @(negedge clk);
        rv = 0;
        cv = 1;
        correction = '{
            instr_id: next_id,
            stream_id: 64'd1,
            pc: 64'h80000700,
            ftq_ref: '0,
            authoritative_cf: CF_NONE,
            authoritative_ras: RAS_NONE,
            exception_only: 1'b0,
            cancel_indirect_wait: 1'b0,
            rebuild_ras: 1'b1,
            restart_valid: 1'b1,
            restart_pc: 64'h80000704,
            require_backend_resolution: 1'b0
        };
        #1;
        assert (!cr)
        else
            $fatal(1, "reconstruction correction backpressure");
        begin
            int cycles;
            cycles = 0;
            while (!cr) begin
                @(negedge clk);
                #1;
                cycles++;
                assert (cycles < 1000)
                else
                    $fatal(1, "held correction progress");
            end
        end
        @(posedge clk);
        #1;
        @(negedge clk);
        cv = 0;
        next_id++;
        accept_restart(64'h80000704, 1);
        for (int scenario = 0; scenario < 4; scenario++)
            check_restart_retirement(scenario);

        for (int i = 0; i < 100; i++) begin
            offer(32'h000000ef, ILEN_32, 64'h80000400 + 64'(i) * 4);
            repeat (rng() % 5) begin
                @(negedge clk);
                #1;
                assert (pov && response == saved_response)
                else
                    $fatal(1, "random stall");
            end
            accept_prediction();
            if (rng() % 2 == 0) begin
                handoff(last_response.instruction.instr_id);
                train(last_response, 1, last_response.instruction.pc);
            end else
                recover(last_response.instruction.instr_id - 1, 0);
        end
        offer(32'h000000ef, ILEN_32, 64'h80004000);
        accept_prediction();
        handoff(last_response.instruction.instr_id);
        train(last_response, 1, 64'h80004000);
        assert (!u_dut.training_empty)
        else
            $fatal(1, "queued fence training setup");
        fv = 1;
        fence_scope = '{
            cause: REC_SYNCHRONIZATION,
            scope: REC_FRONTEND_ONLY,
            boundary_valid: 1'b0,
            boundary: 64'd0,
            boundary_inclusive: 1'b0,
            redirect_valid: 1'b0,
            redirect_pc: 64'd0
        };
        #1;
        assert (fr)
        else
            $fatal(1, "fence admission");
        @(posedge clk);
        #1;
        @(negedge clk);
        fv = 0;
        begin
            int cycles;
            cycles = 0;
            while (!fd) begin
                @(negedge clk);
                #1;
                cycles++;
                assert (cycles < RAS_ACTION_LOG_ENTRIES + 20)
                else
                    $fatal(1, "fence progress");
            end
        end
        lookup_block(64'h80001000);
        assert (!retained_lookup.candidate.hit)
        else
            $fatal(1, "BTB invalidation");
        lookup_block(64'h80004000);
        assert (!retained_lookup.candidate.hit)
        else
            $fatal(1, "old training resurrected BTB");
        offer(32'h00008067, ILEN_32, 64'h80005000);
        assert (response.prediction.target_source == TARGET_RAS &&
                response.prediction.predicted_target == 64'h80004004)
        else
            $fatal(1, "committed RAS fence preservation");
        accept_prediction();
        offer(32'h00000063, ILEN_32, 64'h80000000);
        assert (response.prediction.predicted_taken)
        else
            $fatal(1, "BHT fence preservation");
        accept_prediction();
        // A qualified older head fence replaces a younger retained branch restart.
        handoff(last_response.instruction.instr_id);
        resolve(last_response, 1, 64'h80006000, 1);
        #1;
        assert (restart_valid && !restart_ready)
        else $fatal(1, "younger retained restart setup for head fence");
        fence_scope = '{cause:REC_SYNCHRONIZATION, scope:REC_ARCHITECTURAL,
            boundary_valid:1'b1, boundary:last_response.instruction.instr_id - 64'd1,
            boundary_inclusive:1'b0, redirect_valid:1'b1, redirect_pc:64'h80007000};
        fv = 1;
        #1;
        assert (fr)
        else $fatal(1, "older head fence must supersede younger retained predictor restart");
        @(posedge clk);
        #1;
        @(negedge clk);
        fv = 0;
        assert (!restart_valid)
        else $fatal(1, "fence failed to cancel superseded branch restart");
        begin
            int fence_cycles;
            fence_cycles = 0;
            while (!fd) begin
                @(negedge clk);
                #1;
                fence_cycles++;
                assert (fence_cycles < RAS_ACTION_LOG_ENTRIES + 20)
                else $fatal(1, "older fence progress after branch cancellation");
            end
        end
        assert (lookups == lookup_delivered + lookup_cancelled)
        else
            $fatal(1, "lookup conservation");
        assert (offers == delivered + cancelled)
        else
            $fatal(1, "response conservation");
        $display("PASS predictor correction/restart/training/synchronization seed=%0d", seed);
        $finish;
    end
    initial begin
        #2000000ns;
        $fatal(1, "watchdog");
    end
endmodule
