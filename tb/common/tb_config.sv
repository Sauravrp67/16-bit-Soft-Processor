`default_nettype none

module tb_config;
    import eisoc_config_pkg::*;
    import eisoc_types_pkg::*;
    timeunit 1ns;
    timeprecision 1ps;
    initial begin
`include "tb_config_checks.svh"
        assert ($bits(pc_t) == 64 && $bits(xlen_t) == XLEN)
        else
            $fatal(1, "address widths");
        assert ($bits(paddr_t) == PADDR_WIDTH)
        else
            $fatal(1, "physical width");
        assert ($bits(fetch_data_t) == FETCH_BITS)
        else
            $fatal(1, "fetch width");
        assert ($bits(ftq_idx_t) == $clog2(FTQ_ENTRIES))
        else
            $fatal(1, "FTQ width");
        assert (index_width(1) == 1 && index_width(2) == 1 && index_width(3) == 2 &&
                index_width(16) == 4 && index_width(17) == 5)
        else
            $fatal(1, "index helper");
        assert (count_width(0) == 1 && count_width(1) == 1 && count_width(2) == 2 &&
                count_width(3) == 2 && count_width(16) == 5 && count_width(32'hffff_ffff) == 32)
        else
            $fatal(1, "count helper");
        assert (count_width(FTQ_ENTRIES) == $clog2(FTQ_ENTRIES + 1))
        else
            $fatal(1, "FTQ occupancy");
        $display("PASS tb_config: registry comparisons and index/count geometry");
        $finish;
    end
endmodule
`default_nettype wire
