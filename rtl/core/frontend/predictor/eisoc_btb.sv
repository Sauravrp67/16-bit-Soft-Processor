`default_nettype none
module eisoc_btb
    (input logic clk_i, rst_ni, invalidate_i,
     input eisoc_types_pkg::pc_t lookup_pc_i,
     output eisoc_predictor_pkg::btb_candidate_t candidate_o,
     input logic update_valid_i,
     input eisoc_predictor_pkg::predictor_train_t update_i);
    import eisoc_config_pkg::*;
    import eisoc_types_pkg::*;
    import eisoc_frontend_pkg::*;
    import eisoc_predictor_pkg::*;
    btb_entry_t [BTB_SETS - 1 : 0][BTB_WAYS - 1 : 0] entries_q;
    btb_way_idx_t [BTB_SETS - 1 : 0] cursor_q;
    btb_set_idx_t lookup_set, update_set;
    btb_tag_t lookup_tag, update_tag;
    int selected;
    logic existing, unused_update;
    assign unused_update = ^update_i;
    assign lookup_set = btb_set_idx_t'((lookup_pc_i >> FETCH_OFFSET_W) & (pc_t'(BTB_SETS) - 64'd1));
    assign update_set = btb_set_idx_t'((update_i.pc >> FETCH_OFFSET_W) & (pc_t'(BTB_SETS) - 64'd1));
    assign lookup_tag = btb_tag_t'(lookup_pc_i >> (FETCH_OFFSET_W + $clog2(BTB_SETS)));
    assign update_tag = btb_tag_t'(update_i.pc >> (FETCH_OFFSET_W + $clog2(BTB_SETS)));

    always_comb begin
        candidate_o = '0;
        candidate_o.block_pc = lookup_pc_i & ~(pc_t'(FETCH_BYTES) - 64'd1);
        for (int w = 0; w < BTB_WAYS; w++) begin
            if (entries_q[lookup_set][w].valid && entries_q[lookup_set][w].tag == lookup_tag &&
                entries_q[lookup_set][w].branch_offset >= FETCH_OFFSET_W'(lookup_pc_i)) begin
                candidate_o.hit = rst_ni && !invalidate_i;
                candidate_o.entry = entries_q[lookup_set][w];
            end
        end
        selected = int'(cursor_q[update_set]);
        existing = 0;
        for (int w = BTB_WAYS - 1; w >= 0; w--)
            if (!entries_q[update_set][w].valid)
                selected = w;
        for (int w = 0; w < BTB_WAYS; w++)
            if (entries_q[update_set][w].valid && entries_q[update_set][w].tag == update_tag) begin
                selected = w;
                existing = 1;
            end
    end
    always_ff @(posedge clk_i) begin
        if (!rst_ni || invalidate_i) begin
            for (int s = 0; s < BTB_SETS; s++) begin
                cursor_q[s] <= '0;
                for (int w = 0; w < BTB_WAYS; w++)
                    entries_q[s][w].valid <= 0;
            end
        end else if (update_valid_i && update_i.actual_taken && update_i.cf_type != CF_NONE) begin
            entries_q[update_set][selected] <= '{
                valid: 1'b1,
                tag: update_tag,
                branch_offset: FETCH_OFFSET_W'(update_i.pc),
                cf_type: update_i.cf_type,
                length: update_i.length,
                target: update_i.actual_target
            };
            if (!existing)
                cursor_q[update_set] <= btb_way_idx_t'((selected + 1) % BTB_WAYS);
        end
    end
    for (genvar s = 0; s < BTB_SETS; s++) begin : gen_sets
        for (genvar a = 0; a < BTB_WAYS; a++) begin : gen_way_a
            for (genvar b = a + 1; b < BTB_WAYS; b++) begin : gen_way_b
                assert property (@(posedge clk_i) disable iff(!rst_ni) !(
                    entries_q[s][a].valid && entries_q[s][b].valid &&
                    entries_q[s][a].tag == entries_q[s][b].tag));
            end
        end
    end
endmodule
`default_nettype wire
