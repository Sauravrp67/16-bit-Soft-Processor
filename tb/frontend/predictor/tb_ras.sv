module tb_ras;
    import eisoc_config_pkg::*;
    import eisoc_types_pkg::*;
    import eisoc_frontend_pkg::*;
    import eisoc_predictor_pkg::*;
    logic clk = 0, rst = 0, valid = 0, restore = 0, top_valid;
    ras_action_e action = RAS_NONE;
    pc_t address = 0, top;
    ras_state_t state_value, snapshot = '0;
    pc_t model[$];
    int unsigned random_state, seed;
    string model_dir;
    int fd, scanned, expected_count;
    logic [1 : 0] vector_action;
    pc_t vector_link, expected_address;
    always
        #5ns clk <= ~clk;
    eisoc_ras u_dut(clk,
                    rst,
                    top_valid,
                    top,
                    valid,
                    action,
                    address,
                    state_value,
                    restore,
                    snapshot);
    function automatic int
        unsigned rng();
        random_state ^= random_state << 13;
        random_state ^= random_state >> 17;
        random_state ^= random_state << 5;
        return random_state;
    endfunction
    task automatic check;
        assert (int'(state_value.count) == model.size() && top_valid == (model.size() != 0))
        else
            $fatal(1, "count got=%0d expected=%0d valid=%b", state_value.count, model.size(),
                   top_valid);
        if (model.size() != 0)
            assert (top == model[model.size() - 1])
            else
                $fatal(1, "old top");
        for (int i = 0; i < model.size(); i++)
            assert (state_value
                        .addresses[(int'(state_value.next_push) + RAS_ENTRIES - model.size() + i) %
                                   RAS_ENTRIES] == model[i])
            else
                $fatal(1, "stack contents");
    endtask
    task automatic apply
        (input ras_action_e operation,
         input pc_t link);
        @(negedge clk);
        valid = 1;
        action = operation;
        address = link;
        #1;
        check();
        if (operation inside {RAS_POP, RAS_POP_PUSH} && model.size() != 0)
            model.delete(model.size() - 1);
        if (operation inside {RAS_PUSH, RAS_POP_PUSH}) begin
            model.push_back(link);
            if (model.size() > RAS_ENTRIES)
                model.delete(0);
        end
        @(posedge clk);
        #1;
        check();
    endtask
    initial begin
        if (!$value$plusargs("SEED=%d", seed))
            seed = 2026;
        random_state = seed;
        if ($test$plusargs("TRACE")) begin
            $dumpfile("ras.fst");
            $dumpvars;
        end
        repeat (2) @(posedge clk)
            ;
        @(negedge clk);
        rst = 1;
        apply(RAS_POP, 0);
        apply(RAS_POP_PUSH, 2);
        for (int i = 0; i < 2 * RAS_ENTRIES; i++)
            apply(RAS_PUSH, 64'(i));
        snapshot = state_value;
        for (int i = 0; i < 2 * RAS_ENTRIES; i++)
            apply(RAS_POP, 0);
        @(negedge clk);
        restore = 1;
        action = RAS_PUSH;
        address = 999;
        model.delete();
        for (int i = 0; i < RAS_ENTRIES; i++)
            model.push_back(snapshot.addresses[(int'(snapshot.next_push) + i) % RAS_ENTRIES]);
        @(posedge clk);
        #1;
        check();
        @(negedge clk);
        restore = 0;
        valid = 0;
        for (int i = 0; i < 3000; i++)
            apply(ras_action_e'(rng() % 4), 64'(rng()));
        @(negedge clk);
        rst = 0;
        valid = 0;
        @(posedge clk);
        #1;
        model.delete();
        @(negedge clk);
        rst = 1;
        if ($value$plusargs("MODEL_DIR=%s", model_dir)) begin
            fd = $fopen({model_dir, "/ras_model.txt"}, "r");
            assert (fd != 0)
            else
                $fatal(1, "reference vectors missing");
            for (int t = 0; t < 2000; t++) begin
                scanned = $fscanf(fd, "%h %h %h", vector_action, vector_link, expected_count);
                assert (scanned == 3)
                else
                    $fatal(1, "reference header");
                apply(ras_action_e'(vector_action), vector_link);
                assert (int'(state_value.count) == expected_count)
                else
                    $fatal(1, "Python count");
                for (int i = 0; i < RAS_ENTRIES; i++) begin
                    scanned = $fscanf(fd, "%h", expected_address);
                    assert (scanned == 1)
                    else
                        $fatal(1, "reference address");
                    if (i < expected_count)
                        assert (state_value.addresses[(int'(state_value.next_push) + RAS_ENTRIES -
                                                       expected_count + i) %
                                                      RAS_ENTRIES] == expected_address)
                        else
                            $fatal(1, "Python stack contents");
                end
            end
            $fclose(fd);
        end
        $display("PASS RAS full-state restore/overflow/pop-push/random seed=%0d", seed);
        $finish;
    end
endmodule
