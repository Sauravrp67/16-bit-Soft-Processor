`default_nettype none
module eisoc_rob
    import eisoc_config_pkg::*;
    import eisoc_types_pkg::*;
    import eisoc_isa_pkg::*;
    import eisoc_frontend_pkg::*;
    import eisoc_decode_pkg::*;
    import eisoc_backend_pkg::*;
    import eisoc_rename_pkg::*;
    import eisoc_rob_pkg::*;
    import eisoc_dispatch_pkg::*;
    import eisoc_fetch_pkg::*;
    import eisoc_frontend_integration_pkg::*;
(
    input logic clk_i,rst_ni,hold_i,
    output proposed_parents_t parents_o,
    output logic[RENAME_WIDTH-1:0] parent_valid_o,
    output logic exhaustion_o,
    input rename_count_t allocate_count_i,
    input renamed_bundle_t allocate_i,
    input retire_count_t retire_count_i,
    input logic[ROB_BANKS-1:0][ROB_ROWS-1:0] status_write_i,
    input rob_banks_t status_i,
    input logic recovery_fire_i,
    input recovery_t recovery_i,
    input logic reclaim_suffix_i,
    output backend_release_count_t cancel_count_o,
    output backend_release_batch_t cancel_o,
    output rob_banks_t banks_o,
    output rob_head_bundle_t head_o,
    output rob_idx_t head_index_o,tail_index_o,
    output rob_count_t occupancy_o,live_count_o
);
    rob_banks_t banks_q;
    rob_idx_t head_q,tail_q;
    rob_count_t count_q;
    assign banks_o=banks_q;
    assign head_index_o=head_q;assign tail_index_o=tail_q;
    assign occupancy_o=count_q;
    always_comb begin
        int slot;
        logic stopped;
        slot=0;stopped=!rst_ni || hold_i || recovery_fire_i || reclaim_suffix_i;
        parents_o='0;parent_valid_o='0;exhaustion_o=0;
        for(int l=0;l<RENAME_WIDTH;l++)begin
            slot=wrap_slot(int'(tail_q)+l);
            parents_o[l].index=rob_idx_t'(slot);
            if(l<ROB_ALLOC_WIDTH && l<ROB_ENTRIES-int'(count_q) && !stopped)begin
                if(!banks_q[bank_of(slot)][row_of(slot)].occupied && identity_can_advance(banks_q[bank_of(slot)][row_of(slot)].generation))begin
                    parents_o[l].generation=identity_successor(banks_q[bank_of(slot)][row_of(slot)].generation);
                    parent_valid_o[l]=1;
                end else begin exhaustion_o=1;stopped=1;end
            end else stopped=1;
        end
    end
    always_comb begin
        int slot;
        slot=0;
        for(int l=0;l<ROB_COMMIT_WIDTH;l++)begin
            head_o[l]='0;
            slot=wrap_slot(int'(head_q)+l);
            if(l<int'(count_q))head_o[l]=banks_q[bank_of(slot)][row_of(slot)];
        end
    end
    always_comb begin
        int slot;
        slot=0;
        live_count_o='0;cancel_count_o='0;
        for(int i=0;i<BACKEND_RELEASE_CAPACITY;i++)cancel_o[i]='0;
        for(int i=0;i<ROB_ENTRIES;i++)begin
            slot=wrap_slot(int'(head_q)+i);
            if(i<int'(count_q) && banks_q[bank_of(slot)][row_of(slot)].live)begin
                live_count_o=live_count_o+1'b1;
                if(recovery_fire_i && killed(recovery_i,banks_q[bank_of(slot)][row_of(slot)].instruction.decoded.fetched.instr_id))begin
                    cancel_o[cancel_count_o]='{ftq_ref:banks_q[bank_of(slot)][row_of(slot)].instruction.decoded.fetched.ftq_ref,
                        instr_id:banks_q[bank_of(slot)][row_of(slot)].instruction.decoded.fetched.instr_id};
                    cancel_count_o=cancel_count_o+1'b1;
                end
            end
        end
    end
    always_ff @(posedge clk_i)begin
        if(!rst_ni)begin
            head_q<=0;tail_q<=0;count_q<=0;
            for(int b=0;b<ROB_BANKS;b++)for(int r=0;r<ROB_ROWS;r++)banks_q[b][r]<='0;
        end else if(recovery_fire_i)begin
            // Preserve independently consumed cleanup obligations on an extension
            // edge; ownership invalidation below still has absolute priority.
            for(int b=0;b<ROB_BANKS;b++)for(int r=0;r<ROB_ROWS;r++)
                if(status_write_i[b][r] && banks_q[b][r].occupied)begin
                    banks_q[b][r].mapping_undo_consumed<=status_i[b][r].mapping_undo_consumed;
                    banks_q[b][r].cleanup_consumed<=status_i[b][r].cleanup_consumed;
                end
            for(int b=0;b<ROB_BANKS;b++)for(int r=0;r<ROB_ROWS;r++)
                if(banks_q[b][r].occupied && banks_q[b][r].live && killed(recovery_i,banks_q[b][r].instruction.decoded.fetched.instr_id))begin
                    banks_q[b][r].live<=0;banks_q[b][r].ftq_release_consumed<=1;
                end
        end else if(reclaim_suffix_i)begin
            count_q<=live_count_o;tail_q<=rob_idx_t'(wrap_slot(int'(head_q)+int'(live_count_o)));
            for(int b=0;b<ROB_BANKS;b++)for(int r=0;r<ROB_ROWS;r++)if(banks_q[b][r].occupied && !banks_q[b][r].live)begin
                banks_q[b][r].occupied<=0;
                // synthesis translate_off
                assert(banks_q[b][r].mapping_undo_consumed && banks_q[b][r].cleanup_consumed && banks_q[b][r].ftq_release_consumed)
                    else $fatal(1,"ROB erased unconsumed recovery record");
                // synthesis translate_on
            end
        end else begin
            for(int b=0;b<ROB_BANKS;b++)for(int r=0;r<ROB_ROWS;r++)if(status_write_i[b][r])begin
                banks_q[b][r]<=status_i[b][r];
                // synthesis translate_off
                assert(status_i[b][r].occupied==banks_q[b][r].occupied && status_i[b][r].live==banks_q[b][r].live &&
                       status_i[b][r].generation==banks_q[b][r].generation && status_i[b][r].instruction==banks_q[b][r].instruction)
                    else $fatal(1,"ROB status update changed ownership");
                // synthesis translate_on
            end
            for(int l=0;l<COMMIT_WIDTH;l++)if(l<int'(retire_count_i))begin
                banks_q[bank_of(wrap_slot(int'(head_q)+l))][row_of(wrap_slot(int'(head_q)+l))].occupied<=0;
                banks_q[bank_of(wrap_slot(int'(head_q)+l))][row_of(wrap_slot(int'(head_q)+l))].live<=0;
                // synthesis translate_off
                assert(complete(head_o[l]))else $fatal(1,"ROB retire beyond incomplete head");
                // synthesis translate_on
            end
            for(int l=0;l<RENAME_WIDTH;l++)if(l<int'(allocate_count_i))begin
                rob_entry_t entry;
                entry='0;entry.occupied=1;entry.live=1;entry.generation=parents_o[l].generation;
                entry.instruction=allocate_i[l];entry.required=obligations(allocate_i[l].decoded);
                if(allocate_i[l].decoded.disposition==DISP_EXCEPTION || allocate_i[l].decoded.exception.valid || allocate_i[l].decoded.fetched.fault.valid)begin
                    entry.fault.recorded=1;entry.fault.selection_complete=1;entry.fault.state_complete=1;
                    entry.fault.cause=allocate_i[l].decoded.exception.cause;
                    entry.fault.trap_value_valid=allocate_i[l].decoded.exception.fault_addr_valid || allocate_i[l].decoded.exception.raw_valid;
                    entry.fault.trap_value=allocate_i[l].decoded.exception.fault_addr_valid ? allocate_i[l].decoded.exception.fault_addr : 64'(allocate_i[l].decoded.exception.raw);
                end
                banks_q[bank_of(int'(parents_o[l].index))][row_of(int'(parents_o[l].index))]<=entry;
                // synthesis translate_off
                assert(parent_valid_o[l] && allocate_i[l].parent==parents_o[l])else $fatal(1,"ROB non-atomic parent allocation");
                // synthesis translate_on
            end
            head_q<=rob_idx_t'(wrap_slot(int'(head_q)+int'(retire_count_i)));
            tail_q<=rob_idx_t'(wrap_slot(int'(tail_q)+int'(allocate_count_i)));
            count_q<=rob_count_t'(int'(count_q)+int'(allocate_count_i)-int'(retire_count_i));
        end
    end
    // synthesis translate_off
    initial begin
        assert(ROB_ENTRIES%ROB_BANKS==0 && ROB_BANKS==ROB_ALLOC_WIDTH && ROB_COMMIT_WIDTH<=ROB_BANKS && ROB_COMMIT_WIDTH==COMMIT_WIDTH)
            else $fatal(1,"ROB unsupported bank geometry");
    end
    always @(posedge clk_i)if(rst_ni)begin
        assert(int'(count_q)<=ROB_ENTRIES && live_count_o<=count_q)else $fatal(1,"ROB occupancy conservation");
        assert(!(hold_i && (allocate_count_i!=0 || retire_count_i!=0)))else $fatal(1,"ROB admission during recovery");
    end
    // synthesis translate_on
endmodule
`default_nettype wire
