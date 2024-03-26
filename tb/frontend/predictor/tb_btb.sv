module tb_btb;
    import eisoc_config_pkg::*;
    import eisoc_types_pkg::*;
    import eisoc_isa_pkg::*;
    import eisoc_frontend_pkg::*;
    import eisoc_predictor_pkg::*;
    logic clk = 0, rst = 0, invalidate = 0, update = 0;
    pc_t lookup_pc = 0;
    predictor_train_t training = '0;
    btb_candidate_t candidate;
    string model_dir;
    int fd, scanned, mode;
    pc_t vector_pc, vector_target, vector_lookup, expected_target;
    logic expected_hit;
    logic [FETCH_OFFSET_W - 1 : 0] expected_offset;
    logic unused_candidate;
    assign unused_candidate = ^candidate;
    always
        #5ns clk <= ~clk;
    eisoc_btb u_dut(clk,
                    rst,
                    invalidate,
                    lookup_pc,
                    candidate,
                    update,
                    training);
    task automatic install
        (input pc_t pc,
         input pc_t target);
        @(negedge clk);
        update = 1;
        training = '{
            instr_id: 64'd0,
            pc: pc,
            length: ILEN_32,
            cf_type: CF_INDIRECT_JUMP,
            actual_taken: 1'b1,
            actual_target: target,
            ras_action: RAS_NONE
        };
        @(posedge clk);
        #1;
        @(negedge clk);
        update = 0;
    endtask
    task automatic check
        (input pc_t pc,
         input bit hit,
         input pc_t target);
        lookup_pc = pc;
        #1;
        assert (candidate.hit == hit)
        else
            $fatal(1, "BTB hit %h", pc);
        if (hit)
            assert (candidate.entry.target == target)
            else
                $fatal(1, "BTB target");
    endtask
    initial begin
        if ($test$plusargs("TRACE")) begin
            $dumpfile("btb.fst");
            $dumpvars;
        end
        repeat (2) @(posedge clk)
            ;
        @(negedge clk);
        rst = 1;
        check(0, 0, 0);
        for (int s = 0; s < BTB_SETS; s++) begin
            for (int w = 0; w < BTB_WAYS; w++)
                install(pc_t'(int'((s + w * BTB_SETS) * FETCH_BYTES + 2)), pc_t'(int'(100 + w)));
            for (int w = 0; w < BTB_WAYS; w++)
                check(pc_t'(int'((s + w * BTB_SETS) * FETCH_BYTES)), 1, pc_t'(int'(100 + w)));
            install(pc_t'(s * FETCH_BYTES + 4), 999);
            check(pc_t'(s * FETCH_BYTES), 1, 999);
            check(pc_t'(s * FETCH_BYTES + 6), 0, 0);
            install(pc_t'(int'((s + BTB_WAYS * BTB_SETS) * FETCH_BYTES)), 777);
            check(pc_t'(s * FETCH_BYTES), 0, 0);
            check(pc_t'(int'((s + BTB_SETS) * FETCH_BYTES)), 1, 101);
        end
        install(64'h8000000000000002, 88);
        check(64'h8000000000000000, 1, 88);
        check(0, 0, 0);
        lookup_pc = 64'h8000000000000000;
        @(negedge clk);
        update = 1;
        training = '{
            instr_id: 64'd0,
            pc: 64'h8000000000000002,
            length: ILEN_32,
            cf_type: CF_INDIRECT_JUMP,
            actual_taken: 1'b1,
            actual_target: 64'd99,
            ras_action: RAS_NONE
        };
        #1;
        assert (candidate.hit && candidate.entry.target == 88)
        else
            $fatal(1, "BTB old-value collision");
        @(posedge clk);
        #1;
        assert (candidate.entry.target == 99)
        else
            $fatal(1, "BTB updated value");
        @(negedge clk);
        invalidate = 1;
        update = 1;
        @(posedge clk);
        #1;
        @(negedge clk);
        invalidate = 0;
        update = 0;
        check(64'h8000000000000000, 0, 0);
        if ($value$plusargs("MODEL_DIR=%s", model_dir)) begin
            fd = $fopen({model_dir, "/btb_model.txt"}, "r");
            assert (fd != 0)
            else
                $fatal(1, "BTB model file");
            for (int t = 0; t < 2000; t++) begin
                scanned = $fscanf(fd, "%h %h %h %h %h %h %h", mode, vector_pc, vector_target,
                                  vector_lookup, expected_hit, expected_target, expected_offset);
                assert (scanned == 7)
                else
                    $fatal(1, "BTB model record");
                if (mode == 1)
                    install(vector_pc, vector_target);
                else if (mode == 2) begin
                    @(negedge clk);
                    invalidate = 1;
                    @(posedge clk);
                    #1;
                    @(negedge clk);
                    invalidate = 0;
                end
                check(vector_lookup, expected_hit, expected_target);
                if (expected_hit)
                    assert (candidate.entry.branch_offset == expected_offset &&
                            candidate.entry.cf_type == CF_INDIRECT_JUMP &&
                            candidate.entry.length == ILEN_32)
                    else
                        $fatal(1, "BTB model metadata");
            end
            $fclose(fd);
        end
        $display("PASS BTB all sets, replacement, same-block update, high tags and invalidation");
        $finish;
    end
endmodule
