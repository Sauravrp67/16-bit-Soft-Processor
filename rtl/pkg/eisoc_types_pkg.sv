`default_nettype none

package eisoc_types_pkg;

    import eisoc_config_pkg::*;

    function automatic int
        unsigned index_width(input int unsigned count);
        return(count <= 1) ? 1 : $clog2(count);
    endfunction

    function automatic int
        unsigned count_width(input int unsigned capacity);
        return(capacity <= 1) ? 1 : $clog2(64'(capacity) + 64'd1);
    endfunction

    typedef logic[XLEN - 1 : 0] xlen_t;
    typedef logic[63 : 0] pc_t;
    typedef logic[PADDR_WIDTH - 1 : 0] paddr_t;
    typedef logic[31 : 0] raw_instr_t;
    typedef logic[4 : 0] arch_reg_idx_t;
    typedef logic[FETCH_BITS - 1 : 0] fetch_data_t;
    typedef logic[index_width(FTQ_ENTRIES) - 1 : 0] ftq_idx_t;

    // L4.00 simulation-bring-up defaults, not frozen architecture parameters.

    typedef logic[63 : 0] fetch_req_id_t;
    typedef logic[63 : 0] stream_id_t;
    typedef logic[63 : 0] instr_id_t;
    typedef logic[63 : 0] generation_t;

    function automatic logic identity_can_advance
        (input logic [63 : 0] identity);
        return identity != 64'hffff_ffff_ffff_ffff;
    endfunction

    // Owners must gate allocation with identity_can_advance. Never wrap, even in

    // synthesis; the simulation assertion exposes a broken allocator immediately.

    function automatic logic [63 : 0] identity_successor
        (input logic [63 : 0] identity);
        if (!identity_can_advance(identity)) begin

            // synthesis translate_off
            $fatal(1, "EISOC_ID_EXHAUSTED: coordinated reset/drain required before reuse");

            // synthesis translate_on
            return identity;
        end
        return identity + 64'd1;
    endfunction
endpackage
`default_nettype wire
