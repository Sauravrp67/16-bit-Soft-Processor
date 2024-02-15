`default_nettype none
package eisoc_fetch_pkg;
    import eisoc_config_pkg::*;
    import eisoc_types_pkg::*;
    import eisoc_isa_pkg::*;
    import eisoc_frontend_pkg::*;
    import eisoc_predictor_pkg::*;

    import eisoc_decode_pkg::*;

    localparam int FETCH_BUFFER_SLOTS = FETCH_BUFFER_BYTES / 2;
    localparam int FTQ_OWNER_SLOTS = FETCH_PARCELS + 1;
    typedef logic[FETCH_PARCELS - 1 : 0] fetch_parcel_mask_t;
    typedef logic[count_width(FETCH_BUFFER_SLOTS) - 1 : 0] fetch_buffer_count_t;
    typedef logic[count_width(FETCH_BUFFER_BYTES) - 1 : 0] fetch_buffer_byte_count_t;
    typedef struct packed {
        fetch_req_id_t request_id;
        paddr_t block_addr;
        fetch_parcel_mask_t requested_parcels;
    } fetch_block_req_t;
    typedef struct packed {
        fetch_req_id_t request_id;
        fetch_data_t data;
        fetch_parcel_mask_t data_valid;
        fetch_parcel_mask_t access_fault;
    } fetch_block_rsp_t;
    typedef logic[FTQ_OWNER_SLOTS - 1 : 0] ftq_owner_mask_t;
    typedef struct packed {
        ftq_ref_t ftq_ref;
        instr_id_t instr_id;
    } ftq_release_t;
    typedef struct packed {
        logic valid;
        logic [15 : 0] lower_halfword;
        pc_t original_pc;
        pc_t expected_next_pc;
        stream_id_t stream_id;
        ftq_ref_t origin_ftq;
        fetch_req_id_t origin_request_id;
        btb_lookup_rsp_t origin_lookup;
    } fetch_carry_t;
    typedef struct packed {
        fetched_instr_t instruction;
        fetch_req_id_t origin_request_id;
        btb_lookup_rsp_t origin_lookup;
    } fetch_candidate_t;
    typedef enum logic [1 : 0] {
        FETCH_RUNNING,
        FETCH_INDIRECT_WAIT,
        FETCH_FAULT_WAIT,
        FETCH_SYNC_WAIT
    } fetch_stop_reason_e;

    localparam int BACKEND_RELEASE_CAPACITY = ROB_ENTRIES + DISPATCH_BUFFER_DEPTH;
    localparam int FTQ_EXTERNAL_RELEASES =
        BACKEND_RELEASE_CAPACITY + DECODE_BUFFER_ENTRIES + COMMIT_WIDTH;
    localparam int FTQ_RELEASE_PORTS = FTQ_EXTERNAL_RELEASES + FETCH_BUFFER_SLOTS;
    typedef logic[count_width(FTQ_ENTRIES) - 1 : 0] ftq_count_t;
    typedef logic[count_width(FTQ_RELEASE_PORTS) - 1 : 0] ftq_release_count_t;
    typedef ftq_release_t[FTQ_RELEASE_PORTS - 1 : 0] ftq_release_batch_t;
    typedef ftq_release_t[FTQ_EXTERNAL_RELEASES - 1 : 0] ftq_external_releases_t;
    typedef logic[count_width(FTQ_EXTERNAL_RELEASES) - 1 : 0] ftq_external_count_t;
    typedef ftq_release_t[FETCH_BUFFER_SLOTS - 1 : 0] fetch_cancel_batch_t;
    typedef struct packed {
        logic allocated;
        generation_t generation;
        btb_lookup_req_t origin;
        btb_lookup_rsp_t lookup;
        ftq_owner_mask_t owners_valid;
        instr_id_t [FTQ_OWNER_SLOTS - 1 : 0] owners;
    } ftq_entry_t;
    typedef enum logic [2 : 0] {
        TRACK_LOOKUP,
        TRACK_ACCESS,
        TRACK_ISSUE,
        TRACK_IN_FLIGHT,
        TRACK_RESPONSE
    } fetch_track_state_e;
    typedef struct packed {
        logic valid;
        logic stale;
        logic lookup_pending;
        fetch_track_state_e state;
        btb_lookup_req_t origin;
        btb_lookup_rsp_t lookup;
        fetch_parcel_mask_t requested;
        fetch_block_rsp_t response;
        logic misaligned;
    } fetch_tracking_entry_t;
    typedef struct packed {
        btb_lookup_req_t origin;
        btb_lookup_rsp_t lookup;
        fetch_block_rsp_t response;
        logic misaligned;
    } fetch_ordered_block_t;

    function automatic int
        unsigned byte_charge(input fetched_instr_t unused_instruction);
        int known;
        known = $countones(unused_instruction.raw_byte_valid);
        if (!unused_instruction.fault.valid && unused_instruction.length == ILEN_32)
            return 4;
        return known > 2 ? known : 2;
    endfunction

    function automatic pc_t block_base
        (input pc_t pc);
        return pc & ~(pc_t'(FETCH_BYTES) - 1);
    endfunction
endpackage
`default_nettype wire
