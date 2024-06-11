`default_nettype none
module tb_scheduling;
 import eisoc_config_pkg::*; import eisoc_types_pkg::*; import eisoc_isa_pkg::*;
 import eisoc_opcode_pkg::*; import eisoc_decode_pkg::*; import eisoc_frontend_pkg::*;
 import eisoc_backend_pkg::*; import eisoc_rename_pkg::*; import eisoc_rob_pkg::*;
 import eisoc_dispatch_pkg::*; import eisoc_issue_pkg::*;
 /* verilator lint_off UNUSEDSIGNAL */
 logic clk_i=0,rst_ni=0;
 rename_count_t admission_count_i;
 dispatch_admissions_t admission_i;
 dispatch_credits_t credits_o;
 rob_banks_t banks_i;
 scalar_owners_t owners_i;
 logic recovery_fire_i,recovery_active_i;
 recovery_t recovery_i;
 logic[RENAME_WIDTH-1:0] completion_applied_i,write_accept_i;
 rob_completions_t completion_i,write_i,completion_probe_i;
 rob_entry_t head_i;
 logic[INPUT_RECORDS-1:0] execution_valid_o,execution_cancel_o,execution_ready_i,grant_o;
 execution_inputs_t execution_o,grants_o;
 logic[RENAME_WIDTH-1:0] execution_owned_o;
 work_ref_t branch_probe_i;
 logic branch_owned_o;
 issue_entries_t entries_o;
 input_states_t states_o;
 logic[63:0] reference_data[2][SCALAR_CAPACITY];
 logic[63:0] expected[instr_id_t][3];
 logic handed[instr_id_t];
 dispatch_admission_t outstanding[instr_id_t];
 bit pending[instr_id_t];
 execution_inputs_t previous_offer;
 logic[INPUT_RECORDS-1:0] previous_stall;
 int checks,seed,rng,cycles,fd;
 string trace;

 eisoc_issue_scheduler dut(.*);
 function automatic int unsigned random_word();rng^=rng<<13;rng^=rng>>17;rng^=rng<<5;return unsigned'(rng);endfunction
 /* verilator lint_off BLKSEQ */
 task automatic check(bit p,string message);checks++;assert(p)else $fatal(1,"SCHED %s cycle=%0d",message,cycles);endtask
 function automatic dispatch_admission_t item(int id,int q,int sources,bit ready);
  dispatch_admission_t a;a='0;
  a.instruction.parent='{index:rob_idx_t'(id%ROB_ENTRIES),generation:64'(1)};
  a.instruction.decoded.fetched.instr_id=64'(id);
  a.instruction.decoded.disposition=DISP_EXEC;
  a.instruction.decoded.exec_class=q==0?EXEC_INT:q==1?EXEC_FP:EXEC_MEM;
  a.instruction.decoded.fu_class=q==0?FU_ALU:q==1?FU_FP:FU_LSU;
  a.instruction.decoded.opcode=q==0?OP_ADD:q==1?OP_FMADD_D:OP_SD;
  a.demand.int_iq=q==0;a.demand.fp_iq=q==1;a.demand.mem_iq=q==2;
  for(int s=0;s<3;s++)if(s<sources)a.instruction.scalar_src[s]='{valid:1'b1,constant_zero:1'b0,
    physical:'{reg_class:q==1?REG_FP:REG_INT,index:phys_idx_t'(s+1),generation:64'(1)},ready:ready};
  a.work=initial_work(a.instruction);return a;
 endfunction
 task automatic parent_for(dispatch_admission_t a,bit validation);
  rob_entry_t e;e='0;e.occupied=1;e.live=1;e.generation=a.work.parent.generation;e.instruction=a.instruction;
  e.required=obligations(a.instruction.decoded);e.satisfied.validation=validation;
  banks_i[bank_of(int'(a.work.parent.index))][row_of(int'(a.work.parent.index))]=e;
 endtask
 /* verilator lint_off BLKSEQ */
 task automatic observe();
  int ni,nf,ci,cf,countq[3];
  bit used[INPUT_RECORDS];
  issue_entry_t sorted[$],v;
  logic[INPUT_RECORDS-1:0] expected_grants;
  execution_inputs_t expected_records;
  int available_dest;
  instr_id_t remove_ids[$];
  ni=0;nf=0;for(int q=0;q<3;q++)countq[q]=0;
  for(int d=0;d<INPUT_RECORDS;d++)used[d]=states_o[d]!=INPUT_FREE;
  expected_grants=0;
  for(int d=0;d<INPUT_RECORDS;d++)expected_records[d]='0;
  // Sorted work list is independent of RTL fixed-slot comparison and repeated winner search.
  foreach(outstanding[id])if(pending[id])begin
   v='{valid:1'b1,work:outstanding[id].work,instruction:outstanding[id].instruction};sorted.push_back(v);
  end
  for(int a=0;a<sorted.size();a++)for(int b=a+1;b<sorted.size();b++)if(sorted[b].work.instr_id<sorted[a].work.instr_id)begin v=sorted[a];sorted[a]=sorted[b];sorted[b]=v;end
  if(head_i.live && head_i.authorization_issued)begin end // Head has a directed priority check below.
  if(!head_i.live && !recovery_fire_i && !recovery_active_i)begin
   foreach(sorted[a])begin
    bit ok;int q;rob_entry_t e;
    v=sorted[a];q=v.instruction.decoded.exec_class==EXEC_INT?0:v.instruction.decoded.exec_class==EXEC_FP?1:2;
    e=banks_i[bank_of(int'(v.work.parent.index))][row_of(int'(v.work.parent.index))];
    ok=e.live && !e.fault.recorded && (!e.required.validation || e.satisfied.validation);ci=0;cf=0;
    for(int c=0;c<RENAME_WIDTH;c++)if(completion_applied_i[c] && completion_i[c].work==v.work && completion_i[c].fault.recorded)ok=0;
    for(int s=0;s<3;s++)if(v.instruction.scalar_src[s].valid && !v.instruction.scalar_src[s].constant_zero)begin
     ok &= v.instruction.scalar_src[s].ready;
     if(v.instruction.scalar_src[s].physical.reg_class==REG_INT)ci++;else if(v.instruction.scalar_src[s].physical.reg_class==REG_FP)cf++;else ok=0;
    end
    available_dest=-1;
    for(int d=0;d<INPUT_RECORDS;d++)if(!used[d] && available_dest<0)begin
     // Independent destination ranges derived from FU classes and topology.
     case(v.instruction.decoded.fu_class)
      FU_ALU:if(d<NUM_INT_ALUS)available_dest=d;
      FU_BRANCH:if(d==NUM_INT_ALUS)available_dest=d;
      FU_MUL:if(d==NUM_INT_ALUS+NUM_BRANCH_UNITS)available_dest=d;
      FU_DIV:if(d==NUM_INT_ALUS+NUM_BRANCH_UNITS+NUM_INT_MUL)available_dest=d;
      FU_LSU:if(d>=HEAD_BASE-NUM_AGUS && d<HEAD_BASE)available_dest=d;
      FU_FP:if(v.instruction.decoded.opcode inside {OP_FDIV_S,OP_FDIV_D,OP_FSQRT_S,OP_FSQRT_D})begin if(d==AGU_BASE-1)available_dest=d;end
       else if(d>=FP_BASE && d<FP_BASE+NUM_FP_FMA)available_dest=d;
      default:begin end
     endcase
    end
    ok &= countq[q]<(q==0?INT_ISSUE_WIDTH:q==1?FP_ISSUE_WIDTH:MEM_ISSUE_WIDTH) && available_dest>=0 && ni+ci<=INT_PRF_READ_PORTS && nf+cf<=FP_PRF_READ_PORTS;
    if(ok)begin
     begin
      int port_int,port_fp;port_int=ni;port_fp=INT_PRF_READ_PORTS+nf;
      for(int role=0;role<3;role++)if(v.instruction.scalar_src[role].valid && !v.instruction.scalar_src[role].constant_zero)begin
       if(v.instruction.scalar_src[role].physical.reg_class==REG_INT)begin expected_records[available_dest].read_port[role]=index_width(INT_PRF_READ_PORTS+FP_PRF_READ_PORTS)'(port_int);port_int++;end
       else begin expected_records[available_dest].read_port[role]=index_width(INT_PRF_READ_PORTS+FP_PRF_READ_PORTS)'(port_fp);port_fp++;end
      end
     end
     expected_grants[available_dest]=1;expected_records[available_dest].work=v.work;
     used[available_dest]=1;countq[q]++;ni+=ci;nf+=cf;
    end
   end
   if(grant_o!=expected_grants)begin $display("actual=%h expected=%h",grant_o,expected_grants);foreach(sorted[z])$display("candidate id=%0d fu=%0d ready=%b",sorted[z].work.instr_id,sorted[z].instruction.decoded.fu_class,sorted[z].instruction.scalar_src[0].ready);end
   check(grant_o==expected_grants,"independent oldest-feasible destination grants");
   for(int d=0;d<INPUT_RECORDS;d++)if(grant_o[d])begin
    check(grants_o[d].work==expected_records[d].work,"independent oldest-feasible identity");
    check(grants_o[d].read_port==expected_records[d].read_port,"independent distinct typed port assignment");
   end
  end
  for(int d=0;d<INPUT_RECORDS;d++)begin
   if(previous_stall[d])begin
    check(execution_valid_o[d] || execution_cancel_o[d],"stalled offer withdrawal requires observable cancellation");
    check(execution_o[d]==previous_offer[d],"published offer or cancellation retains full owner and payload");
   end
   if(execution_valid_o[d])begin
    for(int s=0;s<3;s++)if(execution_o[d].instruction.scalar_src[s].valid)begin
     check(execution_o[d].value_valid[s],"required role delivered");
     check(execution_o[d].values[s]==expected[execution_o[d].work.instr_id][s],"independent physical value");
    end
    if(execution_ready_i[d])begin check(handed.exists(execution_o[d].work.instr_id)==0 || !handed[execution_o[d].work.instr_id],"exactly once execution");handed[execution_o[d].work.instr_id]=1;end
   end
   if(dut.requests[d])for(int s=0;s<3;s++)begin
    renamed_operand_t op;logic[63:0] value;op=execution_o[d].instruction.scalar_src[s];value=0;
    if(op.valid && !op.constant_zero)begin
     value=reference_data[op.physical.reg_class==REG_FP?1:0][op.physical.index];
     for(int w=0;w<RENAME_WIDTH;w++)if(write_accept_i[w] && write_i[w].destination==op.physical)value=write_i[w].result_value;
    end
    expected[execution_o[d].work.instr_id][s]=value;
   end
  end
  // Independent work ledger: each admission has exactly one queue/input owner
  // until execution accepts it or qualified cancellation removes it.
  foreach(outstanding[id])begin
   int owners;owners=0;
   for(int slot=0;slot<SCALAR_IQ_SLOTS;slot++)if(entries_o[slot].valid && entries_o[slot].work==outstanding[id].work)owners++;
   for(int d=0;d<INPUT_RECORDS;d++)if(states_o[d]!=INPUT_FREE && execution_o[d].work==outstanding[id].work)owners++;
   if(owners!=1)begin
    $display("ownership id=%0d owners=%0d grants=%h exec=%h ready=%h",id,owners,grant_o,execution_valid_o,execution_ready_i);
    for(int d=0;d<INPUT_RECORDS;d++)if(states_o[d]!=INPUT_FREE)$display("record %0d state=%0d id=%0d",d,states_o[d],execution_o[d].work.instr_id);
    for(int slot=0;slot<SCALAR_IQ_SLOTS;slot++)if(entries_o[slot].valid)$display("slot %0d id=%0d",slot,entries_o[slot].work.instr_id);
   end
   check(owners==1,"independent retained ownership conservation");
  end
  foreach(outstanding[id])begin
   bit cancel;cancel=recovery_fire_i && killed(recovery_i,id);
   for(int c=0;c<RENAME_WIDTH;c++)if(completion_applied_i[c] && completion_i[c].work==outstanding[id].work && completion_i[c].fault.recorded)cancel=1;
   for(int d=0;d<INPUT_RECORDS;d++)if(execution_valid_o[d] && execution_ready_i[d] && execution_o[d].work==outstanding[id].work)cancel=1;
   if(cancel)remove_ids.push_back(id);
  end
  foreach(remove_ids[k])begin outstanding.delete(remove_ids[k]);pending.delete(remove_ids[k]);end
  for(int l=0;l<int'(admission_count_i);l++)begin
   check(outstanding.exists(admission_i[l].work.instr_id)==0,"unique admission owner");outstanding[admission_i[l].work.instr_id]=admission_i[l];pending[admission_i[l].work.instr_id]=1;
  end
  for(int d=0;d<INPUT_RECORDS;d++)if(grant_o[d] && pending.exists(grants_o[d].work.instr_id)!=0)pending[grants_o[d].work.instr_id]=0;
  foreach(outstanding[id])for(int s=0;s<3;s++)for(int w=0;w<RENAME_WIDTH;w++)if(write_accept_i[w] && outstanding[id].instruction.scalar_src[s].valid && outstanding[id].instruction.scalar_src[s].physical==write_i[w].destination)
   outstanding[id].instruction.scalar_src[s].ready=1;
  previous_stall=execution_valid_o & ~execution_ready_i;previous_offer=execution_o;
  for(int w=0;w<RENAME_WIDTH;w++)if(write_accept_i[w] && !(write_i[w].destination.reg_class==REG_INT && write_i[w].destination.index==0))
   reference_data[write_i[w].destination.reg_class==REG_FP?1:0][write_i[w].destination.index]=write_i[w].result_value;
  if(fd!=0)$fdisplay(fd,"CYCLE %0d grants=%h execution=%h",cycles,grant_o,execution_valid_o);
 endtask
 /* verilator lint_off BLKSEQ */
 always @(posedge clk_i)if(rst_ni)observe();
 /* verilator lint_on BLKSEQ */
 task automatic tick();#5;clk_i=1;#5;clk_i=0;cycles++;#1;endtask
 task automatic reset();
  rst_ni=0;admission_count_i=0;for(int l=0;l<RENAME_WIDTH;l++)admission_i[l]='0;
  for(int b=0;b<ROB_BANKS;b++)for(int r=0;r<ROB_ROWS;r++)banks_i[b][r]='0;
  for(int b=0;b<2;b++)for(int p=0;p<SCALAR_CAPACITY;p++)begin owners_i[b][p]='{allocated:1'b1,generation:64'(1),producer_valid:1'b0,producer:'0,ready:1'b1};reference_data[b][p]=0;end
  recovery_fire_i=0;recovery_active_i=0;recovery_i='0;completion_applied_i=0;write_accept_i=0;completion_i='0;write_i='0;head_i='0;
  execution_ready_i=0;completion_probe_i='0;branch_probe_i='0;previous_stall=0;expected.delete();handed.delete();outstanding.delete();pending.delete();tick();rst_ni=1;
 endtask
 task automatic admit(dispatch_admission_t a,bit validation=1);parent_for(a,validation);admission_count_i=1;admission_i[0]=a;tick();admission_count_i=0;endtask
 task automatic write_value(reg_class_e cls,int index,logic[63:0] value,generation_t gen=64'(1));
  write_accept_i=1;write_i[0]='0;write_i[0].destination='{reg_class:cls,index:phys_idx_t'(index),generation:gen};write_i[0].result_value=value;tick();write_accept_i=0;
 endtask
 initial begin
  dispatch_admission_t a,b;
  checks=0;cycles=0;seed=1;fd=0;if($value$plusargs("seed=%d",seed))begin end rng=seed;
  if($value$plusargs("trace=%s",trace))fd=$fopen(trace,"w");
  reset();tick();check(int'(credits_o.int_iq)==INT_IQ_DEPTH && int'(credits_o.fp_iq)==FP_IQ_DEPTH && int'(credits_o.mem_iq)==MEM_IQ_DEPTH,"empty credits");
  // Busy entries exhaust each independent queue and cannot issue.
  for(int q=0;q<3;q++)begin
   reset();for(int n=0;n<(q==0?INT_IQ_DEPTH:q==1?FP_IQ_DEPTH:MEM_IQ_DEPTH);n++)begin
    a=item(n+1,q,1,0);admit(a);
   end
   check((q==0?int'(credits_o.int_iq):q==1?int'(credits_o.fp_iq):int'(credits_o.mem_iq))==0,"full queue credits");check(grant_o==0,"busy full queue holds");
  end
  reset();admission_count_i=rename_count_t'(RENAME_WIDTH);
  for(int l=0;l<RENAME_WIDTH;l++)begin admission_i[l]=item(l+1,l%3,2,1);parent_for(admission_i[l],1);end
  tick();admission_count_i=0;repeat(4)tick();execution_ready_i='1;repeat(5)tick();check(outstanding.num()==0,"atomic mixed admission conservation");
  // Release a mixed read-demand burst together, exceeding the Base/Large INT budget.
  reset();for(int n=1;n<=INT_ISSUE_WIDTH+MEM_ISSUE_WIDTH;n++)begin
   a=item(n,n<=INT_ISSUE_WIDTH?0:2,2,1);admit(a,0);
   banks_i[bank_of(n)][row_of(n)].required.validation=1;
  end
  for(int n=1;n<=INT_ISSUE_WIDTH+MEM_ISSUE_WIDTH;n++)banks_i[bank_of(n)][row_of(n)].satisfied.validation=1;
  tick();repeat(4)tick();execution_ready_i='1;repeat(10)tick();check(outstanding.num()==0,"typed read budget burst drain");
  reset();a=item(10,0,2,0);admit(a);b=item(11,0,1,1);admit(b);tick();check(states_o[0]==INPUT_REQUEST || states_o[0]==INPUT_VALUES,"younger independent issue");
  write_value(REG_INT,1,64'hfedcba9876543210,64'(2));check(!entries_o[0].instruction.scalar_src[0].ready,"generation wakeup rejection");
  write_value(REG_INT,1,64'hfedcba9876543210);write_value(REG_INT,2,64'h8000000000000001);repeat(3)tick();execution_ready_i='1;repeat(4)tick();
  // Older instruction in a higher physical slot wins (one compatible divider).
  reset();a=item(20,0,1,0);a.instruction.decoded.fu_class=FU_DIV;admit(a);a=item(10,0,1,0);a.instruction.decoded.fu_class=FU_DIV;admit(a);write_value(REG_INT,1,17);tick();check(execution_o[DIV_BASE].work.instr_id==10,"age versus slot");
  // Three sources and validation are independent predicates. No missed same-edge admission wakeup.
  reset();a=item(1,1,3,0);parent_for(a,0);admission_i[0]=a;admission_count_i=1;write_value(REG_FP,1,64'h7ff800000000dead);admission_count_i=0;
  write_value(REG_FP,2,64'h8000000000000000);write_value(REG_FP,3,64'hffffffffffffffff);tick();check(grant_o==0,"validation pending");
  banks_i[bank_of(1)][row_of(1)].satisfied.validation=1;tick();tick();repeat(20)tick();execution_ready_i='1;tick();
  // Full-width FP P0 is ordinary data, INT zero costs no port and always yields zero.
  reset();write_value(REG_FP,0,64'hdeadbeefcafef00d);write_value(REG_INT,0,64'hffffffffffffffff);
  a=item(1,1,1,1);a.instruction.scalar_src[0].physical.index=0;admit(a);b=item(2,0,1,1);b.instruction.scalar_src[0].physical.index=0;b.instruction.scalar_src[0].constant_zero=1;admit(b);repeat(4)tick();execution_ready_i='1;tick();
  // Accepted-write collision forwards rather than returning the pre-edge row contents.
  reset();a=item(1,0,1,1);admit(a);tick();write_value(REG_INT,1,64'h0123456789abcdef);tick();execution_ready_i='1;tick();
  // Recovery pauses a surviving scheduled read; superseding scope cancels younger values.
  reset();a=item(1,0,1,1);admit(a);tick();recovery_fire_i=1;recovery_active_i=1;
  recovery_i='{cause:REC_REPLAY,scope:REC_ARCHITECTURAL,boundary_valid:1'b1,boundary:64'(1),boundary_inclusive:1'b0,redirect_valid:1'b0,redirect_pc:'0};
  tick();recovery_fire_i=0;repeat(5)tick();check(states_o[0]==INPUT_REQUEST,"survivor request retained");recovery_active_i=0;tick();tick();check(execution_valid_o[0],"survivor request rescheduled");
  recovery_fire_i=1;recovery_i.boundary_inclusive=1;#1;check(execution_valid_o==0 && execution_cancel_o[0] && execution_o[0].work==a.work,"recovery cancels stalled offer observably");tick();recovery_fire_i=0;check(states_o[0]==INPUT_FREE,"recovery released input");
  // Accepted fault cancels before issue, and later wakeups cannot revive it.
  reset();a=item(1,0,1,0);admit(a);completion_applied_i=1;completion_i[0].work=a.work;completion_i[0].fault.recorded=1;write_value(REG_INT,1,99);completion_applied_i=0;repeat(3)tick();check(grant_o==0 && execution_valid_o==0,"fault suppression persists");
  // Authorized oldest head service shares the same read/input storage path.
  reset();a=item(1,0,2,1);a.instruction.decoded.exec_class=EXEC_SYS;a.instruction.decoded.fu_class=FU_CSR;a.instruction.decoded.opcode=OP_CSRRW;
  parent_for(a,1);head_i=banks_i[bank_of(1)][row_of(1)];
  for(int n=2;n<=INT_ISSUE_WIDTH+MEM_ISSUE_WIDTH+1;n++)begin
   b=item(n,n<=INT_ISSUE_WIDTH+1?0:2,2,1);admit(b,0);banks_i[bank_of(n)][row_of(n)].required.validation=1;
  end
  for(int n=2;n<=INT_ISSUE_WIDTH+MEM_ISSUE_WIDTH+1;n++)banks_i[bank_of(n)][row_of(n)].satisfied.validation=1;
  head_i.authorization_issued=1;banks_i[bank_of(1)][row_of(1)].authorization_issued=1;
  tick();check(states_o[HEAD_BASE]==INPUT_REQUEST,"qualified head acquisition");repeat(3)tick();execution_ready_i='1;tick();repeat(12)tick();check(!execution_valid_o[HEAD_BASE],"head exactly once");
  reset();a=item(1,0,1,1);a.instruction.decoded.exec_class=EXEC_SYS;a.instruction.decoded.fu_class=FU_LSU;a.instruction.decoded.opcode=OP_CBO_CLEAN;
  parent_for(a,1);head_i=banks_i[bank_of(1)][row_of(1)];head_i.authorization_issued=1;banks_i[bank_of(1)][row_of(1)].authorization_issued=1;
  tick();check(states_o[HEAD_BASE]==INPUT_REQUEST,"CBO ordered head route");
  // Native vector data has no scalar port assignment; future bridges must supply typed scalar roles.
  reset();a=item(1,0,1,1);a.instruction.scalar_src[0].physical.reg_class=REG_VEC;admit(a);repeat(3)tick();
  check(grant_o==0 && execution_valid_o==0,"vector data cannot enter scalar PRF ports");
  // Random mixtures use independent values and sorted scheduling oracle every cycle.
  for(int round=0;round<20;round++)begin
   reset();for(int p=1;p<=3;p++)begin write_value(REG_INT,p,{random_word(),random_word()});write_value(REG_FP,p,{random_word(),random_word()});end
   for(int n=1;n<ROB_ENTRIES/2;n++)begin
    int q;q=int'(random_word()%3);a=item(n,q,q==1?3:2,1);
    if(q==0 && n%4==0)a.instruction.decoded.fu_class=FU_DIV;
    if(q==0 && n%4==1)a.instruction.decoded.fu_class=FU_MUL;
    if(q==0 && n%4==2)a.instruction.decoded.fu_class=FU_BRANCH;
    if(q==2 && (n%2)==0)a.instruction.scalar_src[1].physical.reg_class=REG_FP;
    if(q==1 && n%3==0)begin a.instruction.decoded.opcode=OP_FDIV_D;end
    if(q==1 && n%3==1)begin a.instruction.scalar_src[0].physical.reg_class=REG_INT;end
    execution_ready_i=INPUT_RECORDS'(random_word());admit(a);
   end
   execution_ready_i='1;repeat(40)tick();
   check(outstanding.num()==0,"random reference owner drain");
   for(int s=0;s<SCALAR_IQ_SLOTS;s++)check(!entries_o[s].valid,"random IQ drain");
   for(int d=0;d<INPUT_RECORDS;d++)check(states_o[d]==INPUT_FREE,"random input drain");
  end
  if(fd!=0)$fclose(fd);$display("PASS SCHED seed=%0d checks=%0d cycles=%0d",seed,checks,cycles);$finish;
 end
 initial begin string wave;if($value$plusargs("WAVE=%s",wave))begin $dumpfile(wave);$dumpvars(0,tb_scheduling);end end
endmodule
`default_nettype wire
