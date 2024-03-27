module tb_ras_recovery;
    import eisoc_config_pkg::*;
    import eisoc_types_pkg::*;
    import eisoc_isa_pkg::*;
    import eisoc_frontend_pkg::*;
    import eisoc_decode_pkg::*;
    import eisoc_predictor_pkg::*;
    logic clk = 0, rst = 0, av = 0, ar, tv = 0, tr, ov = 0, orr, rv = 0, cv = 0, cr, busy,
          top_valid;
    ras_action_record_t action = '0, records[$];
    predictor_train_t train = '0;
    instr_id_t owner = 0, next_id = 1;
    recovery_t recovery = '0;
    decode_correction_t correction = '0;
    pc_t top, committed_model[$], expected[$];
    ras_state_t spec_state, committed_state;
    ras_log_count_t count;
    int unsigned seed, random_state;
    int allocated = 0, inserted = 0, retired = 0, cancelled = 0;
    logic unused_values;
    assign unused_values = ^committed_state;
    always
        #5ns clk <= ~clk;
    eisoc_ras_recovery u_dut(clk,
                             rst,
                             av,
                             ar,
                             action,
                             tv,
                             tr,
                             train,
                             ov,
                             orr,
                             owner,
                             rv,
                             recovery,
                             cv,
                             cr,
                             correction,
                             busy,
                             top_valid,
                             top,
                             spec_state,
                             committed_state,
                             count);
    function automatic int
        unsigned rng();
        random_state ^= random_state << 13;
        random_state ^= random_state >> 17;
        random_state ^= random_state << 5;
        return random_state;
    endfunction
    task automatic stack_action
        (ref pc_t values[$],
         input ras_action_e operation,
         input pc_t address);
        if (operation inside {RAS_POP, RAS_POP_PUSH} && values.size() != 0)
            values.delete(values.size() - 1);
        if (operation inside {RAS_PUSH, RAS_POP_PUSH}) begin
            values.push_back(address);
            if (values.size() > RAS_ENTRIES)
                values.delete(0);
        end
    endtask
    task automatic check;
        assert (allocated + inserted == retired + cancelled + records.size())
        else
            $fatal(1, "action conservation");
        expected = committed_model;
        foreach (records[i])
            stack_action(expected, records[i].action, records[i].return_address);
        assert (!busy && int'(count) == records.size() && int'(spec_state.count) == expected.size())
        else
            $fatal(1, "counts log=%0d model=%0d stack=%0d expected=%0d next=%0d", count,
                   records.size(), spec_state.count, expected.size(), next_id);
        assert (top_valid == (expected.size() != 0 && !cv && !rv))
        else
            $fatal(1, "top availability");
        for (int i = 0; i < expected.size(); i++)
            assert (
                spec_state
                    .addresses[(int'(spec_state.next_push) + RAS_ENTRIES - expected.size() + i) %
                               RAS_ENTRIES] == expected[i])
            else
                $fatal(1, "replay contents");
        if (expected.size() != 0)
            assert (top == expected[expected.size() - 1])
            else
                $fatal(1, "top");
    endtask
    task automatic drain_replay;
        int timeout_cycles;
        timeout_cycles = 0;
        while (busy) begin
            assert (!tr && !ar && !top_valid)
            else
                $fatal(1, "reconstruction exposed");
            @(negedge clk);
            #1;
            timeout_cycles++;
            assert (timeout_cycles < RAS_ACTION_LOG_ENTRIES + 8)
            else
                $fatal(1, "replay progress");
        end
        check();
    endtask
    task automatic push_action
        (input ras_action_e op);
        @(negedge clk);
        av = 1;
        action = '{
            instr_id: next_id,
            stream_id: 64'd1,
            action: op,
            return_address: 64'h80000000 + next_id * 2,
            frontend_owned: 1'b1
        };
        #1;
        assert (ar)
        else
            $fatal(1, "action capacity");
        records.push_back(action);
        allocated++;
        next_id++;
        @(posedge clk);
        #1;
        @(negedge clk);
        av = 0;
        #1;
        check();
    endtask
    task automatic retire_first;
        @(negedge clk);
        tv = 1;
        train = '{
            instr_id: records[0].instr_id,
            pc: records[0].return_address - 64'd2,
            length: ILEN_16,
            cf_type: CF_DIRECT_JUMP,
            actual_taken: 1'b1,
            actual_target: 64'd0,
            ras_action: records[0].action
        };
        #1;
        assert (tr)
        else
            $fatal(1, "retirement blocked");
        stack_action(committed_model, train.ras_action, train.pc + 2);
        records.delete(0);
        retired++;
        @(posedge clk);
        #1;
        @(negedge clk);
        tv = 0;
        #1;
        check();
    endtask
    task automatic retire_and_push;
        @(negedge clk);
        tv = 1;
        av = 1;
        train = '{
            instr_id: records[0].instr_id,
            pc: records[0].return_address - 64'd2,
            length: ILEN_16,
            cf_type: CF_DIRECT_JUMP,
            actual_taken: 1'b1,
            actual_target: 64'd0,
            ras_action: records[0].action
        };
        action = '{
            instr_id: next_id,
            stream_id: 64'd1,
            action: RAS_PUSH,
            return_address: 64'h80000000 + next_id * 2,
            frontend_owned: 1'b1
        };
        #1;
        assert (tr && ar)
        else
            $fatal(1, "simultaneous RAS admission");
        stack_action(committed_model, train.ras_action, train.pc + 2);
        records.delete(0);
        retired++;
        records.push_back(action);
        allocated++;
        next_id++;
        @(posedge clk);
        #1;
        @(negedge clk);
        tv = 0;
        av = 0;
        #1;
        check();
    endtask
    task automatic blocked_correction;
        @(negedge clk);
        cv = 1;
        correction = '0;
        correction.instr_id = next_id;
        correction.authoritative_ras = RAS_PUSH;
        correction.restart_pc = 64'h5678;
        #1;
        assert (!cr && tr)
        else
            $fatal(1, "full correction must permit older retirement");
        retire_first();
        assert (cr)
        else
            $fatal(1, "retirement must free correction capacity");
        records.push_back(ras_action_record_t'{
            instr_id: next_id,
            stream_id: 64'd0,
            action: RAS_PUSH,
            return_address: 64'h5678,
            frontend_owned: 1'b1
        });
        inserted++;
        next_id++;
        @(posedge clk);
        #1;
        @(negedge clk);
        cv = 0;
        #1;
        drain_replay();
    endtask
    task automatic recover
        (input instr_id_t boundary,
         input bit frontend_only);
        ras_action_record_t keep[$];
        keep.delete();
        @(negedge clk);
        rv = 1;
        recovery = '{
            cause: REC_BRANCH,
            scope: frontend_only ? REC_FRONTEND_ONLY : REC_ARCHITECTURAL,
            boundary_valid: 1'b1,
            boundary: boundary,
            boundary_inclusive: 1'b0,
            redirect_valid: 1'b0,
            redirect_pc: 64'd0
        };
        foreach (records[i])
            if (records[i].instr_id <= boundary || (frontend_only && !records[i].frontend_owned))
                keep.push_back(records[i]);
        cancelled += records.size() - keep.size();
        records = keep;
        @(posedge clk);
        #1;
        @(negedge clk);
        rv = 0;
        #1;
    endtask
    task automatic repair
        (input instr_id_t identity,
         input ras_action_e op);
        ras_action_record_t keep[$];
        bit existing;
        keep.delete();
        @(negedge clk);
        cv = 1;
        correction = '0;
        correction.instr_id = identity;
        correction.authoritative_ras = op;
        correction.restart_pc = 64'h1234;
        #1;
        assert (cr)
        else
            $fatal(1, "correction capacity");
        foreach (records[i])
            if (records[i].instr_id != identity &&
                (records[i].instr_id < identity || !records[i].frontend_owned))
                keep.push_back(records[i]);
        existing = 0;
        foreach (records[i])
            if (records[i].instr_id == identity)
                existing = 1;
        cancelled += records.size() - keep.size() - (existing && op != RAS_NONE ? 1 : 0);
        if (op != RAS_NONE && !existing)
            inserted++;
        if (op != RAS_NONE)
            keep.push_back(ras_action_record_t'{
                instr_id: identity,
                stream_id: 64'd0,
                action: op,
                return_address: 64'h1234,
                frontend_owned: 1'b1
            });
        keep.sort() with(item.instr_id);
        records = keep;
        @(posedge clk);
        #1;
        @(negedge clk);
        cv = 0;
        #1;
        drain_replay();
    endtask
    initial begin
        if (!$value$plusargs("SEED=%d", seed))
            seed = 2026;
        random_state = seed;
        if ($test$plusargs("TRACE")) begin
            $dumpfile("ras_recovery.fst");
            $dumpvars;
        end
        repeat (2) @(posedge clk)
            ;
        @(negedge clk);
        rst = 1;
        repeat (RAS_ACTION_LOG_ENTRIES - 1)
            push_action(RAS_PUSH);
        assert (!ar)
        else
            $fatal(1, "reserved correction slot");
        retire_first();
        push_action(RAS_PUSH);
        repair(next_id, RAS_PUSH);
        next_id++;
        assert (int'(count) == RAS_ACTION_LOG_ENTRIES)
        else
            $fatal(1, "correction reserve");
        blocked_correction();
        retire_first();
        recover(records[1].instr_id, 0);
        recover(records[0].instr_id, 0);
        tv = 1;
        drain_replay();
        tv = 0;
        retire_and_push();
        repeat (5)
            push_action(RAS_PUSH);
        recover(records[4].instr_id, 0);
        while (u_dut.phase_q != u_dut.REPLAY) begin
            @(negedge clk);
            #1;
        end
        assert (busy)
        else
            $fatal(1, "second recovery must interrupt replay");
        recover(records[1].instr_id, 0);
        drain_replay();
        @(negedge clk);
        ov = 1;
        owner = records[0].instr_id;
        #1;
        assert (orr)
        else
            $fatal(1, "ownership transfer");
        records[0].frontend_owned = 0;
        @(posedge clk);
        #1;
        @(negedge clk);
        ov = 0;
        push_action(RAS_PUSH);
        recover(0, 1);
        drain_replay();
        repair(next_id, RAS_PUSH);
        next_id++;
        repair(records[records.size() - 1].instr_id, RAS_PUSH);
        repair(records[records.size() - 1].instr_id, RAS_POP);
        repair(records[records.size() - 1].instr_id, RAS_POP_PUSH);
        repair(records[records.size() - 1].instr_id, RAS_NONE);
        for (int i = 0; i < 200; i++) begin
            push_action(ras_action_e'(1 + rng() % 3));
            if (rng() % 3 == 0 && records.size() > 1) begin
                recover(records[0].instr_id, 0);
                drain_replay();
            end
            if (rng() % 2 == 0 && records.size() != 0)
                retire_first();
        end
        $display("PASS action-log reconstruction, ownership and capacity seed=%0d", seed);
        $finish;
    end
endmodule
