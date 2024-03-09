`default_nettype none
module eisoc_ftq
    (input logic clk_i, rst_ni,
     input logic alloc_valid_i, continuation_i,
     output logic alloc_ready_o,
     input eisoc_predictor_pkg::btb_lookup_req_t alloc_i,
     output eisoc_frontend_pkg::ftq_ref_t alloc_ref_o,
     input logic [eisoc_config_pkg::FTQ_ENTRIES - 1 : 0] local_owner_i,
     input logic lookup_valid_i,
     input eisoc_predictor_pkg::btb_lookup_rsp_t lookup_i,
     input logic add_valid_i,
     input eisoc_fetch_pkg::ftq_release_t add_i,
     output logic add_ready_o,
     input eisoc_fetch_pkg::ftq_release_count_t release_count_i,
     input eisoc_fetch_pkg::ftq_release_batch_t release_i,
     output logic release_error_o,
     output eisoc_fetch_pkg::ftq_count_t free_count_o);
    import eisoc_config_pkg::*;
    import eisoc_types_pkg::*;
    import eisoc_frontend_pkg::*;
    import eisoc_fetch_pkg::*;
    ftq_entry_t [FTQ_ENTRIES - 1 : 0] entries_q, entries_d;
    int free_slot, free_count, owner_slot, slot;
    logic found;
    logic [63 : 0] allocated_refs_q, released_refs_q;
    int released, live_refs;

    always_comb begin
        free_slot = -1;
        free_count = 0;
        live_refs = 0;
        for (int i = 0; i < FTQ_ENTRIES; i++) begin
            if (!entries_q[i].allocated) begin
                if (free_slot == -1)
                    free_slot = i;
                free_count++;
            end
            live_refs += $countones(entries_q[i].owners_valid);
        end
        free_count_o = ftq_count_t'(free_count);
        alloc_ref_o = '0;
        alloc_ready_o = 0;
        if (free_slot >= 0) begin
            alloc_ref_o.index = ftq_idx_t'(free_slot);
            alloc_ref_o.generation = entries_q[free_slot].generation + 64'd1;
            alloc_ready_o = rst_ni && (continuation_i ? free_count > 0 : free_count > 1) &&
                            identity_can_advance(entries_q[free_slot].generation);
        end
        owner_slot = -1;
        add_ready_o = 0;
        if (int'(add_i.ftq_ref.index) < FTQ_ENTRIES) begin
            for (int j = 0; j < FTQ_OWNER_SLOTS; j++)
                if (!entries_q[add_i.ftq_ref.index].owners_valid[j] && owner_slot == -1)
                    owner_slot = j;
            add_ready_o = rst_ni && entries_q[add_i.ftq_ref.index].allocated &&
                          entries_q[add_i.ftq_ref.index].generation == add_i.ftq_ref.generation &&
                          owner_slot >= 0;
            for (int j = 0; j < FTQ_OWNER_SLOTS; j++)
                if (entries_q[add_i.ftq_ref.index].owners_valid[j] &&
                    entries_q[add_i.ftq_ref.index].owners[j] == add_i.instr_id)
                    add_ready_o = 0;
        end
    end
    always_comb begin
        entries_d = entries_q;
        release_error_o = 0;
        released = 0;
        slot = 0;
        found = 0;
        for (int k = 0; k < FTQ_RELEASE_PORTS; k++) begin
            if (k < int'(release_count_i)) begin
                slot = int'(release_i[k].ftq_ref.index);
                found = 0;
                if (slot < FTQ_ENTRIES && entries_d[slot].allocated &&
                    entries_d[slot].generation == release_i[k].ftq_ref.generation) begin
                    for (int j = 0; j < FTQ_OWNER_SLOTS; j++) begin
                        if (entries_d[slot].owners_valid[j] &&
                            entries_d[slot].owners[j] == release_i[k].instr_id) begin
                            entries_d[slot].owners_valid[j] = 0;
                            found = 1;
                        end
                    end
                end
                if (found)
                    released++;
                else
                    release_error_o = 1;
            end
        end
        if (lookup_valid_i && int'(lookup_i.request.ftq_ref.index) < FTQ_ENTRIES) begin
            slot = int'(lookup_i.request.ftq_ref.index);
            if (entries_q[slot].allocated && entries_q[slot].origin == lookup_i.request)
                entries_d[slot].lookup = lookup_i;
        end
        if (add_valid_i && add_ready_o) begin
            entries_d[add_i.ftq_ref.index].owners_valid[owner_slot] = 1;
            entries_d[add_i.ftq_ref.index].owners[owner_slot] = add_i.instr_id;
        end
        for (int i = 0; i < FTQ_ENTRIES; i++)
            if (entries_q[i].allocated && !local_owner_i[i] && entries_d[i].owners_valid == 0)
                entries_d[i].allocated = 0;
        if (alloc_valid_i && alloc_ready_o) begin
            entries_d[free_slot] = '0;
            entries_d[free_slot].allocated = 1;
            entries_d[free_slot].generation = alloc_ref_o.generation;
            entries_d[free_slot].origin = alloc_i;
            entries_d[free_slot].origin.ftq_ref = alloc_ref_o;
        end
    end
    always_ff @(posedge clk_i) begin
        if (!rst_ni) begin
            for (int i = 0; i < FTQ_ENTRIES; i++)
                entries_q[i] <= '0;
            allocated_refs_q <= 0;
            released_refs_q <= 0;
        end else begin
            entries_q <= entries_d;
            allocated_refs_q <= allocated_refs_q + 64'(add_valid_i && add_ready_o);
            released_refs_q <= released_refs_q + 64'(released);
            assert (allocated_refs_q == released_refs_q + 64'(live_refs))
            else
                $fatal(1, "FTQ references");
            assert (int'(release_count_i) <= FTQ_RELEASE_PORTS)
            else
                $fatal(1, "release batch");
            assert (!add_valid_i || add_ready_o)
            else
                $fatal(1, "FTQ publication without owner capacity");
            if (free_slot >= 0)
                assert (identity_can_advance(entries_q[free_slot].generation))
                else
                    $fatal(1, "FTQ generation exhausted");
        end
    end
endmodule
`default_nettype wire
