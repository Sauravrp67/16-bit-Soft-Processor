`default_nettype none
package eisoc_predictor_pkg;
    import eisoc_config_pkg::*;
    import eisoc_types_pkg::*;
    import eisoc_isa_pkg::*;
    import eisoc_frontend_pkg::*;
    import eisoc_decode_pkg::*;

    localparam int BHT_IDX_W = index_width(BHT_ENTRIES);
    localparam int BTB_SET_W = index_width(BTB_SETS);
    localparam int BTB_WAY_W = index_width(BTB_WAYS);
    localparam int FETCH_OFFSET_W = $clog2(FETCH_BYTES);
    localparam int BTB_TAG_W = $bits(pc_t) - FETCH_OFFSET_W - $clog2(BTB_SETS);
    localparam int RAS_ACTION_LOG_ENTRIES = ROB_ENTRIES + DISPATCH_BUFFER_DEPTH +
                                            DECODE_BUFFER_ENTRIES + FETCH_BUFFER_BYTES / 2 +
                                            FETCH_PARCELS + 1;
    localparam int TRAINING_ENTRIES = 2 * COMMIT_WIDTH;
    typedef logic[count_width(RAS_ACTION_LOG_ENTRIES) - 1 : 0] ras_log_count_t;
    typedef logic[count_width(TRAINING_ENTRIES) - 1 : 0] training_count_t;
    typedef logic[BHT_IDX_W - 1 : 0] bht_idx_t;
    typedef logic[BTB_SET_W - 1 : 0] btb_set_idx_t;
    typedef logic[BTB_WAY_W - 1 : 0] btb_way_idx_t;
    typedef logic[BTB_TAG_W - 1 : 0] btb_tag_t;
    typedef struct packed {
        logic valid;
        btb_tag_t tag;
        logic [FETCH_OFFSET_W - 1 : 0] branch_offset;
        control_flow_e cf_type;
        instr_len_e length;
        pc_t target;
    } btb_entry_t;
    typedef struct packed {
        logic hit;
        pc_t block_pc;
        btb_entry_t entry;
    } btb_candidate_t;
    typedef struct packed {
        pc_t pc;
        fetch_req_id_t request_id;
        stream_id_t stream_id;
        ftq_ref_t ftq_ref;
    } btb_lookup_req_t;
    typedef struct packed {
        btb_lookup_req_t request;
        btb_candidate_t candidate;
    } btb_lookup_rsp_t;
    typedef struct packed {
        logic valid;
        control_flow_e cf_type;
        ras_action_e ras_action;
        xlen_t immediate;
        instr_len_e length;
        arch_reg_idx_t rd;
        arch_reg_idx_t rs1;
    } branch_predecode_t;
    typedef struct packed {
        fetched_instr_t instruction;
        fetch_req_id_t origin_request_id;
        btb_lookup_rsp_t lookup;
    } prediction_req_t;
    typedef struct packed {
        fetched_instr_t instruction;
        prediction_t prediction;
    } prediction_rsp_t;
    typedef struct packed {
        instr_id_t instr_id;
        stream_id_t stream_id;
        ras_action_e action;
        pc_t return_address;
        logic frontend_owned;
    } ras_action_record_t;
    typedef struct packed {
        instr_id_t instr_id;
        pc_t pc;
        instr_len_e length;
        control_flow_e cf_type;
        logic actual_taken;
        pc_t actual_target;
        ras_action_e ras_action;
    } predictor_train_t;
    typedef struct packed { logic accepted,correct,restart,rejected,fault; } resolution_verdict_t;
    typedef struct packed {
        instr_id_t instr_id;
        logic actual_taken;
        pc_t actual_target;
        pc_t actual_next_pc;
        logic fault_valid;
        logic live;
        fetched_instr_t instruction;
    } branch_resolution_t;
    typedef struct packed {
        pc_t [RAS_ENTRIES - 1 : 0] addresses;
        logic [index_width(RAS_ENTRIES) - 1 : 0] next_push;
        logic [count_width(RAS_ENTRIES) - 1 : 0] count;
    } ras_state_t;
endpackage
`default_nettype wire
