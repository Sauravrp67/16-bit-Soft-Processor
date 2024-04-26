`default_nettype none
module tb_rename_unit;
    import eisoc_config_pkg::*;
    import eisoc_types_pkg::*;
    import eisoc_isa_pkg::*;
    import eisoc_frontend_pkg::*;
    import eisoc_opcode_pkg::*;
    import eisoc_decode_pkg::*;
    import eisoc_backend_pkg::*;
    import eisoc_rename_pkg::*;
    logic clk=0,rst=0;
    rename_count_t offered,external_count,accepted,feasible;
    decoded_bundle_t decoded;
    proposed_parents_t parents;
    logic [RENAME_WIDTH-1:0] parent_valid,vector_ready;
    renamed_bundle_t candidates;
    rename_retire_count_t retire_offer,retire_accept,retire_feasible;
    rename_retire_bundle_t retires;
    logic [RENAME_WIDTH-1:0] result_valid,result_ready,result_qualified,resolve_valid,resolve_qualified;
    rename_results_t results;
    checkpoint_releases_t resolves;
    logic recovery_valid,recovery_ready,undo_valid,undo_ready,finish,active,done,protocol_error,exhaustion;
    rename_recovery_cmd_t recovery;
    rename_undo_t undo_record;
    scalar_maps_t rat,rrat;
    scalar_owners_t owners;
    scalar_masks_t free_bits;
    rename_checkpoints_t checkpoints;
    renamed_instr_t history[int];
    int fd,frame,frames,op,nresult,nlane,expected_feasible,nret,nresolve;
    int ids[RENAME_WIDTH];
    bit expected_ready[RENAME_WIDTH],expected_qualified[RENAME_WIDTH];
    string tracefile,wave;
    eisoc_rename_unit dut(
        .clk_i(clk),.rst_ni(rst),.offer_count_i(offered),.external_count_i(external_count),
        .decoded_i(decoded),.parent_i(parents),.parent_valid_i(parent_valid),.vector_ready_i(vector_ready),
        .feasible_count_o(feasible),.candidate_o(candidates),.accept_count_i(accepted),
        .retire_offer_i(retire_offer),.retire_accept_i(retire_accept),.retire_i(retires),.retire_feasible_o(retire_feasible),
        .result_valid_i(result_valid),.result_i(results),.result_ready_o(result_ready),.result_qualified_o(result_qualified),
        .resolve_valid_i(resolve_valid),.resolve_i(resolves),.resolve_qualified_o(resolve_qualified),
        .recovery_valid_i(recovery_valid),.recovery_i(recovery),.recovery_ready_o(recovery_ready),
        .undo_valid_i(undo_valid),.undo_i(undo_record),.undo_ready_o(undo_ready),.recovery_finish_i(finish),
        .recovery_active_o(active),.recovery_done_o(done),.protocol_error_o(protocol_error),.exhaustion_o(exhaustion),
        .rat_o(rat),.rrat_o(rrat),.owners_o(owners),.free_o(free_bits),.checkpoints_o(checkpoints));
    function automatic longint unsigned token();
        longint unsigned value;
        if($fscanf(fd,"%d",value)!=1) $fatal(1,"trace truncated frame %0d",frame);
        return value;
    endfunction
    task automatic eq(longint unsigned actual,expected,string what);
        assert(actual==expected) else $fatal(1,"ORACLE frame=%0d op=%0d %s actual=%0d expected=%0d",frame,op,what,actual,expected);
    endtask
    task automatic tick();
        #5;clk=1;#5;clk=0;#1;
    endtask
    task automatic clear_inputs();
        offered=0;external_count=0;accepted=0;decoded='0;parents='0;parent_valid=0;vector_ready=0;
        retire_offer=0;retire_accept=0;retires='0;result_valid=0;results='0;resolve_valid=0;resolves='0;
        recovery_valid=0;recovery='0;undo_valid=0;undo_record='0;finish=0;
    endtask
    function automatic reg_class_e regclass(int code);
        case(code) 1:return REG_INT;2:return REG_FP;3:return REG_VEC;default:return REG_NONE;endcase
    endfunction
    task automatic check_state();
        longint unsigned allocated,generation,producer_valid,producer_id;
        eq(64'(active),token(),"recovery active");
        for(int which=0;which<2;which++) for(int b=0;b<2;b++) for(int a=0;a<32;a++) begin
            scalar_map_entry_t m;
            m=which==0 ? rat[b][a] : rrat[b][a];
            eq(64'(m.index),token(),$sformatf("map %0d/%0d/%0d",which,b,a));
            eq(m.generation,token(),"map generation");
        end
        for(int b=0;b<2;b++) for(int p=0;p<SCALAR_CAPACITY;p++) begin
            allocated=token();generation=token();
            eq(64'(owners[b][p].allocated),allocated,$sformatf("allocation %0d/%0d",b,p));
            eq(owners[b][p].generation,generation,"retained generation");
            eq(64'(free_bits[b][p]),1-allocated,"exact free set");
            if(allocated!=0) begin
                producer_valid=token();producer_id=token();
                eq(64'(owners[b][p].producer_valid),producer_valid,"producer valid");
                if(producer_valid!=0) begin
                    eq(owners[b][p].producer.instr_id,producer_id,"producer id");
                    eq(64'(owners[b][p].producer.parent.index),token(),"parent index");
                    eq(owners[b][p].producer.parent.generation,token(),"parent generation");
                end
                eq(64'(owners[b][p].ready),token(),"allocation readiness");
            end
        end
        for(int c=0;c<BR_CHECKPOINTS;c++) begin
            allocated=token();generation=token();
            eq(64'(checkpoints[c].valid),allocated,"checkpoint valid");
            eq(checkpoints[c].generation,generation,"checkpoint generation");
            if(allocated!=0) begin
                producer_id=token();eq(checkpoints[c].branch_instr_id,producer_id,"checkpoint branch");
                eq(64'(checkpoints[c].branch_parent.index),token(),"checkpoint parent");
                eq(checkpoints[c].branch_parent.generation,token(),"checkpoint parent generation");
                for(int b=0;b<2;b++) for(int a=0;a<32;a++) begin
                    eq(64'(checkpoints[c].snapshot[b][a].index),token(),"checkpoint history map");
                    eq(checkpoints[c].snapshot[b][a].generation,token(),"checkpoint history generation");
                end
            end
        end
    endtask
    task automatic check_candidate(int lane);
        longint unsigned valid_bit,b;
        for(int s=0;s<3;s++) begin
            valid_bit=token();eq(64'(candidates[lane].scalar_src[s].valid),valid_bit,"source valid");
            if(valid_bit!=0) begin
                eq(64'(candidates[lane].scalar_src[s].constant_zero),token(),"source zero");
                b=token();eq(64'(candidates[lane].scalar_src[s].physical.reg_class),(b==0?64'(REG_INT):64'(REG_FP)),"source class");
                eq(64'(candidates[lane].scalar_src[s].physical.index),token(),"source index");
                eq(candidates[lane].scalar_src[s].physical.generation,token(),"source generation");
                eq(64'(candidates[lane].scalar_src[s].ready),token(),"source readiness");
            end
        end
        valid_bit=token();eq(64'(candidates[lane].scalar_mapping.valid),valid_bit,"mapping valid");
        if(valid_bit!=0) begin
            b=token();eq(64'(candidates[lane].scalar_mapping.reg_class),(b==0?64'(REG_INT):64'(REG_FP)),"destination class");
            eq(64'(candidates[lane].scalar_mapping.arch_index),token(),"architectural destination");
            eq(64'(candidates[lane].scalar_mapping.new_mapping.index),token(),"new physical index");
            eq(candidates[lane].scalar_mapping.new_mapping.generation,token(),"new generation");
            eq(64'(candidates[lane].scalar_mapping.old_mapping.index),token(),"previous physical index");
            eq(candidates[lane].scalar_mapping.old_mapping.generation,token(),"previous generation");
        end
        valid_bit=token();eq(64'(candidates[lane].checkpoint_valid),valid_bit,"checkpoint proposal");
        if(valid_bit!=0) begin
            eq(64'(candidates[lane].checkpoint.index),token(),"checkpoint index");
            eq(candidates[lane].checkpoint.generation,token(),"checkpoint proposal generation");
        end
    endtask
    task automatic reset_unit();
        clear_inputs();rst=0;tick();rst=1;#1;
    endtask
    task automatic offer_one(int ident,arch_reg_idx_t arch,bit is_branch=0);
        offered=1;external_count=1;parent_valid[0]=1;
        parents[0]='{index:rob_idx_t'(ident%ROB_ENTRIES),generation:64'(ident)+1};
        decoded[0].fetched.instr_id=64'(ident);decoded[0].disposition=DISP_EXEC;
        decoded[0].opcode=is_branch?OP_JAL:OP_ADD;
        decoded[0].dst='{valid:1'b1,reg_class:REG_INT,index:arch_reg_idx_t'(arch)};
    endtask
    task automatic directed_edges();
        /* verilator lint_off UNUSEDSIGNAL */
        renamed_instr_t a,b,c;
        /* verilator lint_on UNUSEDSIGNAL */
        scalar_maps_t saved;
        reset_unit();offer_one(100,5);#1;
        eq(64'(candidates[0].scalar_mapping.new_mapping.index),32,"literal first allocation");
        eq(candidates[0].scalar_mapping.new_mapping.generation,1,"literal generation");
        eq(64'(candidates[0].scalar_mapping.old_mapping.index),5,"literal old allocation");
        accepted=1;a=candidates[0];tick();clear_inputs();
        // Retirement frees P5, but an allocation on that edge must choose P33.
        result_valid[0]=1;results[0]='{destination:a.scalar_mapping.new_mapping,producer:'{parent:a.parent,instr_id:64'd100},work_live:1'b1};
        tick();clear_inputs();offer_one(101,6);
        retire_offer=1;retire_accept=1;retires[0]='{producer:'{parent:a.parent,instr_id:64'd100},mapping:a.scalar_mapping};
        #1;eq(64'(retire_feasible),1,"retire prequalification edge");
        eq(64'(candidates[0].scalar_mapping.new_mapping.index),33,"no same edge reclaim reuse");
        accepted=1;b=candidates[0];tick();clear_inputs();offer_one(102,7);#1;
        eq(64'(candidates[0].scalar_mapping.new_mapping.index),5,"next cycle reclaim reuse");
        accepted=1;tick();
        reset_unit();offer_one(200,1,1);#1;accepted=1;a=candidates[0];tick();clear_inputs();
        offer_one(201,1,1);resolve_valid[0]=1;
        resolves[0]='{checkpoint:a.checkpoint,producer:'{parent:a.parent,instr_id:64'd200}};
        resolve_valid[1]=1;resolves[1]=resolves[0];
        #1;eq(64'(resolve_qualified[1]),0,"same edge duplicate release rejected");
        eq(64'(resolve_qualified[0]),1,"qualified branch release");
        eq(64'(candidates[0].checkpoint.index),1,"no same edge checkpoint reuse");
        accepted=1;b=candidates[0];tick();clear_inputs();offer_one(202,1,1);#1;
        eq(64'(candidates[0].checkpoint.index),0,"next cycle checkpoint reuse");
        eq(candidates[0].checkpoint.generation,2,"checkpoint generation advances");
        accepted=1;c=candidates[0];tick();clear_inputs();
        resolve_valid[0]=1;resolves[0]='{checkpoint:a.checkpoint,producer:'{parent:a.parent,instr_id:64'd200}};
        #1;eq(64'(resolve_qualified[0]),0,"stale checkpoint cannot release new owner");tick();
        eq(64'(checkpoints[0].valid),1,"new checkpoint survived");
        clear_inputs();recovery_valid=1;recovery.authorized=1;recovery.kind=RENAME_CHECKPOINT;
        recovery.scope.scope=REC_ARCHITECTURAL;recovery.scope.boundary_valid=1;recovery.scope.boundary=201;
        recovery.branch='{checkpoint:b.checkpoint,producer:'{parent:b.parent,instr_id:64'd201}};
        // Result-ready must block on the accepted recovery edge, including survivors.
        result_valid[0]=1;results[0]='{destination:c.scalar_mapping.new_mapping,producer:'{parent:c.parent,instr_id:64'd202},work_live:1'b1};
        #1;eq(64'(recovery_ready),1,"branch recovery ready");eq(64'(result_ready[0]),0,"recovery result retained upstream");
        tick();clear_inputs();tick();finish=1;tick();clear_inputs();
        eq(64'(rat[0][1].index),33,"literal surviving branch link");
        // Generation exhaustion fault injection touches counters only. Reset is
        // coordinated before and after; no live transaction can alias these IDs.
        reset_unit();dut.owners_q[0][32].generation='1;offer_one(300,5);#1;
        eq(64'(feasible),0,"physical generation exhaustion blocks");eq(64'(exhaustion),1,"physical exhaustion diagnostic");
        tick();eq(dut.owners_q[0][32].generation,64'hffffffffffffffff,"physical generation never wraps");
        reset_unit();dut.cp_q[0].generation='1;offer_one(301,1,1);#1;
        eq(64'(feasible),0,"checkpoint generation exhaustion blocks");eq(64'(exhaustion),1,"checkpoint exhaustion diagnostic");
        tick();eq(dut.cp_q[0].generation,64'hffffffffffffffff,"checkpoint generation never wraps");
        // Selective undo rejects duplicate and skipped-newer mapping obligations.
        reset_unit();offer_one(400,5);#1;accepted=1;a=candidates[0];tick();clear_inputs();
        offer_one(401,6);#1;accepted=1;b=candidates[0];tick();clear_inputs();
        recovery_valid=1;recovery.authorized=1;recovery.kind=RENAME_UNDO;recovery.scope.scope=REC_ARCHITECTURAL;
        recovery.scope.boundary_valid=1;recovery.scope.boundary=400;recovery.scope.boundary_inclusive=1;
        tick();clear_inputs();undo_valid=1;
        undo_record='{parent:a.parent,instr_id:64'd400,mapping:a.scalar_mapping};#1;
        eq(64'(undo_ready),0,"cannot skip newer writer");eq(64'(protocol_error),1,"skip diagnostic");
        undo_record='{parent:b.parent,instr_id:64'd401,mapping:b.scalar_mapping};#1;
        eq(64'(undo_ready),1,"newest undo");tick();#1;
        eq(64'(undo_ready),0,"consumed undo rejected");eq(64'(protocol_error),1,"duplicate undo diagnostic");
        if($test$plusargs("DUPLICATE_UNDO")) begin
            // Negative control changes both monotonic and lifetime qualification.
            tick();eq(64'(undo_ready),0,"duplicate undo remains rejected");
        end
        undo_record='{parent:a.parent,instr_id:64'd400,mapping:a.scalar_mapping};#1;tick();clear_inputs();finish=1;tick();
        eq(64'(active),0,"undo completion");
        // A stale/younger scope cannot supersede the live recovery. A qualified
        // older extension blocks a simultaneous undo step; the next cycle retries.
        reset_unit();offer_one(500,5);#1;accepted=1;a=candidates[0];tick();clear_inputs();
        offer_one(501,6);#1;accepted=1;b=candidates[0];tick();clear_inputs();
        recovery_valid=1;recovery.authorized=1;recovery.kind=RENAME_UNDO;recovery.scope.scope=REC_ARCHITECTURAL;
        recovery.scope.boundary_valid=1;recovery.scope.boundary=501;recovery.scope.boundary_inclusive=1;tick();
        #1;eq(64'(recovery_ready),0,"duplicate scope rejected");
        recovery.scope.boundary=500;undo_valid=1;undo_record='{parent:b.parent,instr_id:64'd501,mapping:b.scalar_mapping};
        saved=rat;#1;eq(64'(recovery_ready),1,"older extension accepted");eq(64'(undo_ready),0,"extension wins over undo");tick();
        assert(rat==saved)else $fatal(1,"extension applied undo");
        clear_inputs();undo_valid=1;undo_record='{parent:b.parent,instr_id:64'd501,mapping:b.scalar_mapping};tick();
        undo_record='{parent:a.parent,instr_id:64'd500,mapping:a.scalar_mapping};tick();clear_inputs();finish=1;tick();
        reset_unit();recovery_valid=1;recovery.authorized=1;
        recovery.scope.scope=REC_ARCHITECTURAL;recovery.kind=rename_recovery_kind_e'(3);#1;
        eq(64'(recovery_ready),0,"invalid recovery mechanism rejected");
        eq(64'(protocol_error),1,"invalid recovery mechanism diagnostic");
        tick();eq(64'(active),0,"invalid recovery cannot initiate restore");
        reset_unit();
        if(INT_PRF_ENTRIES < (2**$bits(phys_idx_t))) begin
            results[0].destination='{reg_class:REG_INT,index:phys_idx_t'(INT_PRF_ENTRIES),generation:64'd1};
            results[0].work_live=1;result_valid[0]=1;#1;
            eq(64'(result_qualified[0]),0,"illegal non power of two index rejected");tick();
        end
        reset_unit();
        $display("PASS rename literal boundary and exhaustion checks");
    endtask

    initial begin
        clear_inputs();frame=-1;op=0;
        if(!$value$plusargs("TRACE_FILE=%s",tracefile)) $fatal(1,"TRACE_FILE required");
        if($value$plusargs("WAVE=%s",wave)) begin $dumpfile(wave);$dumpvars(0,tb_rename_unit);end
        fd=$fopen(tracefile,"r");if(fd==0)$fatal(1,"cannot open trace");
        tick();rst=1;frames=int'(token());
        for(frame=0;frame<frames;frame++) begin
            clear_inputs();op=int'(token());nresult=int'(token());
            for(int r=0;r<nresult;r++) begin
                int ident;
                longint signed gd,pd;
                ident=int'(token());gd=64'(token());pd=64'(token());
                result_valid[r]=1;results[r].destination=history[ident].scalar_mapping.new_mapping;
                results[r].destination.generation+=64'(gd);
                results[r].producer='{parent:history[ident].parent,instr_id:history[ident].decoded.fetched.instr_id+64'(pd)};
                results[r].work_live=1'(token());
            end
            for(int r=0;r<nresult;r++) begin expected_ready[r]=1'(token());expected_qualified[r]=1'(token());end
            case(op)
                0:begin end
                1:begin
                    nlane=int'(token());offered=rename_count_t'(nlane);external_count=rename_count_t'(token());accepted=rename_count_t'(token());
                    for(int l=0;l<nlane;l++) begin
                        int ident,kind,dc,sc;
                        arch_reg_idx_t di,si;
                        ident=int'(token());kind=int'(token());dc=int'(token());di=arch_reg_idx_t'(token());
                        ids[l]=ident;vector_ready[l]=1'(token());parent_valid[l]=1'(token());
                        decoded[l].fetched.instr_id=64'(ident);decoded[l].disposition=DISP_EXEC;
                        decoded[l].opcode=OP_ADD;decoded[l].exec_class=EXEC_INT;
                        parents[l].index=rob_idx_t'(token());parents[l].generation=token();
                        decoded[l].dst='{valid:(dc!=0),reg_class:regclass(dc),index:arch_reg_idx_t'(di)};
                        case(kind)
                            1:decoded[l].opcode=OP_JAL;
                            2:decoded[l].opcode=OP_BEQ;
                            3:begin decoded[l].disposition=DISP_EXCEPTION;decoded[l].opcode=OP_JAL;end
                            4:decoded[l].disposition=DISP_HINT;
                            5:begin decoded[l].exec_class=EXEC_VEC;decoded[l].vec_ctrl.valid=1;end
                            default:begin end
                        endcase
                        for(int s=0;s<3;s++) begin
                            sc=int'(token());si=arch_reg_idx_t'(token());
                            decoded[l].src[s]='{valid:(sc!=0),reg_class:regclass(sc),index:arch_reg_idx_t'(si)};
                        end
                    end
                    expected_feasible=int'(token());#1;
                    eq(64'(feasible),64'(expected_feasible),"feasible prefix");
                    for(int l=0;l<expected_feasible;l++) check_candidate(l);
                    for(int l=0;l<int'(accepted);l++) history[ids[l]]=candidates[l];
                end
                2:begin
                    nret=int'(token());retire_offer=rename_retire_count_t'(nret);retire_accept=retire_offer;
                    for(int l=0;l<nret;l++) begin
                        int ident;ident=int'(token());
                        retires[l]='{producer:'{parent:history[ident].parent,instr_id:history[ident].decoded.fetched.instr_id},mapping:history[ident].scalar_mapping};
                    end
                    expected_feasible=int'(token());#1;eq(64'(retire_feasible),64'(expected_feasible),"retirement prequalification");
                end
                3:begin
                    nresolve=int'(token());
                    for(int l=0;l<nresolve;l++) begin
                        int ident;ident=int'(token());resolve_valid[l]=1;
                        resolves[l]='{checkpoint:history[ident].checkpoint,producer:'{parent:history[ident].parent,instr_id:history[ident].decoded.fetched.instr_id}};
                    end
                    #1;for(int l=0;l<nresolve;l++)eq(64'(resolve_qualified[l]),token(),"resolution qualification");
                end
                4:begin
                    int ident;
                    recovery_valid=1;recovery.authorized=1;recovery.scope.scope=REC_ARCHITECTURAL;
                    recovery.kind=rename_recovery_kind_e'(token());recovery.scope.boundary=token();
                    recovery.scope.boundary_valid=(recovery.scope.boundary!=0);recovery.scope.boundary_inclusive=1'(token());
                    ident=int'(token());recovery.retained_references_discharged=1;
                    if(ident!=0)recovery.branch='{checkpoint:history[ident].checkpoint,producer:'{parent:history[ident].parent,instr_id:history[ident].decoded.fetched.instr_id}};
                    #1;eq(64'(recovery_ready),token(),"recovery qualification");
                end
                5:begin
                    int ident;ident=int'(token());undo_valid=1;
                    undo_record='{parent:history[ident].parent,instr_id:history[ident].decoded.fetched.instr_id,mapping:history[ident].scalar_mapping};
                    #1;eq(64'(undo_ready),token(),"reverse undo acceptance");
                end
                6:finish=1;
                7:begin recovery_valid=1;recovery.authorized=1;recovery.scope.scope=REC_FRONTEND_ONLY;end
                default:$fatal(1,"invalid opcode");
            endcase
            #1;
            for(int r=0;r<nresult;r++) begin
                eq(64'(result_ready[r]),64'(expected_ready[r]),"result retention");
                eq(64'(result_qualified[r]),64'(expected_qualified[r]),"result identity");
            end
            eq(64'(protocol_error),0,"protocol error");eq(64'(exhaustion),0,"unexpected generation exhaustion");
            tick();check_state();
        end
        // Status outputs must always be known; done is a registered notification.
        assert(!$isunknown(done));
        $fclose(fd);directed_edges();$display("PASS rename history oracle frames=%0d",frames);$finish;
    end
endmodule
`default_nettype wire
