module tb_bht;
    import eisoc_config_pkg::*;
    import eisoc_types_pkg::*;
    logic clk = 0, rst = 0, update = 0, outcome = 0, taken;
    pc_t lookup_pc = 0, update_pc = 0;
    logic [1 : 0] counter;
    int model[BHT_ENTRIES];
    int unsigned seed, random_state;
    always
        #5ns clk <= ~clk;
    eisoc_bht u_dut(clk,
                    rst,
                    lookup_pc,
                    taken,
                    counter,
                    update,
                    update_pc,
                    outcome);
    function automatic int
        unsigned rng();
        random_state ^= random_state << 13;
        random_state ^= random_state >> 17;
        random_state ^= random_state << 5;
        return random_state;
    endfunction
    task automatic train
        (input pc_t pc,
         input bit direction);
        @(negedge clk);
        lookup_pc = pc;
        update_pc = pc;
        update = 1;
        outcome = direction;
        #1;
        assert (int'(counter) == model[int'((pc / 2) % pc_t'(BHT_ENTRIES))])
        else
            $fatal(1, "old read");
        @(posedge clk);
        if (direction) begin
            if (model[int'((pc / 2) % pc_t'(BHT_ENTRIES))] < 3)
                model[int'((pc / 2) % pc_t'(BHT_ENTRIES))]++;
        end else if (model[int'((pc / 2) % pc_t'(BHT_ENTRIES))] > 0)
            model[int'((pc / 2) % pc_t'(BHT_ENTRIES))]--;
        #1;
        assert (int'(counter) == model[int'((pc / 2) % pc_t'(BHT_ENTRIES))] && taken == counter[1])
        else
            $fatal(1, "counter transition");
    endtask
    initial begin
        if (!$value$plusargs("SEED=%d", seed))
            seed = 2026;
        random_state = seed;
        if ($test$plusargs("TRACE")) begin
            $dumpfile("bht.fst");
            $dumpvars;
        end
        foreach (model[i])
            model[i] = 1;
        repeat (2) @(posedge clk)
            ;
        @(negedge clk);
        rst = 1;
        for (int state_value = 0; state_value < 4; state_value++) begin
            for (int direction = 0; direction < 2; direction++) begin
                repeat (3)
                    train(0, 0);
                repeat (state_value)
                    train(0, 1);
                train(0, 1'(direction));
            end
        end
        train(2, 1);
        train(pc_t'(2 * BHT_ENTRIES + 2), 1);
        for (int i = 0; i < 2000; i++)
            train(pc_t'(rng()), 1'(rng()));
        @(negedge clk);
        update = 0;
        rst = 0;
        @(posedge clk);
        #1;
        assert (counter == 1)
        else
            $fatal(1, "reset");
        $display("PASS BHT transitions, collisions, aliases and random updates seed=%0d", seed);
        $finish;
    end
endmodule
