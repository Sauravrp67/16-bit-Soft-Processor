`default_nettype none

module tb_csr_file;
    import eisoc_config_pkg::*;
    import eisoc_types_pkg::*;
    import eisoc_decode_pkg::*;
    import eisoc_execution_pkg::*;

    logic clk_i = 0;
    logic rst_ni = 0;
    csr_ctrl_t request_i;
    xlen_t source_i;
    prepared_csr_t prepared_o;
    logic illegal_o;
    logic [COMMIT_WIDTH-1:0] retirement_i;
    retirement_effects_t effects_i;
    xlen_t mstatus_o, mie_o, mip_o, mtvec_o, mepc_o, cycle_o, instret_o;
    logic [2:0] frm_o;
    logic [4:0] fflags_o;
    logic [PMP_ENTRIES-1:0][7:0] pmpcfg_o;
    logic [PMP_ENTRIES-1:0][PADDR_WIDTH-3:0] pmpaddr_o;

    always #5 clk_i <= ~clk_i;

    eisoc_csr_file dut(
        .clk_i, .rst_ni, .request_i, .source_i, .prepared_o, .illegal_o,
        .time_i(64'h123456789abcdef0), .external_pending_i(1'b0), .timer_pending_i(1'b0),
        .retirement_i, .effects_i, .trap_publish_i(1'b0), .trap_i('0),
        .mstatus_o, .mie_o, .mip_o, .mtvec_o, .mepc_o, .frm_o, .fflags_o,
        .cycle_o, .instret_o, .pmpcfg_o, .pmpaddr_o
    );

    initial begin
        string vector_path;
        integer handle, scanned, count;
        logic publish, expected_illegal;
        logic [11:0] address;
        logic [1:0] operation;
        logic read_intent, write_intent, immediate;
        xlen_t expected_old, expected_prepared, expected_status;
        xlen_t expected_cycle, expected_instret;
        logic [4:0] expected_flags;
        logic [2:0] expected_rounding;

        request_i = '0;
        source_i = '0;
        retirement_i = '0;
        effects_i = '0;
        count = 0;
        assert ($value$plusargs("vectors=%s", vector_path)) else $fatal(1, "missing CSR vectors");
        handle = $fopen(vector_path, "r");
        assert (handle != 0) else $fatal(1, "cannot open CSR vectors");
        repeat (2) @(negedge clk_i);
        rst_ni = 1'b1;
        while (!$feof(handle)) begin
            scanned = $fscanf(handle, "%h %h %h %h %h %h %h %h %h %h %h %h %h %h %h\n",
                address, operation, read_intent,
                write_intent, immediate, source_i, publish,
                expected_illegal, expected_old, expected_prepared, expected_status,
                expected_flags, expected_rounding, expected_cycle, expected_instret);
            assert (scanned == 15) else $fatal(1, "invalid CSR vector");
            request_i = '{valid:1'b1, address:address, operation:operation,
                read_intent:read_intent, write_intent:write_intent, immediate:immediate};
            retirement_i = '0;
            effects_i = '0;
            #1;
            assert (illegal_o == expected_illegal)
                else $fatal(1, "CM permission mismatch address=%h count=%0d", request_i.address, count);
            if (!illegal_o) begin
                assert (prepared_o.write_intent == write_intent && prepared_o.read_intent == read_intent)
                    else $fatal(1, "CM CSR intent mismatch count=%0d", count);
                assert (prepared_o.sampled_old == expected_old && prepared_o.prepared_value == expected_prepared)
                    else $fatal(1, "CM CSR mismatch address=%h count=%0d old=%h/%h prepared=%h/%h",
                        request_i.address, count, prepared_o.sampled_old, expected_old,
                        prepared_o.prepared_value, expected_prepared);
                if (publish) begin
                    retirement_i[0] = 1'b1;
                    effects_i[0].present[EFFECT_CSR] = 1'b1;
                    effects_i[0].csr = prepared_o;
                end
            end
            @(negedge clk_i);
            assert (mstatus_o == expected_status && fflags_o == expected_flags && frm_o == expected_rounding
                && cycle_o == expected_cycle && instret_o == expected_instret)
                else $fatal(1, "CM publication mismatch count=%0d status=%h/%h cycles=%h/%h instret=%h/%h",
                    count, mstatus_o, expected_status, cycle_o, expected_cycle, instret_o, expected_instret);
            count++;
        end
        $fclose(handle);
        $display("PASS CSR semantic vectors=%0d", count);
        $finish;
    end

    /* verilator lint_off UNUSEDSIGNAL */
    logic unused_observers;
    assign unused_observers = ^{prepared_o, mie_o, mip_o, mtvec_o, mepc_o, pmpcfg_o, pmpaddr_o};
    /* verilator lint_on UNUSEDSIGNAL */
endmodule

`default_nettype wire
