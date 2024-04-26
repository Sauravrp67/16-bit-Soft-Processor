`default_nettype none
module eisoc_rename_unit
    import eisoc_config_pkg::*;
    import eisoc_types_pkg::*;
    import eisoc_isa_pkg::*;
    import eisoc_frontend_pkg::*;
    import eisoc_decode_pkg::*;
    import eisoc_backend_pkg::*;
    import eisoc_rename_pkg::*;
(
    input logic clk_i, rst_ni,
    input rename_count_t offer_count_i, external_count_i,
    input decoded_bundle_t decoded_i,
    input proposed_parents_t parent_i,
    input logic [RENAME_WIDTH-1:0] parent_valid_i, vector_ready_i,
    output rename_count_t feasible_count_o,
    output renamed_bundle_t candidate_o,
    input rename_count_t accept_count_i,
    input rename_retire_count_t retire_offer_i, retire_accept_i,
    input rename_retire_bundle_t retire_i,
    output rename_retire_count_t retire_feasible_o,
    input logic [RENAME_WIDTH-1:0] result_valid_i,
    input rename_results_t result_i,
    output logic [RENAME_WIDTH-1:0] result_ready_o, result_qualified_o,
    input logic [RENAME_WIDTH-1:0] resolve_valid_i,
    input checkpoint_releases_t resolve_i,
    output logic [RENAME_WIDTH-1:0] resolve_qualified_o,
    input logic recovery_valid_i,
    input rename_recovery_cmd_t recovery_i,
    output logic recovery_ready_o,
    input logic undo_valid_i,
    input rename_undo_t undo_i,
    output logic undo_ready_o,
    input logic recovery_finish_i,
    output logic recovery_active_o, recovery_done_o,
    output logic protocol_error_o, exhaustion_o,
    output scalar_maps_t rat_o, rrat_o,
    output scalar_owners_t owners_o,
    output scalar_masks_t free_o,
    output rename_checkpoints_t checkpoints_o
);
    // These arrays are the sole authority for maps, physical lifetimes and snapshots.
    scalar_maps_t rat_q,rat_d,rrat_q,rrat_d,work_maps,commit_maps;
    scalar_owners_t owners_q,owners_d,work_owners;
    rename_checkpoints_t cp_q,cp_d,work_cp;
    scalar_maps_t [RENAME_WIDTH-1:0] lane_snapshot;
    logic active_q,active_d,pending_q,pending_d,done_q,done_d;
    rename_recovery_cmd_t recovery_q,recovery_d;
    logic last_undo_valid_q,last_undo_valid_d;
    instr_id_t last_undo_q,last_undo_d;
    logic recovery_fire,undo_ok,command_ok,stop_lane,retire_stop;
    logic error_state;

    function automatic logic referenced(scalar_maps_t maps, phys_ref_t p);
        logic hit;
        hit=0;
        if (legal_scalar(p))
            for (int a=0;a<32;a++)
                hit |= maps[scalar_bank(p.reg_class)][a] == map_entry(p);
        return hit;
    endfunction
    function automatic logic checkpoint_references(rename_checkpoints_t cps,phys_ref_t p);
        logic hit;
        hit=0;
        for(int c=0;c<BR_CHECKPOINTS;c++)
            if(cps[c].valid) hit |= referenced(cps[c].snapshot,p);
        return hit;
    endfunction
    /* verilator lint_off UNUSEDSIGNAL */
    function automatic logic scope_extends(recovery_t n,recovery_t old);
        if(n.scope != REC_ARCHITECTURAL) return 0;
        if(!n.boundary_valid) return old.boundary_valid;
        return old.boundary_valid && (n.boundary < old.boundary ||
            (n.boundary == old.boundary && n.boundary_inclusive && !old.boundary_inclusive));
    endfunction

    /* verilator lint_on UNUSEDSIGNAL */

    assign rat_o=rat_q;
    assign rrat_o=rrat_q;
    assign owners_o=owners_q;
    assign checkpoints_o=cp_q;
    assign recovery_active_o=active_q;
    assign recovery_done_o=done_q;
    always_comb begin
        free_o='0;
        for(int b=0;b<2;b++) for(int p=0;p<SCALAR_CAPACITY;p++)
            free_o[b][p]=(p<scalar_capacity(b)) && !owners_q[b][p].allocated && !(b==0 && p==0);
    end

    // Recovery qualification is independent of candidate/final acceptance.
    always_comb begin
        command_ok = recovery_i.authorized &&
            (recovery_i.kind inside {RENAME_UNDO,RENAME_CHECKPOINT,RENAME_COMMITTED});
        if(recovery_i.scope.scope == REC_ARCHITECTURAL) begin
            if(active_q) command_ok &= scope_extends(recovery_i.scope,recovery_q.scope);
            if(recovery_i.kind == RENAME_CHECKPOINT)
                command_ok &= checkpoint_matches(cp_q,recovery_i.branch) &&
                    recovery_i.scope.boundary_valid && !recovery_i.scope.boundary_inclusive &&
                    recovery_i.scope.boundary == recovery_i.branch.producer.instr_id;
            if(recovery_i.kind == RENAME_COMMITTED)
                command_ok &= !recovery_i.scope.boundary_valid && recovery_i.retained_references_discharged;
        end
        recovery_ready_o=rst_ni && command_ok;
    end
    assign recovery_fire=recovery_valid_i && recovery_ready_o;
    always_comb begin
        result_ready_o={RENAME_WIDTH{rst_ni && !active_q && !recovery_fire}};
        result_qualified_o='0;
        for(int r=0;r<RENAME_WIDTH;r++) begin
            if(owner_matches(owners_q,result_i[r].destination))
                result_qualified_o[r]=result_i[r].work_live &&
                    owners_q[scalar_bank(result_i[r].destination.reg_class)][result_i[r].destination.index].producer_valid &&
                    owners_q[scalar_bank(result_i[r].destination.reg_class)][result_i[r].destination.index].producer == result_i[r].producer &&
                    !(result_i[r].destination.reg_class == REG_INT && result_i[r].destination.index == 0) &&
                    !active_q && !recovery_fire;
        end
        resolve_qualified_o='0;
        for(int c=0;c<RENAME_WIDTH;c++) begin
            resolve_qualified_o[c]=rst_ni && !active_q && !recovery_fire && checkpoint_matches(cp_q,resolve_i[c]);
            // Multiple channels may report the same branch; release only once.
            for(int older=0;older<c;older++)
                if(resolve_valid_i[older] && resolve_qualified_o[older] &&
                   resolve_i[older].checkpoint==resolve_i[c].checkpoint) resolve_qualified_o[c]=0;
        end
    end

    // Proposals read current allocation availability, never same-edge reclaimed credits.
    always_comb begin
        work_maps=rat_q; work_owners=owners_q; work_cp=cp_q;
        candidate_o='0;
        for(int l=0;l<RENAME_WIDTH;l++) lane_snapshot[l]='0;
        feasible_count_o='0;
        exhaustion_o=0;
        stop_lane=!rst_ni || active_q || recovery_fire;
        for(int r=0;r<RENAME_WIDTH;r++)
            if(result_valid_i[r] && result_ready_o[r] && result_qualified_o[r])
                work_owners[scalar_bank(result_i[r].destination.reg_class)][result_i[r].destination.index].ready=1;
        for(int l=0;l<RENAME_WIDTH;l++) begin
            int chosen,checkpoint_slot,b;
            logic eligible;
            phys_ref_t p;
            p='0;
            chosen=-1; checkpoint_slot=-1; b=scalar_bank(decoded_i[l].dst.reg_class);
            eligible=!stop_lane && l<int'(offer_count_i) && l<DISPATCH_WIDTH && parent_valid_i[l];
            if(executable(decoded_i[l]) && (decoded_i[l].vec_ctrl.valid || decoded_i[l].exec_class==EXEC_VEC))
                eligible &= vector_ready_i[l];
            if(writer(decoded_i[l])) begin
                for(int idx=0;idx<SCALAR_CAPACITY;idx++)
                    if(idx<scalar_capacity(b) && !work_owners[b][idx].allocated && !(b==0 && idx==0) && chosen<0) chosen=idx;
                if(chosen>=0) begin
                    if(!identity_can_advance(work_owners[b][chosen].generation)) begin
                        exhaustion_o |= eligible; eligible=0;
                    end
                end else eligible=0;
            end
            if(branch(decoded_i[l])) begin
                for(int c=0;c<BR_CHECKPOINTS;c++) if(!work_cp[c].valid && checkpoint_slot<0) checkpoint_slot=c;
                if(checkpoint_slot>=0) begin
                    if(!identity_can_advance(work_cp[checkpoint_slot].generation)) begin
                        exhaustion_o |= eligible; eligible=0;
                    end
                end else eligible=0;
            end
            candidate_o[l].decoded=decoded_i[l]; candidate_o[l].parent=parent_i[l];
            if(eligible) begin
                for(int a=0;a<3;a++) begin

                    if(executable(decoded_i[l]) && decoded_i[l].src[a].valid && scalar_class(decoded_i[l].src[a].reg_class)) begin
                        candidate_o[l].scalar_src[a].valid=1;
                        candidate_o[l].scalar_src[a].physical=physical(scalar_bank(decoded_i[l].src[a].reg_class),work_maps[scalar_bank(decoded_i[l].src[a].reg_class)][decoded_i[l].src[a].index]);
                        candidate_o[l].scalar_src[a].constant_zero=(decoded_i[l].src[a].reg_class==REG_INT && decoded_i[l].src[a].index==0);
                        candidate_o[l].scalar_src[a].ready=work_owners[scalar_bank(decoded_i[l].src[a].reg_class)][work_maps[scalar_bank(decoded_i[l].src[a].reg_class)][decoded_i[l].src[a].index].index].ready;
                    end
                end
                if(writer(decoded_i[l])) begin
                    p='{reg_class:decoded_i[l].dst.reg_class,index:phys_idx_t'(chosen),generation:identity_successor(work_owners[b][chosen].generation)};
                    candidate_o[l].scalar_mapping='{valid:1'b1,reg_class:decoded_i[l].dst.reg_class,arch_index:decoded_i[l].dst.index,
                        new_mapping:p,old_mapping:physical(b,work_maps[b][decoded_i[l].dst.index])};
                    work_maps[b][decoded_i[l].dst.index]=map_entry(p);
                    work_owners[b][chosen]='{allocated:1'b1,generation:p.generation,producer_valid:1'b1,
                        producer:'{parent:parent_i[l],instr_id:decoded_i[l].fetched.instr_id},ready:1'b0};
                end
                lane_snapshot[l]=work_maps;
                if(branch(decoded_i[l])) begin
                    candidate_o[l].checkpoint_valid=1;
                    candidate_o[l].checkpoint='{index:checkpoint_idx_t'(checkpoint_slot),generation:identity_successor(work_cp[checkpoint_slot].generation)};
                    work_cp[checkpoint_slot].valid=1;
                end
                feasible_count_o=rename_count_t'(l+1);
            end else stop_lane=1;
        end
    end

    // Validate the entire authorized retirement offer before any side effect occurs.
    always_comb begin
        commit_maps=rrat_q; retire_feasible_o='0;
        retire_stop=!rst_ni || active_q || recovery_fire;
        for(int l=0;l<COMMIT_WIDTH;l++) begin
            mapping_change_t m;
            logic ok;
            int b;
            m=retire_i[l].mapping; b=scalar_bank(m.reg_class);
            ok=!retire_stop && l<int'(retire_offer_i);
            if(l>0) ok &= retire_i[l].producer.instr_id > retire_i[l-1].producer.instr_id;
            for(int c=0;c<BR_CHECKPOINTS;c++)
                if(cp_q[c].valid && cp_q[c].branch_instr_id<=retire_i[l].producer.instr_id) ok=0;
            if(m.valid) begin
                ok &= legal_scalar(m.new_mapping) && legal_scalar(m.old_mapping) &&
                    m.reg_class == m.new_mapping.reg_class && m.reg_class == m.old_mapping.reg_class &&
                    !(b==0 && m.arch_index==0) && owner_matches(owners_q,m.new_mapping) && owner_matches(owners_q,m.old_mapping) &&
                    commit_maps[b][m.arch_index] == map_entry(m.old_mapping);
                if(legal_scalar(m.new_mapping)) ok &= owners_q[b][m.new_mapping.index].ready &&
                    owners_q[b][m.new_mapping.index].producer_valid && owners_q[b][m.new_mapping.index].producer==retire_i[l].producer;
                ok &= !referenced(rat_q,m.old_mapping) && !checkpoint_references(cp_q,m.old_mapping);
            end
            if(ok) begin
                if(m.valid) commit_maps[b][m.arch_index]=map_entry(m.new_mapping);
                retire_feasible_o=rename_retire_count_t'(l+1);
            end else retire_stop=1;
        end
    end

    always_comb begin
        int b;
        b=scalar_bank(undo_i.mapping.reg_class);
        undo_ok=active_q && !pending_q && recovery_q.kind==RENAME_UNDO && !recovery_fire &&
            killed(recovery_q.scope,undo_i.instr_id) && (!last_undo_valid_q || undo_i.instr_id<last_undo_q);
        if(undo_i.mapping.valid) begin
            undo_ok &= legal_scalar(undo_i.mapping.new_mapping) && legal_scalar(undo_i.mapping.old_mapping) &&
                undo_i.mapping.reg_class==undo_i.mapping.new_mapping.reg_class && undo_i.mapping.reg_class==undo_i.mapping.old_mapping.reg_class &&
                !(b==0 && undo_i.mapping.arch_index==0) &&
                rat_q[b][undo_i.mapping.arch_index]==map_entry(undo_i.mapping.new_mapping) &&
                owner_matches(owners_q,undo_i.mapping.new_mapping) && owner_matches(owners_q,undo_i.mapping.old_mapping) &&
                !referenced(rrat_q,undo_i.mapping.new_mapping) && !checkpoint_references(cp_q,undo_i.mapping.new_mapping);
            if(legal_scalar(undo_i.mapping.new_mapping)) undo_ok &= owners_q[b][undo_i.mapping.new_mapping.index].producer_valid &&
                owners_q[b][undo_i.mapping.new_mapping.index].producer=={undo_i.parent,undo_i.instr_id};
        end
        // The coordinator owns destinationless ordering. Check all locally
        // observable mapping obligations to reject a skipped newer writer.
        for(int bcheck=0;bcheck<2;bcheck++) for(int pcheck=0;pcheck<SCALAR_CAPACITY;pcheck++)
            if(owners_q[bcheck][pcheck].allocated && owners_q[bcheck][pcheck].producer_valid &&
               killed(recovery_q.scope,owners_q[bcheck][pcheck].producer.instr_id) &&
               owners_q[bcheck][pcheck].producer.instr_id>undo_i.instr_id) undo_ok=0;
        undo_ready_o=rst_ni && undo_ok;
    end

    always_comb begin
        phys_ref_t refp;
        mapping_change_t m;
        int b,c;
        refp='0;m='0;b=0;c=0;
        rat_d=rat_q; rrat_d=rrat_q; owners_d=owners_q; cp_d=cp_q;
        active_d=active_q;pending_d=pending_q;recovery_d=recovery_q;done_d=0;
        last_undo_d=last_undo_q;last_undo_valid_d=last_undo_valid_q;
        error_state=0;
        if(recovery_fire && recovery_i.scope.scope==REC_ARCHITECTURAL) begin
            active_d=1; pending_d=(recovery_i.kind!=RENAME_UNDO);recovery_d=recovery_i;
            if(!active_q) last_undo_valid_d=0;
            for(c=0;c<BR_CHECKPOINTS;c++)
                if(cp_q[c].valid && killed(recovery_i.scope,cp_q[c].branch_instr_id)) cp_d[c].valid=0;
        end else if(active_q) begin
            if(pending_q) begin
                if(recovery_q.kind==RENAME_CHECKPOINT) begin
                    rat_d=cp_q[recovery_q.branch.checkpoint.index].snapshot;
                    for(b=0;b<2;b++) for(int p=0;p<SCALAR_CAPACITY;p++)
                        if(cp_q[recovery_q.branch.checkpoint.index].allocations[b][p] && owners_q[b][p].allocated &&
                           owners_q[b][p].producer_valid && killed(recovery_q.scope,owners_q[b][p].producer.instr_id)) begin
                            refp=physical(b,'{index:phys_idx_t'(p),generation:owners_q[b][p].generation});
                            if(!referenced(rat_d,refp) && !referenced(rrat_q,refp) && !checkpoint_references(cp_d,refp) && !(b==0 && p==0)) begin
                                owners_d[b][p].allocated=0;owners_d[b][p].producer_valid=0;owners_d[b][p].ready=0;
                            end else error_state=1;
                        end
                    cp_d[recovery_q.branch.checkpoint.index].valid=0;
                end else begin
                    rat_d=rrat_q;
                    for(b=0;b<2;b++) for(int p=0;p<SCALAR_CAPACITY;p++) begin
                        refp=physical(b,'{index:phys_idx_t'(p),generation:owners_q[b][p].generation});
                        if(!referenced(rrat_q,refp)) begin
                            owners_d[b][p].allocated=0;owners_d[b][p].producer_valid=0;owners_d[b][p].ready=0;
                        end
                    end
                    for(c=0;c<BR_CHECKPOINTS;c++) cp_d[c].valid=0;
                end
                pending_d=0; done_d=1;
            end else if(undo_valid_i && undo_ready_o) begin
                if(undo_i.mapping.valid) begin
                    rat_d[scalar_bank(undo_i.mapping.reg_class)][undo_i.mapping.arch_index]=map_entry(undo_i.mapping.old_mapping);
                    owners_d[scalar_bank(undo_i.mapping.reg_class)][undo_i.mapping.new_mapping.index].allocated=0;
                    owners_d[scalar_bank(undo_i.mapping.reg_class)][undo_i.mapping.new_mapping.index].producer_valid=0;
                    owners_d[scalar_bank(undo_i.mapping.reg_class)][undo_i.mapping.new_mapping.index].ready=0;
                end
                last_undo_valid_d=1;last_undo_d=undo_i.instr_id;
            end
            if(recovery_finish_i && !pending_q && !undo_valid_i) begin
                for(b=0;b<2;b++) for(int p=0;p<SCALAR_CAPACITY;p++)
                    if(owners_q[b][p].allocated && owners_q[b][p].producer_valid &&
                       killed(recovery_q.scope,owners_q[b][p].producer.instr_id)) error_state=1;
                if(!error_state) begin active_d=0;done_d=1;end
            end
        end else begin
            for(int r=0;r<RENAME_WIDTH;r++) begin
                if(result_valid_i[r] && result_ready_o[r] && result_qualified_o[r])
                    owners_d[scalar_bank(result_i[r].destination.reg_class)][result_i[r].destination.index].ready=1;
                if(resolve_valid_i[r] && resolve_qualified_o[r]) cp_d[resolve_i[r].checkpoint.index].valid=0;
            end
            for(int l=0;l<COMMIT_WIDTH;l++) begin
                m=retire_i[l].mapping;b=scalar_bank(m.reg_class);
                if(l<int'(retire_accept_i) && l<int'(retire_feasible_o) && m.valid) begin
                    rrat_d[b][m.arch_index]=map_entry(m.new_mapping);
                    owners_d[b][m.new_mapping.index].producer_valid=0;
                    owners_d[b][m.old_mapping.index].allocated=0;
                    owners_d[b][m.old_mapping.index].producer_valid=0;
                    owners_d[b][m.old_mapping.index].ready=0;
                end
            end
            for(int l=0;l<RENAME_WIDTH;l++) begin
                c=int'(candidate_o[l].checkpoint.index);
                m=candidate_o[l].scalar_mapping;b=scalar_bank(m.reg_class);
                if(l<int'(accept_count_i) && l<int'(feasible_count_o) && l<int'(external_count_i)) begin
                if(m.valid) begin
                    rat_d[b][m.arch_index]=map_entry(m.new_mapping);
                    owners_d[b][m.new_mapping.index]='{allocated:1'b1,generation:m.new_mapping.generation,producer_valid:1'b1,
                        producer:'{parent:parent_i[l],instr_id:decoded_i[l].fetched.instr_id},ready:1'b0};
                    for(c=0;c<BR_CHECKPOINTS;c++) if(cp_d[c].valid)
                        cp_d[c].allocations[b][m.new_mapping.index]=1;
                end
                if(candidate_o[l].checkpoint_valid) begin
                    c=int'(candidate_o[l].checkpoint.index);
                    cp_d[c]='{valid:1'b1,generation:candidate_o[l].checkpoint.generation,branch_instr_id:decoded_i[l].fetched.instr_id,
                        branch_parent:parent_i[l],snapshot:lane_snapshot[l],allocations:'0};
                end
                end
            end
        end
        protocol_error_o=rst_ni && (error_state || int'(offer_count_i)>RENAME_WIDTH ||
            accept_count_i>feasible_count_o || accept_count_i>external_count_i ||
            retire_accept_i>retire_feasible_o ||
            (recovery_valid_i && !command_ok) || (undo_valid_i && active_q && !recovery_fire && !undo_ok));
    end

    always_ff @(posedge clk_i) begin
        if(!rst_ni) begin
            rat_q<='0;rrat_q<='0;
            for(int b=0;b<2;b++) for(int p=0;p<SCALAR_CAPACITY;p++) owners_q[b][p]<='0;
            for(int c=0;c<BR_CHECKPOINTS;c++) cp_q[c]<='0;
            active_q<=0;pending_q<=0;recovery_q<='0;done_q<=0;
            last_undo_q<=0;last_undo_valid_q<=0;
            for(int b=0;b<2;b++) for(int a=0;a<32;a++) begin
                rat_q[b][a]<='{index:phys_idx_t'(a),generation:'0};
                rrat_q[b][a]<='{index:phys_idx_t'(a),generation:'0};
                owners_q[b][a].allocated<=1;owners_q[b][a].ready<=1;
            end
        end else begin
            rat_q<=rat_d;rrat_q<=rrat_d;owners_q<=owners_d;cp_q<=cp_d;
            active_q<=active_d;pending_q<=pending_d;recovery_q<=recovery_d;done_q<=done_d;
            last_undo_q<=last_undo_d;last_undo_valid_q<=last_undo_valid_d;
            // synthesis translate_off
            assert(!error_state) else $fatal(1,"RENAME unsafe recovery reclaim");
            assert(accept_count_i<=feasible_count_o && accept_count_i<=external_count_i) else $fatal(1,"RENAME invalid admission prefix");
            assert(retire_accept_i<=retire_feasible_o) else $fatal(1,"RENAME retirement not prequalified");
            for(int b=0;b<2;b++) for(int a=0;a<32;a++) begin
                assert(owner_matches(owners_d,physical(b,rat_d[b][a]))) else $fatal(1,"RENAME RAT lifetime");
                assert(owner_matches(owners_d,physical(b,rrat_d[b][a]))) else $fatal(1,"RENAME RRAT lifetime");
            end
            for(int c=0;c<BR_CHECKPOINTS;c++) if(cp_d[c].valid)
                for(int b=0;b<2;b++) for(int a=0;a<32;a++)
                    assert(owner_matches(owners_d,physical(b,cp_d[c].snapshot[b][a]))) else $fatal(1,"RENAME checkpoint lifetime");
            assert(rat_d[0][0]=='0 && rrat_d[0][0]=='0 && owners_d[0][0].allocated && owners_d[0][0].ready)
                else $fatal(1,"RENAME zero register");
            // synthesis translate_on
        end
    end
endmodule
`default_nettype wire
