module tb_fetch_access;
    import eisoc_config_pkg::*;
    import eisoc_types_pkg::*;
    import eisoc_fetch_pkg::*;
    pc_t pc;
    fetch_parcel_mask_t execute_mask, applicable, permitted, fault;
    logic address_valid, misaligned;
    eisoc_fetch_access u_dut(pc,
                             execute_mask,
                             applicable,
                             permitted,
                             fault,
                             address_valid,
                             misaligned);
    initial begin
        if ($test$plusargs("TRACE")) begin
            $dumpfile("tb_fetch_access.fst");
            $dumpvars;
        end
        for (int start = 0; start < FETCH_PARCELS; start++) begin
            for (int denied = start; denied <= FETCH_PARCELS; denied++) begin
                pc = 64'h80000000 + pc_t'(2 * start);
                execute_mask = '1;
                if (denied < FETCH_PARCELS)
                    execute_mask[denied] = 0;
                #1;
                assert (address_valid && !misaligned)
                else
                    $fatal;
                for (int p = 0; p < FETCH_PARCELS; p++) begin
                    assert (applicable[p] == (p >= start))
                    else
                        $fatal;
                    assert (permitted[p] == (p >= start && p < denied))
                    else
                        $fatal;
                    assert (fault[p] == (p == denied))
                    else
                        $fatal;
                end
            end
        end
        pc = pc_t'(1) << PADDR_WIDTH;
        #1;
        assert (!address_valid && permitted == 0 && fault == 1)
        else
            $fatal;
        pc = 64'h80000001;
        #1;
        assert (misaligned && !address_valid && permitted == 0)
        else
            $fatal;
        $display("PASS parcel access qualification");
        $finish;
    end
endmodule
