`default_nettype none
module eisoc_backend_allocation
    import eisoc_config_pkg::*;
    import eisoc_types_pkg::*;
    import eisoc_isa_pkg::*;
    import eisoc_opcode_pkg::*;
    import eisoc_frontend_pkg::*;
    import eisoc_decode_pkg::*;
    import eisoc_fetch_pkg::*;
    import eisoc_predictor_pkg::*;
    import eisoc_frontend_integration_pkg::*;
    import eisoc_backend_pkg::*;
    import eisoc_rename_pkg::*;
    import eisoc_rob_pkg::*;
    import eisoc_dispatch_pkg::*;
(
    input logic clk_i,rst_ni,
    input decode_out_count_t transfer_count_i,
    input decoded_bundle_t transfer_i,
    output decode_out_count_t capacity_o,
    input dispatch_credits_t credits_i,
    output rename_count_t admission_count_o,
    output dispatch_admissions_t admission_o,
    input logic[RENAME_WIDTH-1:0] completion_valid_i,
    input rob_completions_t completion_i,
    output logic[RENAME_WIDTH-1:0] completion_ready_o,completion_applied_o,
    input logic[RENAME_WIDTH-1:0] write_capacity_i,
    output logic[RENAME_WIDTH-1:0] write_accept_o,
    output rob_completions_t write_o,
    input logic branch_valid_i,
    input rob_resolution_t branch_i,
    output logic branch_ready_o,
    output logic frontend_resolution_valid_o,
    output branch_resolution_t frontend_resolution_o,
    input logic frontend_resolution_ready_i,
    input resolution_verdict_t frontend_verdict_i,
    input logic recovery_valid_i,recovery_capacity_i,
    input backend_recovery_t recovery_i,
    output logic recovery_ready_o,
    output logic scheduling_recovery_fire_o,
    output recovery_t scheduling_recovery_o,
    output logic frontend_recovery_valid_o,
    output recovery_t frontend_recovery_o,
    input logic frontend_recovery_ready_i,
    input logic frontend_restart_valid_i,frontend_restart_pending_i,
    input recovery_t frontend_restart_i,
    output logic frontend_restart_ready_o,
    input logic ordered_service_enable_i,
    output rob_head_bundle_t retirement_heads_o,
    input retire_count_t effects_capacity_i,
    output retire_count_t retire_offer_o,
    output retire_bundle_t retire_o,
    input retire_count_t retire_accept_i,
    output retire_count_t retired_count_o,
    output logic authorization_valid_o,
    input logic authorization_ready_i,
    output rob_entry_t head_service_o,
    output logic fault_valid_o,
    output logic cleanup_valid_o,
    output rob_cleanup_t cleanup_o,
    input logic cleanup_ready_i,
    output logic frontend_fence_valid_o,
    output recovery_t frontend_fence_o,
    input logic frontend_fence_ready_i,frontend_fence_done_i,
    output backend_release_count_t cancel_count_o,
    output backend_release_batch_t cancel_o,
    output rob_banks_t banks_o,
    output rob_count_t occupancy_o,live_count_o,
    output staging_count_t staging_count_o,
    output scalar_maps_t rat_o,rrat_o,
    output scalar_owners_t owners_o,
    output rename_checkpoints_t checkpoints_o,
    output logic recovery_active_o,protocol_error_o,exhaustion_o
);
    rob_banks_t banks,status_next;
    logic[ROB_BANKS-1:0][ROB_ROWS-1:0] status_write;
    rob_head_bundle_t heads;
    rob_idx_t head_index,tail_index;
    proposed_parents_t parents;
    logic[RENAME_WIDTH-1:0] parent_valid,vector_ready;
    rename_count_t offer_count,external_count,rename_feasible,dispatch_count;
    decoded_bundle_t offered;
    renamed_bundle_t candidates;
    staging_records_t unused_staging;
    scalar_masks_t unused_free;
    rename_retire_bundle_t rename_retire;
    rename_retire_count_t rename_retire_offer,rename_retire_feasible;
    rename_results_t rename_results;
    logic[RENAME_WIDTH-1:0] rename_result_valid,rename_result_ready,rename_result_qualified;
    checkpoint_releases_t rename_resolve;
    /* verilator lint_off UNUSEDSIGNAL */
    logic[RENAME_WIDTH-1:0] rename_resolve_valid,rename_resolve_qualified;
    /* verilator lint_on UNUSEDSIGNAL */
    logic rename_recovery_ready,rename_active,rename_done,rename_error,rename_exhaustion,rob_exhaustion;
    rename_recovery_cmd_t selected_command;
    logic recovery_fire,selected_external,selected_restart,selected_fence,command_valid;
    logic selected_qualified,hold_backend,reclaim_suffix;
    backend_release_count_t rob_cancels,staging_cancels;
    backend_release_batch_t rob_release,staging_release;
    backend_phase_e phase_q,phase_d;
    rename_recovery_cmd_t recovery_q,recovery_d;
    rob_idx_t cursor_q,cursor_d;
    rob_count_t walk_left_q,walk_left_d;
    logic undo_valid,undo_ready,rename_finish;
    rename_undo_t undo;
    logic fence_wait_q,fence_wait_d,fence_done_q,fence_done_d;
    rob_idx_t fence_slot_q,fence_slot_d;
    logic resolution_valid_q,resolution_valid_d,resolution_sent_q,resolution_sent_d;
    rob_resolution_t resolution_q,resolution_d;
    logic[index_width(RENAME_WIDTH)-1:0] rr_q[ROB_BANKS],rr_d[ROB_BANKS];
    logic[RENAME_WIDTH-1:0] report_live,report_result,report_fresh;
    rob_obligations_t contributions[RENAME_WIDTH];
    logic branch_live,branch_fresh,frontend_resolution_fire;
    logic resolution_fault_pending;
    logic status_error;
    logic[index_width(ROB_BANKS)-1:0] write_bank_q,write_bank_d;

    /* verilator lint_off UNUSEDSIGNAL */
    function automatic rob_entry_t read_entry(rob_idx_t slot);
        return banks[bank_of(int'(slot))][row_of(int'(slot))];
    endfunction
    function automatic logic owner_live(producer_ref_t owner);
        /* verilator lint_off UNUSEDSIGNAL */
        rob_entry_t e;
        /* verilator lint_on UNUSEDSIGNAL */e=read_entry(owner.parent.index);
        return e.occupied && e.live && e.generation==owner.parent.generation &&
            e.instruction.parent==owner.parent && e.instruction.decoded.fetched.instr_id==owner.instr_id;
    endfunction
    function automatic int find_instruction(instr_id_t id);
        for(int b=0;b<ROB_BANKS;b++)for(int r=0;r<ROB_ROWS;r++)
            if(banks[b][r].occupied && banks[b][r].live && banks[b][r].instruction.decoded.fetched.instr_id==id)
                return r*ROB_BANKS+b;
        return -1;
    endfunction
    /* verilator lint_on UNUSEDSIGNAL */
    assign banks_o=banks;
    assign scheduling_recovery_fire_o=recovery_fire;
    assign scheduling_recovery_o=selected_command.scope;
    assign recovery_active_o=phase_q!=BACKEND_IDLE || rename_active;
    assign hold_backend=recovery_active_o || recovery_fire;
    assign admission_count_o=dispatch_count;
    assign retired_count_o=retire_accept_i;
    assign retirement_heads_o=heads;
    assign exhaustion_o=rename_exhaustion || rob_exhaustion;
    assign reclaim_suffix=phase_q==BACKEND_RELEASE && !recovery_fire;
    assign frontend_resolution_fire=frontend_resolution_valid_o && frontend_resolution_ready_i;

    eisoc_dispatch_buffer u_staging(.clk_i,.rst_ni,.hold_i(recovery_active_o),.transfer_count_i,.transfer_i,.capacity_o,
        .offer_count_o(offer_count),.offer_o(offered),.dequeue_i(dispatch_count),.recovery_fire_i(recovery_fire),
        .recovery_i(selected_command.scope),.cancel_count_o(staging_cancels),.cancel_o(staging_release),
        .occupancy_o(staging_count_o),.records_o(unused_staging));
    eisoc_rob u_rob(.clk_i,.rst_ni,.hold_i(recovery_active_o),.parents_o(parents),.parent_valid_o(parent_valid),
        .exhaustion_o(rob_exhaustion),.allocate_count_i(dispatch_count),.allocate_i(candidates),.retire_count_i(retire_accept_i),
        .status_write_i(status_write),.status_i(status_next),.recovery_fire_i(recovery_fire),.recovery_i(selected_command.scope),
        .reclaim_suffix_i(reclaim_suffix),.cancel_count_o(rob_cancels),.cancel_o(rob_release),.banks_o(banks),.head_o(heads),
        .head_index_o(head_index),.tail_index_o(tail_index),.occupancy_o,.live_count_o);
    eisoc_rename_unit u_rename(.clk_i,.rst_ni,.offer_count_i(offer_count),.external_count_i(external_count),.decoded_i(offered),
        .parent_i(parents),.parent_valid_i(parent_valid),.vector_ready_i(vector_ready),.feasible_count_o(rename_feasible),
        .candidate_o(candidates),.accept_count_i(dispatch_count),.retire_offer_i(rename_retire_offer),.retire_i(rename_retire),
        .retire_feasible_o(rename_retire_feasible),.retire_accept_i(retire_accept_i),.result_valid_i(rename_result_valid),
        .result_i(rename_results),.result_ready_o(rename_result_ready),.result_qualified_o(rename_result_qualified),
        .resolve_valid_i(rename_resolve_valid),.resolve_i(rename_resolve),.resolve_qualified_o(rename_resolve_qualified),
        .recovery_valid_i(recovery_fire),.recovery_i(selected_command),.recovery_ready_o(rename_recovery_ready),
        .undo_valid_i(undo_valid),.undo_i(undo),.undo_ready_o(undo_ready),.recovery_finish_i(rename_finish),
        .recovery_active_o(rename_active),.recovery_done_o(rename_done),.protocol_error_o(rename_error),
        .exhaustion_o(rename_exhaustion),.rat_o,.rrat_o,.owners_o,.free_o(unused_free),.checkpoints_o);

    // Resource credits and ROB proposals are independent of final rename acceptance.
    always_comb begin
        int ni,nf,nm,nl,ns;
        logic stopped,ok;
        dispatch_demand_t d;
        ni=int'(credits_i.int_iq);nf=int'(credits_i.fp_iq);nm=int'(credits_i.mem_iq);nl=int'(credits_i.lq);ns=int'(credits_i.sq);
        stopped=hold_backend || !rst_ni;ok=0;d='0;external_count=0;vector_ready='0;
        for(int l=0;l<RENAME_WIDTH;l++)begin
            d=demand(offered[l]);vector_ready[l]=credits_i.vector_service;
            ok=!stopped && l<int'(offer_count) && l<DISPATCH_WIDTH && l<ROB_ALLOC_WIDTH && parent_valid[l] &&
                offered[l].disposition!=DISP_INVALID && (!d.int_iq || ni>0) && (!d.fp_iq || nf>0) &&
                (!d.mem_iq || nm>0) && (!d.lq || nl>0) && (!d.sq || ns>0) &&
                (!d.system_service || credits_i.system_service) && (!d.atomic_service || credits_i.atomic_service) &&
                (!d.vector_service || credits_i.vector_service);
            if(ok)begin
                external_count=rename_count_t'(l+1);ni-=int'(d.int_iq);nf-=int'(d.fp_iq);nm-=int'(d.mem_iq);nl-=int'(d.lq);ns-=int'(d.sq);
            end else stopped=1;
        end
    end
    always_comb begin
        dispatch_count=rename_feasible<external_count ? rename_feasible:external_count;
        for(int l=0;l<RENAME_WIDTH;l++)admission_o[l]='{work:initial_work(candidates[l]),instruction:candidates[l],demand:demand(offered[l])};
    end

    // No frontend side effect is offered until rename and effect consumers agree.
    always_comb begin
        logic stopped;
        stopped=hold_backend || !rst_ni;rename_retire_offer=0;
        for(int l=0;l<COMMIT_WIDTH;l++)begin
            rename_retire[l]='{producer:'{parent:heads[l].instruction.parent,instr_id:heads[l].instruction.decoded.fetched.instr_id},mapping:heads[l].instruction.scalar_mapping};
            retire_o[l]='0;
            retire_o[l].reference='{ftq_ref:heads[l].instruction.decoded.fetched.ftq_ref,instr_id:heads[l].instruction.decoded.fetched.instr_id};
            retire_o[l].training_required=branch(heads[l].instruction.decoded);
            retire_o[l].training='{instr_id:heads[l].instruction.decoded.fetched.instr_id,pc:heads[l].instruction.decoded.fetched.pc,
                length:heads[l].instruction.decoded.fetched.length,cf_type:heads[l].instruction.decoded.fetched.prediction.cf_type,
                actual_taken:heads[l].actual_taken,actual_target:heads[l].actual_target,ras_action:heads[l].instruction.decoded.fetched.prediction.ras_action};
            if(!stopped && complete(heads[l]))rename_retire_offer=rename_retire_count_t'(l+1);
            else stopped=1;
        end
    end
    always_comb begin
        retire_offer_o=retire_count_t'(rename_retire_feasible)<effects_capacity_i ? retire_count_t'(rename_retire_feasible):effects_capacity_i;
    end

    // Qualification precedes age arbitration. Retained producer offers remain
    // owned at their ingress until the selected recovery handshake accepts them.
    always_comb begin
        int slot;
        logic external_qualified, restart_qualified, fence_qualified;
        logic choose_restart, choose_fence;
        rename_recovery_cmd_t external_command, restart_command, fence_command;
        /* verilator lint_off UNUSEDSIGNAL */
        rob_entry_t entry;
        /* verilator lint_on UNUSEDSIGNAL */

        slot = -1;
        entry = '0;
        external_command = recovery_i.rename_command;
        external_qualified = recovery_valid_i && external_command.authorized;
        if (external_command.scope.boundary_valid)
            external_qualified &= owner_live(recovery_i.boundary_owner)
                && recovery_i.boundary_owner.instr_id == external_command.scope.boundary;
        if (external_command.kind == RENAME_COMMITTED) begin
            external_qualified &= external_command.retained_references_discharged;
            if (external_command.scope.cause == REC_EXCEPTION)
                external_qualified &= heads[0].live && heads[0].fault.recorded
                    && heads[0].fault.selection_complete && heads[0].fault.state_complete
                    && recovery_i.boundary_owner.parent == heads[0].instruction.parent
                    && recovery_i.boundary_owner.instr_id == heads[0].instruction.decoded.fetched.instr_id;
        end

        restart_command = '0;
        restart_command.scope = frontend_restart_i;
        restart_command.kind = RENAME_CHECKPOINT;
        restart_qualified = 1'b0;
        if (frontend_restart_pending_i && frontend_restart_i.scope == REC_ARCHITECTURAL) begin
            slot = find_instruction(frontend_restart_i.boundary);
            if (slot >= 0) begin
                entry = banks[bank_of(slot)][row_of(slot)];
                restart_qualified = branch(entry.instruction.decoded)
                    && entry.instruction.checkpoint_valid && !entry.fault.recorded;
                restart_command.branch = '{checkpoint:entry.instruction.checkpoint,
                    producer:'{parent:entry.instruction.parent,
                        instr_id:entry.instruction.decoded.fetched.instr_id}};
            end
        end
        restart_command.authorized = restart_qualified;

        fence_qualified = ordered_service_enable_i && phase_q == BACKEND_IDLE && heads[0].live
            && heads[0].instruction.decoded.disposition == DISP_EXEC && !heads[0].fault.recorded
            && heads[0].instruction.decoded.opcode == OP_FENCE_I && !heads[0].authorization_issued;
        fence_command = '0;
        fence_command.kind = RENAME_UNDO;
        fence_command.authorized = fence_qualified;
        fence_command.scope = '{cause:REC_SYNCHRONIZATION, scope:REC_ARCHITECTURAL,
            boundary_valid:1'b1, boundary:heads[0].instruction.decoded.fetched.instr_id,
            boundary_inclusive:1'b0, redirect_valid:1'b1,
            redirect_pc:heads[0].instruction.decoded.fetched.pc
                + 64'(instr_length_bytes(heads[0].instruction.decoded.fetched.length))};

        // An admitted committed-boundary event is unbounded and cannot be
        // displaced by speculation. Otherwise the oldest qualified scope wins.
        // An external inclusive replay wins a tie with younger-only repair.
        selected_command = external_command;
        selected_external = external_qualified;
        selected_restart = 1'b0;
        selected_fence = 1'b0;
        selected_qualified = external_qualified;
        choose_restart = restart_qualified && (!external_qualified
            || external_command.scope.scope != REC_ARCHITECTURAL
            || (external_command.scope.boundary_valid
                && restart_command.scope.boundary < external_command.scope.boundary));
        if (choose_restart) begin
            selected_command = restart_command;
            selected_external = 1'b0;
            selected_restart = 1'b1;
            selected_qualified = 1'b1;
        end
        choose_fence = fence_qualified && (!selected_qualified
            || selected_command.scope.scope != REC_ARCHITECTURAL
            || (selected_command.scope.boundary_valid
                && fence_command.scope.boundary < selected_command.scope.boundary));
        if (choose_fence) begin
            selected_command = fence_command;
            selected_external = 1'b0;
            selected_restart = 1'b0;
            selected_fence = 1'b1;
            selected_qualified = 1'b1;
        end
        command_valid = selected_qualified;
        selected_command.authorized &= selected_qualified;
        frontend_recovery_o = external_command.scope;
        // Expose the candidate independent of ready, so frontend qualification
        // can see that an older fence supersedes a pending branch restart.
        frontend_fence_o = fence_command.scope;
    end
    always_comb begin
        frontend_recovery_valid_o=0;recovery_ready_o=0;frontend_restart_ready_o=0;frontend_fence_valid_o=0;
        if(command_valid && selected_qualified && rst_ni && recovery_capacity_i)begin
            if(selected_external)begin
                frontend_recovery_valid_o=rename_recovery_ready;
                recovery_ready_o=rename_recovery_ready && frontend_recovery_ready_i;
            end
            if(selected_restart)frontend_restart_ready_o=rename_recovery_ready;
            if(selected_fence)frontend_fence_valid_o=rename_recovery_ready;
        end
    end
    always_comb begin
        recovery_fire=(selected_external && recovery_valid_i && recovery_ready_o) ||
            (selected_restart && frontend_restart_valid_i && frontend_restart_ready_o) ||
            (selected_fence && frontend_fence_valid_o && frontend_fence_ready_i);
    end

    assign head_service_o=heads[0];
    assign authorization_valid_o=rst_ni && !hold_backend && heads[0].live && !heads[0].fault.recorded && heads[0].required.ordered &&
            !heads[0].authorization_issued && heads[0].instruction.decoded.opcode!=OP_FENCE_I &&
            (!heads[0].instruction.decoded.mem_ctrl.store || !heads[0].required.validation || heads[0].satisfied.validation);
        // Fault service uses registered status; fault evidence alone is insufficient.
    assign fault_valid_o=rst_ni && !recovery_active_o && heads[0].live && heads[0].fault.recorded &&
            heads[0].fault.selection_complete && heads[0].fault.state_complete;

    // Final evidence is immutable; parent state completion is monotonic and can arrive later.
    // After selection, a state contribution must refer to the selected evidence.
    function automatic rob_fault_t merge_fault(rob_fault_t current_fault,rob_fault_t incoming);
        rob_fault_t merged;
        merged=current_fault;
        if(incoming.recorded)begin
            if(!current_fault.selection_complete)begin
                merged=incoming;
                merged.state_complete |= current_fault.state_complete;
            end else if(incoming.cause==current_fault.cause &&
                incoming.trap_value_valid==current_fault.trap_value_valid &&
                (!incoming.trap_value_valid || incoming.trap_value==current_fault.trap_value))begin
                merged.state_complete |= incoming.state_complete;
            end
        end
        return merged;
    endfunction

    // Full work identity and ownership are checked before bank arbitration or PRF acceptance.
    always_comb begin
        /* verilator lint_off UNUSEDSIGNAL */
        rob_entry_t e;
        /* verilator lint_on UNUSEDSIGNAL */
        e='0;report_live='0;report_result='0;report_fresh='0;rename_results='0;
        for(int c=0;c<RENAME_WIDTH;c++)begin
            e=read_entry(completion_i[c].work.parent.index);
            report_live[c]=work_matches(e,completion_i[c].work) && !(recovery_fire && killed(selected_command.scope,completion_i[c].work.instr_id));
            contributions[c]='{execution:completion_i[c].execution_done,result:completion_i[c].result_valid,
                resolution:1'b0,recovery:1'b0,memory:completion_i[c].memory_complete,validation:completion_i[c].state_validation_complete,
                effects:completion_i[c].effect_valid,ordered:completion_i[c].ordered_complete};
            contributions[c] &= e.required & ~e.satisfied;
            if(!e.authorization_issued)contributions[c].ordered=0;
            if((e.required.ordered || completion_i[c].authorization_needed) && !e.authorization_issued)contributions[c].memory=0;
            report_result[c]=report_live[c] && contributions[c].result;
            rename_results[c]='{destination:completion_i[c].destination,producer:'{parent:completion_i[c].work.parent,instr_id:completion_i[c].work.instr_id},work_live:report_live[c]};
            if(completion_i[c].result_valid && (completion_i[c].destination!=e.instruction.scalar_mapping.new_mapping || !e.instruction.scalar_mapping.valid))report_live[c]=0;
            report_fresh[c]=(|contributions[c]) || (merge_fault(e.fault,completion_i[c].fault)!=e.fault) ||
                (completion_i[c].authorization_needed && !e.required.ordered);
        end
    end
    always_comb begin
        branch_live=work_matches(read_entry(branch_i.work.parent.index),branch_i.work) &&
            branch(read_entry(branch_i.work.parent.index).instruction.decoded) &&
            (!read_entry(branch_i.work.parent.index).fault.recorded || branch_i.fault.recorded);
        branch_fresh=branch_live && !read_entry(branch_i.work.parent.index).branch_resolved &&
            !(resolution_valid_q && resolution_q.work==branch_i.work);
    end
    assign branch_ready_o=rst_ni && (!branch_fresh || (!resolution_valid_q && !hold_backend));
    always_comb begin
        frontend_resolution_o='0;
        frontend_resolution_o.instr_id=resolution_q.work.instr_id;
        frontend_resolution_o.actual_taken=resolution_q.actual_taken;
        frontend_resolution_o.actual_target=resolution_q.actual_target;
        frontend_resolution_o.actual_next_pc=resolution_q.actual_next_pc;
        frontend_resolution_o.fault_valid=resolution_q.fault.recorded;
        frontend_resolution_o.live=work_matches(read_entry(resolution_q.work.parent.index),resolution_q.work) &&
            (!read_entry(resolution_q.work.parent.index).fault.recorded || resolution_q.fault.recorded);
        frontend_resolution_o.instruction=read_entry(resolution_q.work.parent.index).instruction.decoded.fetched;
    end
    always_comb begin
        resolution_fault_pending=0;
        for(int c=0;c<RENAME_WIDTH;c++)if(completion_valid_i[c] &&
            completion_i[c].work==resolution_q.work && completion_i[c].fault.recorded
            && !resolution_q.fault.recorded)resolution_fault_pending=1;
    end
    assign frontend_resolution_valid_o=resolution_valid_q && !resolution_sent_q && frontend_resolution_o.live && !resolution_fault_pending && phase_q==BACKEND_IDLE && !rename_active && !recovery_valid_i;
    always_comb begin
        rename_resolve_valid='0;rename_resolve='0;
        rename_resolve[0]='{checkpoint:read_entry(resolution_q.work.parent.index).instruction.checkpoint,
            producer:'{parent:resolution_q.work.parent,instr_id:resolution_q.work.instr_id}};
        rename_resolve_valid[0]=resolution_valid_q && resolution_sent_q && frontend_resolution_o.live && !resolution_q.fault.recorded && !resolution_fault_pending && !hold_backend;
    end

    always_comb begin
        int slot,b,r,channel,arbitration_bank,remaining_int,remaining_fp;
        logic row_available;
        logic selected,step_mapping,step_cleanup,all_clean;
        /* verilator lint_off UNUSEDSIGNAL */
        rob_entry_t e;
        /* verilator lint_on UNUSEDSIGNAL */
        slot=0;b=0;r=0;channel=0;arbitration_bank=0;remaining_int=INT_PRF_WRITE_PORTS;remaining_fp=FP_PRF_WRITE_PORTS;row_available=1;write_bank_d=write_bank_q;selected=0;step_mapping=0;step_cleanup=0;all_clean=1;e='0;
        status_next=banks;status_write='0;status_error=0;
        phase_d=phase_q;recovery_d=recovery_q;cursor_d=cursor_q;walk_left_d=walk_left_q;
        fence_wait_d=fence_wait_q;fence_done_d=fence_done_q;fence_slot_d=fence_slot_q;
        resolution_d=resolution_q;resolution_valid_d=resolution_valid_q;resolution_sent_d=resolution_sent_q;
        for(int bank=0;bank<ROB_BANKS;bank++)rr_d[bank]=rr_q[bank];
        completion_ready_o='0;completion_applied_o='0;write_accept_o='0;write_o=completion_i;rename_result_valid='0;
        rename_finish=0;cleanup_valid_o=0;cleanup_o='0;
        for(int c=0;c<RENAME_WIDTH;c++)
            if(!report_live[c] || (!report_fresh[c] && !hold_backend))completion_ready_o[c]=rst_ni;
        if(frontend_fence_done_i && fence_wait_q)fence_done_d=1;
        if(recovery_fire && selected_command.scope.scope==REC_ARCHITECTURAL)begin
            // A just-completed bulk restore covers the old killed interval even
            // when an older selective extension wins this edge's arbitration.
            if(phase_q==BACKEND_BULK && rename_done)begin
                for(int bank=0;bank<ROB_BANKS;bank++)for(int row=0;row<ROB_ROWS;row++)
                    if(banks[bank][row].occupied && !banks[bank][row].live)begin
                        status_next[bank][row].mapping_undo_consumed=1;status_write[bank][row]=1;
                    end
            end
            recovery_d=selected_command;phase_d=selected_command.kind==RENAME_UNDO ? BACKEND_WALK:BACKEND_BULK;
            if(phase_q==BACKEND_IDLE)begin cursor_d=rob_idx_t'(wrap_slot(int'(tail_index)-1));walk_left_d=occupancy_o;end
            if(selected_fence)begin fence_wait_d=1;fence_done_d=0;fence_slot_d=head_index;end
            if(resolution_valid_q && killed(selected_command.scope,resolution_q.work.instr_id))begin resolution_valid_d=0;resolution_sent_d=0;end
        end else if(phase_q!=BACKEND_IDLE)begin
            if(phase_q==BACKEND_BULK && rename_done)begin
                for(int bank=0;bank<ROB_BANKS;bank++)for(int row=0;row<ROB_ROWS;row++)if(banks[bank][row].occupied && !banks[bank][row].live)begin
                    status_next[bank][row].mapping_undo_consumed=1;status_write[bank][row]=1;
                end
                phase_d=BACKEND_WALK;
            end
            if(phase_q==BACKEND_WALK)begin
                e=read_entry(cursor_q);b=bank_of(int'(cursor_q));r=row_of(int'(cursor_q));
                if(walk_left_q!=0 && e.occupied && !e.live)begin

                    cleanup_valid_o=!e.cleanup_consumed;
                    cleanup_o='{producer:'{parent:e.instruction.parent,instr_id:e.instruction.decoded.fetched.instr_id},instruction:e.instruction};
                    step_mapping=e.mapping_undo_consumed || (undo_valid && undo_ready);
                    step_cleanup=e.cleanup_consumed || (cleanup_valid_o && cleanup_ready_i);
                    if(undo_valid && undo_ready)begin status_next[b][r].mapping_undo_consumed=1;status_write[b][r]=1;end
                    if(cleanup_valid_o && cleanup_ready_i)begin status_next[b][r].cleanup_consumed=1;status_write[b][r]=1;end
                    if(step_mapping && step_cleanup)begin cursor_d=rob_idx_t'(wrap_slot(int'(cursor_q)-1));walk_left_d=walk_left_q-1'b1;end
                end else begin
                    for(int bank=0;bank<ROB_BANKS;bank++)for(int row=0;row<ROB_ROWS;row++)
                        if(banks[bank][row].occupied && !banks[bank][row].live &&
                           !(banks[bank][row].mapping_undo_consumed && banks[bank][row].cleanup_consumed))all_clean=0;
                    if(all_clean && (!fence_wait_q || fence_done_q))begin rename_finish=1;phase_d=BACKEND_FINISH;end
                end
            end
            if(phase_q==BACKEND_FINISH && !rename_active)begin
                phase_d=BACKEND_RELEASE;
                if(recovery_q.kind==RENAME_CHECKPOINT)begin
                    slot=find_instruction(recovery_q.scope.boundary);
                    if(slot>=0)begin b=bank_of(slot);r=row_of(slot);status_write[b][r]=1;
                        status_next[b][r].satisfied.recovery=1;status_next[b][r].recovery_discharged=1;
                    end
                end
                if(fence_wait_q)begin
                    b=bank_of(int'(fence_slot_q));r=row_of(int'(fence_slot_q));status_write[b][r]=1;
                    status_next[b][r].authorization_issued=1;status_next[b][r].satisfied.ordered=1;status_next[b][r].satisfied.execution=1;
                    fence_wait_d=0;
                end
            end
            if(phase_q==BACKEND_RELEASE)phase_d=BACKEND_IDLE;
        end else if(!recovery_fire)begin
            if(authorization_valid_o && authorization_ready_i)begin
                b=bank_of(int'(head_index));r=row_of(int'(head_index));status_next[b][r].authorization_issued=1;status_write[b][r]=1;
            end
            // Rotating bank order shares typed write budgets; bank-local order remains fair.
            for(int visit=0;visit<ROB_BANKS;visit++)begin
                arbitration_bank=(int'(write_bank_q)+visit)%ROB_BANKS;
                selected=0;
                for(int offset=0;offset<RENAME_WIDTH;offset++)begin
                    channel=(int'(rr_q[arbitration_bank])+offset)%RENAME_WIDTH;
                    slot=int'(completion_i[channel].work.parent.index);b=bank_of(slot);r=row_of(slot);
                    if(!selected && completion_valid_i[channel] && report_live[channel] && report_fresh[channel] && b==arbitration_bank)begin
                        row_available=1;
                        for(int prior=0;prior<RENAME_WIDTH;prior++)if(write_accept_o[prior] &&
                            completion_i[prior].destination.reg_class==completion_i[channel].destination.reg_class &&
                            completion_i[prior].destination.index==completion_i[channel].destination.index)row_available=0;
                        if(!report_result[channel] || (rename_result_ready[channel] && rename_result_qualified[channel] && write_capacity_i[channel] && row_available &&
                            ((completion_i[channel].destination.reg_class==REG_INT && remaining_int>0) ||
                             (completion_i[channel].destination.reg_class==REG_FP && remaining_fp>0))))begin
                            completion_ready_o[channel]=1;completion_applied_o[channel]=1;selected=1;
                            rr_d[arbitration_bank]=index_width(RENAME_WIDTH)'((channel+1)%RENAME_WIDTH);
                            status_write[b][r]=1;status_next[b][r].satisfied |= contributions[channel];
                            if(completion_i[channel].authorization_needed)status_next[b][r].required.ordered=1;
                            status_next[b][r].fault=merge_fault(status_next[b][r].fault,completion_i[channel].fault);
                            if(report_result[channel])begin
                                write_accept_o[channel]=1;rename_result_valid[channel]=1;
                                if(completion_i[channel].destination.reg_class==REG_INT)remaining_int--;
                                else remaining_fp--;
                            end
                        end else if(report_result[channel] && !rename_result_qualified[channel])completion_ready_o[channel]=1;
                    end
                end
            end
            if(|completion_applied_o)write_bank_d=index_width(ROB_BANKS)'((int'(write_bank_q)+1)%ROB_BANKS);
            if(branch_valid_i && branch_ready_o && branch_fresh)begin resolution_d=branch_i;resolution_valid_d=1;resolution_sent_d=0;end
            if(resolution_valid_q && !frontend_resolution_o.live)begin resolution_valid_d=0;resolution_sent_d=0;end
            if(frontend_resolution_fire)begin
                b=bank_of(int'(resolution_q.work.parent.index));r=row_of(int'(resolution_q.work.parent.index));
                if(frontend_verdict_i.accepted && !frontend_verdict_i.rejected)begin
                    status_write[b][r]=1;status_next[b][r].actual_taken=resolution_q.actual_taken;status_next[b][r].actual_target=resolution_q.actual_target;
                    status_next[b][r].branch_resolved=1;status_next[b][r].satisfied.resolution=1;status_next[b][r].satisfied.execution=1;
                    if(frontend_verdict_i.correct)resolution_sent_d=1;
                    if(frontend_verdict_i.restart || frontend_verdict_i.fault)begin resolution_valid_d=0;resolution_sent_d=0;end
                    if(frontend_verdict_i.fault)status_next[b][r].fault=merge_fault(status_next[b][r].fault,resolution_q.fault);
                end else begin status_error=1;end // a live retained owner must not lose its resolution
            end
            if(rename_resolve_valid[0] && rename_resolve_qualified[0])begin
                b=bank_of(int'(resolution_q.work.parent.index));r=row_of(int'(resolution_q.work.parent.index));
                status_write[b][r]=1;status_next[b][r].satisfied.recovery=1;status_next[b][r].recovery_discharged=1;
                resolution_valid_d=0;resolution_sent_d=0;
            end
        end
    end
    always_comb begin
        protocol_error_o=rename_error || status_error || retire_accept_i>retire_offer_o;
    end
    always_comb begin
        undo='0;undo_valid=0;
        if(!recovery_fire && phase_q==BACKEND_WALK && walk_left_q!=0)begin
            undo.parent=banks[bank_of(int'(cursor_q))][row_of(int'(cursor_q))].instruction.parent;
            undo.instr_id=banks[bank_of(int'(cursor_q))][row_of(int'(cursor_q))].instruction.decoded.fetched.instr_id;
            undo.mapping=banks[bank_of(int'(cursor_q))][row_of(int'(cursor_q))].instruction.scalar_mapping;
            undo_valid=banks[bank_of(int'(cursor_q))][row_of(int'(cursor_q))].occupied &&
                !banks[bank_of(int'(cursor_q))][row_of(int'(cursor_q))].live &&
                !banks[bank_of(int'(cursor_q))][row_of(int'(cursor_q))].mapping_undo_consumed;
        end
    end
    always_comb begin
        cancel_count_o=backend_release_count_t'(int'(rob_cancels)+int'(staging_cancels));
        for(int i=0;i<BACKEND_RELEASE_CAPACITY;i++)begin
            cancel_o[i]='0;
            if(i<int'(rob_cancels))cancel_o[i]=rob_release[i];
            else if(i<int'(cancel_count_o))cancel_o[i]=staging_release[i-int'(rob_cancels)];
        end
    end
    always_ff @(posedge clk_i)begin
        if(!rst_ni)begin
            write_bank_q<=0;
            phase_q<=BACKEND_IDLE;recovery_q<='0;cursor_q<=0;walk_left_q<=0;
            fence_wait_q<=0;fence_done_q<=0;fence_slot_q<=0;
            resolution_q<='0;resolution_valid_q<=0;resolution_sent_q<=0;
            for(int b=0;b<ROB_BANKS;b++)rr_q[b]<=0;
        end else begin
            write_bank_q<=write_bank_d;
            phase_q<=phase_d;recovery_q<=recovery_d;cursor_q<=cursor_d;walk_left_q<=walk_left_d;
            fence_wait_q<=fence_wait_d;fence_done_q<=fence_done_d;fence_slot_q<=fence_slot_d;
            resolution_q<=resolution_d;resolution_valid_q<=resolution_valid_d;resolution_sent_q<=resolution_sent_d;
            for(int b=0;b<ROB_BANKS;b++)rr_q[b]<=rr_d[b];
            // synthesis translate_off
            assert(retire_accept_i<=retire_offer_o)else $fatal(1,"BACKEND retirement exceeded prequalified offer");
            assert(!status_error)else $fatal(1,"BACKEND live resolution rejected");
            assert(int'(cancel_count_o)<=BACKEND_RELEASE_CAPACITY)else $fatal(1,"BACKEND cancellation capacity");
            assert(!(hold_backend && dispatch_count!=0))else $fatal(1,"BACKEND dispatch during reconstruction");
            assert(!(recovery_fire && phase_q!=BACKEND_IDLE) || cursor_d==cursor_q)else $fatal(1,"BACKEND recovery cursor restarted");
            assert(!(recovery_fire && undo_valid))else $fatal(1,"BACKEND repeated undo on extension");
            // synthesis translate_on
        end
    end
endmodule
`default_nettype wire
