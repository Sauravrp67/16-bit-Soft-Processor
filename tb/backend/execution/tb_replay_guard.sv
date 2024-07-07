`default_nettype none
module tb_replay_guard;
    import eisoc_config_pkg::*;
    import eisoc_types_pkg::*;
    import eisoc_frontend_pkg::*;
    import eisoc_backend_pkg::*;
    import eisoc_rob_pkg::*;

    logic clk = 0;
    always #5 clk <= ~clk;
    logic rst, blocked, active, valid, ready, out_valid, out_ready, discarded;
    rob_banks_t banks;
    backend_recovery_t request, offered;
    int checks;

    eisoc_replay_guard dut(.clk_i(clk), .rst_ni(rst), .banks_i(banks),
        .blocked_i(blocked), .reconstruction_active_i(active), .valid_i(valid),
        .ready_o(ready), .request_i(request), .valid_o(out_valid),
        .ready_i(out_ready), .request_o(offered), .discarded_o(discarded));

    task automatic check(input logic condition, input string description);
        checks++;
        assert (condition) else $fatal(1, "replay guard: %s", description);
    endtask

    task automatic tick;
        @(posedge clk); #1; @(negedge clk);
    endtask

    initial begin
        rst = 0; blocked = 0; active = 0; valid = 0; out_ready = 0;
        for (int bank = 0; bank < ROB_BANKS; bank++)
            for (int row = 0; row < ROB_ROWS; row++) banks[bank][row] = '0;
        request = '0; checks = 0;
        tick(); rst = 1;
        request.boundary_owner.parent.index = 1;
        request.boundary_owner.parent.generation = 3;
        request.boundary_owner.instr_id = 40;
        request.rename_command.scope.boundary_valid = 1;
        request.rename_command.scope.boundary = 40;
        request.rename_command.scope.scope = REC_ARCHITECTURAL;
        request.rename_command.scope.cause = REC_REPLAY;
        valid = 1; #1;
        check(ready && discarded && !out_valid, "stale owner drains without recovery");
        banks[bank_of(1)][row_of(1)].occupied = 1;
        banks[bank_of(1)][row_of(1)].live = 1;
        banks[bank_of(1)][row_of(1)].generation = 3;
        banks[bank_of(1)][row_of(1)].instruction.parent = request.boundary_owner.parent;
        banks[bank_of(1)][row_of(1)].instruction.decoded.fetched.instr_id = 40;
        #1; check(out_valid && !ready && offered == request, "live offer retained under backpressure");
        blocked = 1; #1; check(!out_valid && !ready && !discarded, "architectural boundary blocks live request");
        blocked = 0; out_ready = 1; tick(); active = 1; #1;
        check(!out_valid && ready && discarded, "accepted duplicate cannot repeat cleanup");
        request.rename_command.scope.boundary_inclusive = 1; #1;
        check(out_valid && !discarded, "inclusive scope extension remains eligible");
        tick(); #1; check(!out_valid && discarded, "extended duplicate drains");
        request.boundary_owner.parent.generation = 4;
        banks[bank_of(1)][row_of(1)].generation = 4;
        banks[bank_of(1)][row_of(1)].instruction.parent = request.boundary_owner.parent;
        #1; check(out_valid && !discarded, "reused physical ROB slot has fresh identity");
        banks[bank_of(1)][row_of(1)].fault.recorded = 1;
        #1; check(!out_valid && discarded, "faulted ordinary replay suppressed");
        valid = 0; tick();
        request = '0; request.rename_command.scope.scope = REC_ARCHITECTURAL;
        valid = 1; active = 0; #1; check(out_valid, "new committed restore admitted");
        tick(); active = 1; #1; check(discarded && !out_valid, "active committed duplicate drained");
        active = 0; valid = 0; tick(); valid = 1; #1;
        check(out_valid, "new committed transaction after reconstruction");
        rst = 0; tick(); #1; check(!out_valid && !ready, "reset has no acceptance");
        $display("PASS replay guard checks=%0d", checks);
        $finish;
    end
endmodule
`default_nettype wire
