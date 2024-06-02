`default_nettype none
// Fixed slots, shared provisional resource image, and per-destination retention.
// These registers are execution ownership, never architectural allocation metadata.
module eisoc_issue_scheduler
    import eisoc_config_pkg::*;
    import eisoc_types_pkg::*;
    import eisoc_isa_pkg::*;
    import eisoc_opcode_pkg::*;
    import eisoc_decode_pkg::*;
    import eisoc_fetch_pkg::*;
    import eisoc_frontend_pkg::*;
    import eisoc_predictor_pkg::*;
    import eisoc_backend_pkg::*;
    import eisoc_rename_pkg::*;
    import eisoc_rob_pkg::*;
    import eisoc_dispatch_pkg::*;
    import eisoc_issue_pkg::*;
    import eisoc_prf_pkg::*;
(
    input logic clk_i,rst_ni,
    input rename_count_t admission_count_i,
    input dispatch_admissions_t admission_i,
    output dispatch_credits_t credits_o,
    input rob_banks_t banks_i,
    input scalar_owners_t owners_i,
    input logic recovery_fire_i,recovery_active_i,
    input recovery_t recovery_i,
    input logic[RENAME_WIDTH-1:0] completion_applied_i,write_accept_i,
    input rob_completions_t completion_i,write_i,
    input rob_entry_t head_i,
    output logic[INPUT_RECORDS-1:0] execution_valid_o,
    output logic[INPUT_RECORDS-1:0] execution_cancel_o,
    input logic[INPUT_RECORDS-1:0] execution_ready_i,
    output execution_inputs_t execution_o,
    output logic[RENAME_WIDTH-1:0] execution_owned_o,
    input rob_completions_t completion_probe_i,
    input work_ref_t branch_probe_i,
    output logic branch_owned_o,
    output issue_entries_t entries_o,
    output input_states_t states_o,
    output logic[INPUT_RECORDS-1:0] grant_o,
    output execution_inputs_t grants_o
);
    issue_entries_t entries_q,entries_d;
    input_states_t states_q,states_d;
    execution_inputs_t records_q,records_d;
    logic[ROB_ENTRIES-1:0] executed_q,executed_d;
    work_ref_t[ROB_ENTRIES-1:0] executed_work_q,executed_work_d;
    prf_reads_t reads;
    prf_values_t read_values;
    logic[INPUT_RECORDS-1:0] requests;
    logic[INPUT_RECORDS-1:0][2:0] operand_valid;
    logic[INPUT_RECORDS-1:0][2:0][63:0] operand_values;
    /* verilator lint_off UNUSEDSIGNAL */
    function automatic rob_entry_t parent(work_ref_t w);
        return banks_i[bank_of(int'(w.parent.index))][row_of(int'(w.parent.index))];
    endfunction
    function automatic logic permitted(work_ref_t w);
        logic ok;
        ok=work_matches(parent(w),w) && !parent(w).fault.recorded && !(recovery_fire_i && killed(recovery_i,w.instr_id));
        for(int c=0;c<RENAME_WIDTH;c++)if(completion_applied_i[c] && completion_i[c].work==w && completion_i[c].fault.recorded)ok=0;
        return ok;
    endfunction
    function automatic logic validated(work_ref_t w);
        return !parent(w).required.validation || parent(w).satisfied.validation;
    endfunction
    function automatic logic sources_ready(renamed_instr_t ins);
        logic ok;ok=1;
        for(int s=0;s<3;s++)if(ins.scalar_src[s].valid && !ins.scalar_src[s].constant_zero && !ins.scalar_src[s].ready)ok=0;
        return ok;
    endfunction
    function automatic logic all_collected(execution_input_t record);
        logic complete_group;complete_group=1;
        for(int source=0;source<3;source++)if(record.instruction.scalar_src[source].valid && !record.value_valid[source])complete_group=0;
        return complete_group;
    endfunction
    /* verilator lint_on UNUSEDSIGNAL */
    assign entries_o=entries_q;
    assign states_o=states_q;
    assign execution_o=records_q;
    eisoc_prf u_prf(.clk_i,.rst_ni,.write_accept_i,.write_i,.read_i(reads),.value_o(read_values));
    eisoc_register_read u_read(.request_i(requests),.records_i(records_q),.owners_i,.write_accept_i,.write_i,
        .read_o(reads),.read_value_i(read_values),.valid_o(operand_valid),.value_o(operand_values));
    always_comb begin
        execution_owned_o='0;
        for(int c=0;c<RENAME_WIDTH;c++)execution_owned_o[c]=executed_q[completion_probe_i[c].work.parent.index] &&
            executed_work_q[completion_probe_i[c].work.parent.index]==completion_probe_i[c].work && !parent(completion_probe_i[c].work).fault.recorded;
    end
    assign branch_owned_o=executed_q[branch_probe_i.parent.index]
        && executed_work_q[branch_probe_i.parent.index]==branch_probe_i
        && work_matches(parent(branch_probe_i),branch_probe_i) && !parent(branch_probe_i).fault.recorded;
    always_comb begin
        credits_o='0;
        for(int s=0;s<SCALAR_IQ_SLOTS;s++)if(!entries_q[s].valid)begin
            if(queue_class(s)==0)credits_o.int_iq++;
            if(queue_class(s)==1)credits_o.fp_iq++;
            if(queue_class(s)==2)credits_o.mem_iq++;
        end
        credits_o.system_service=1;
        requests='0;execution_valid_o='0;execution_cancel_o='0;
        for(int d=0;d<INPUT_RECORDS;d++)begin
            // Cancellation is observable independently of ordinary valid; execution_o retains the cancelled owner.
            execution_cancel_o[d]=rst_ni && states_q[d]!=INPUT_FREE && !permitted(records_q[d].work);
            requests[d]=rst_ni && states_q[d]==INPUT_REQUEST && permitted(records_q[d].work) && !recovery_active_i && !recovery_fire_i;
            execution_valid_o[d]=rst_ni && states_q[d]==INPUT_VALUES && permitted(records_q[d].work) && all_collected(records_q[d]);
        end
    end
    always_comb begin
        int free_slot,cls,chosen,chosen_dest,di,df,ci,cf,dest;
        int read_int,read_fp;
        int width_left[3];
        logic[SCALAR_IQ_SLOTS-1:0] selected;
        logic[INPUT_RECORDS-1:0] available;
        logic head_pending,eligible;
        issue_entry_t candidate,head;
        /* verilator lint_off UNUSEDSIGNAL */
        issue_entry_t best;
        /* verilator lint_on UNUSEDSIGNAL */
        instr_id_t best_age;
        entries_d=entries_q;states_d=states_q;records_d=records_q;
        executed_d=executed_q;executed_work_d=executed_work_q;
        grant_o='0;for(int d=0;d<INPUT_RECORDS;d++)grants_o[d]='0;
        free_slot=-1;cls=0;chosen=-1;chosen_dest=-1;di=0;df=0;ci=0;cf=0;dest=-1;
        selected='0;available='0;head_pending=0;eligible=0;candidate='0;best='0;head='0;best_age='1;
        read_int=0;read_fp=0;width_left[0]=INT_ISSUE_WIDTH;width_left[1]=FP_ISSUE_WIDTH;width_left[2]=MEM_ISSUE_WIDTH;
        for(int slot=0;slot<ROB_ENTRIES;slot++)if(executed_q[slot] && !work_matches(parent(executed_work_q[slot]),executed_work_q[slot]))executed_d[slot]=0;
        for(int d=0;d<INPUT_RECORDS;d++)begin
            available[d]=states_q[d]==INPUT_FREE;
            if(states_q[d]!=INPUT_FREE && !permitted(records_q[d].work))begin states_d[d]=INPUT_FREE;records_d[d]='0;end
            else begin
                if(requests[d])begin
                    states_d[d]=INPUT_VALUES;records_d[d].values=operand_values[d];records_d[d].value_valid=operand_valid[d];
                end
                if(execution_valid_o[d] && execution_ready_i[d])begin
                    states_d[d]=INPUT_FREE;
                    executed_d[records_q[d].work.parent.index]=1;
                    executed_work_d[records_q[d].work.parent.index]=records_q[d].work;
                end
            end
            if(states_q[d]!=INPUT_FREE && records_q[d].work==initial_work(head_i.instruction))head_pending=1;
        end
        for(int s=0;s<SCALAR_IQ_SLOTS;s++)if(entries_q[s].valid && !permitted(entries_q[s].work))entries_d[s].valid=0;
        head='{valid:1'b0,work:initial_work(head_i.instruction),instruction:head_i.instruction};
        head.valid=head_i.live && head_i.authorization_issued && head_i.instruction.decoded.exec_class==EXEC_SYS &&
            head_i.instruction.decoded.opcode!=OP_FENCE_I && !head_pending && !executed_q[head.work.parent.index];
        for(int s=0;s<3;s++)if(head.instruction.scalar_src[s].valid && !head.instruction.scalar_src[s].constant_zero && legal_scalar(head.instruction.scalar_src[s].physical))
            head.instruction.scalar_src[s].ready=owners_i[scalar_bank(head.instruction.scalar_src[s].physical.reg_class)][head.instruction.scalar_src[s].physical.index].ready &&
                owners_i[scalar_bank(head.instruction.scalar_src[s].physical.reg_class)][head.instruction.scalar_src[s].physical.index].allocated &&
                owners_i[scalar_bank(head.instruction.scalar_src[s].physical.reg_class)][head.instruction.scalar_src[s].physical.index].generation==head.instruction.scalar_src[s].physical.generation;
        // Every iteration chooses the global oldest feasible candidate from current slots.
        for(int grant=0;grant<INPUT_RECORDS;grant++)begin
            chosen=-1;chosen_dest=-1;best='0;best_age='1;di=0;df=0;
            for(int s=0;s<=SCALAR_IQ_SLOTS;s++)begin
                candidate=s==SCALAR_IQ_SLOTS ? head:entries_q[s];
                cls=s==SCALAR_IQ_SLOTS ? 0:queue_class(s);
                eligible=rst_ni && !recovery_fire_i && !recovery_active_i && candidate.valid && permitted(candidate.work) && validated(candidate.work) && sources_ready(candidate.instruction);
                if(s<SCALAR_IQ_SLOTS)eligible &= !selected[s] && width_left[cls]>0;
                ci=0;cf=0;dest=-1;
                for(int k=0;k<3;k++)if(candidate.instruction.scalar_src[k].valid && !candidate.instruction.scalar_src[k].constant_zero)begin
                    if(candidate.instruction.scalar_src[k].physical.reg_class==REG_INT)ci++;
                    else if(candidate.instruction.scalar_src[k].physical.reg_class==REG_FP)cf++;
                    else eligible=0;
                end
                for(int d=0;d<INPUT_RECORDS;d++)if(dest<0 && available[d] && destination_compatible(candidate.instruction.decoded,d))dest=d;
                eligible &= dest>=0 && read_int+ci<=INT_PRF_READ_PORTS && read_fp+cf<=FP_PRF_READ_PORTS;
                if(eligible && (chosen<0 || candidate.work.instr_id<best_age))begin
                    chosen=s;chosen_dest=dest;best=candidate;best_age=candidate.work.instr_id;di=ci;df=cf;
                end
            end
            if(chosen>=0)begin
                available[chosen_dest]=0;grant_o[chosen_dest]=1;
                records_d[chosen_dest]='0;records_d[chosen_dest].work=best.work;records_d[chosen_dest].instruction=best.instruction;
                ci=read_int;cf=INT_PRF_READ_PORTS+read_fp;
                for(int k=0;k<3;k++)if(best.instruction.scalar_src[k].valid && !best.instruction.scalar_src[k].constant_zero)begin
                    if(best.instruction.scalar_src[k].physical.reg_class==REG_INT)begin records_d[chosen_dest].read_port[k]=index_width(SCALAR_READ_PORTS)'(ci);ci++;end
                    else begin records_d[chosen_dest].read_port[k]=index_width(SCALAR_READ_PORTS)'(cf);cf++;end
                end
                states_d[chosen_dest]=INPUT_REQUEST;grants_o[chosen_dest]=records_d[chosen_dest];
                read_int+=di;read_fp+=df;
                if(chosen<SCALAR_IQ_SLOTS)begin selected[chosen]=1;entries_d[chosen].valid=0;cls=queue_class(chosen);width_left[cls]--;end
                else head.valid=0;
            end
        end
        // Current-state allocation excludes slots released on this edge.
        for(int l=0;l<RENAME_WIDTH;l++)if(l<int'(admission_count_i))begin
            cls=admission_i[l].demand.int_iq ? 0:admission_i[l].demand.fp_iq ? 1:2;
            free_slot=-1;
            if(admission_i[l].demand.int_iq || admission_i[l].demand.fp_iq || admission_i[l].demand.mem_iq)begin
                for(int s=0;s<SCALAR_IQ_SLOTS;s++)if(free_slot<0 && queue_class(s)==cls && !entries_q[s].valid && !entries_d[s].valid)free_slot=s;
                if(free_slot>=0)entries_d[free_slot]='{valid:1'b1,work:admission_i[l].work,instruction:admission_i[l].instruction};
            end
        end
        // Includes newly admitted references to a producer accepted on this edge.
        for(int s=0;s<SCALAR_IQ_SLOTS;s++)if(entries_d[s].valid)for(int k=0;k<3;k++)
            for(int w=0;w<RENAME_WIDTH;w++)if(write_accept_i[w] && entries_d[s].instruction.scalar_src[k].valid &&
                entries_d[s].instruction.scalar_src[k].physical==write_i[w].destination)entries_d[s].instruction.scalar_src[k].ready=1;
    end
    always_ff @(posedge clk_i)begin
        if(!rst_ni)begin
            for(int s=0;s<SCALAR_IQ_SLOTS;s++)entries_q[s]<='0;
            for(int d=0;d<INPUT_RECORDS;d++)records_q[d]<='0;
            for(int s=0;s<ROB_ENTRIES;s++)executed_work_q[s]<='0;
            states_q<='0;executed_q<='0;
        end
        else begin
            entries_q<=entries_d;states_q<=states_d;records_q<=records_d;executed_q<=executed_d;executed_work_q<=executed_work_d;
            // synthesis translate_off
            for(int d=0;d<INPUT_RECORDS;d++)begin
                if(requests[d])for(int s=0;s<3;s++)if(records_q[d].instruction.scalar_src[s].valid)
                    assert(operand_valid[d][s])else $fatal(1,"PRF reserved operand unavailable");
                if(execution_valid_o[d] && !execution_ready_i[d])
                    assert(records_d[d]==records_q[d])else $fatal(1,"IS stalled input changed");
                if(grant_o[d])assert(states_q[d]==INPUT_FREE)else $fatal(1,"IS occupied input grant");
            end
            for(int a=0;a<INPUT_RECORDS;a++)for(int b=0;b<a;b++)if(requests[a] && requests[b])
                for(int s=0;s<3;s++)for(int t=0;t<3;t++)if(records_q[a].instruction.scalar_src[s].valid && !records_q[a].instruction.scalar_src[s].constant_zero &&
                    records_q[b].instruction.scalar_src[t].valid && !records_q[b].instruction.scalar_src[t].constant_zero)
                    assert(records_q[a].read_port[s]!=records_q[b].read_port[t])else $fatal(1,"PRF read reservation collision");
            // synthesis translate_on
        end
    end
    /* verilator lint_off UNUSEDSIGNAL */
    logic unused_payload;
    assign unused_payload=^{head_i,completion_probe_i};
    /* verilator lint_on UNUSEDSIGNAL */
endmodule
`default_nettype wire
