`default_nettype none
module tb_core_scheduling;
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
    import eisoc_issue_pkg::*;
 /* verilator lint_off UNUSEDSIGNAL */
 logic clk_i;
 logic rst_ni;
 dispatch_credits_t credits_i;
 rename_count_t admission_count_o;
 dispatch_admissions_t admission_o;
 logic[RENAME_WIDTH-1:0] completion_valid_i;
 rob_completions_t completion_i;
 logic[RENAME_WIDTH-1:0] completion_ready_o;
 logic[RENAME_WIDTH-1:0] completion_applied_o;
 logic[INPUT_RECORDS-1:0] execution_valid_o,execution_cancel_o,execution_ready_i,accepted_execution;
 execution_inputs_t execution_o,captured_execution;
 issue_entries_t issue_entries_o;
 input_states_t input_states_o;
 logic[RENAME_WIDTH-1:0] write_accept_o;
 rob_completions_t write_o;
 logic branch_valid_i;
 rob_resolution_t branch_i;
 logic branch_ready_o;
 logic recovery_valid_i,recovery_capacity_i;
 backend_recovery_t recovery_i;
 logic recovery_ready_o;
 retire_count_t effects_capacity_i;
 retire_count_t retired_count_o;
 logic authorization_valid_o;
 logic authorization_ready_i;
 rob_entry_t head_service_o;
 logic fault_valid_o;
 logic cleanup_valid_o;
 rob_cleanup_t cleanup_o;
 logic cleanup_ready_i;
 rob_banks_t banks_o;
 rob_count_t occupancy_o;
 rob_count_t live_count_o;
 staging_count_t staging_count_o;
 scalar_maps_t rat_o;
 scalar_maps_t rrat_o;
 scalar_owners_t owners_o;
 rename_checkpoints_t checkpoints_o;
 logic recovery_active_o;
 logic protocol_error_o;
 logic exhaustion_o;
 pc_t reset_pc_i;
 logic single_live_i;
 logic access_valid_o;
 logic access_ready_i;
 pc_t access_pc_o;
 fetch_parcel_mask_t executable_i;
 logic cache_valid_o;
 logic cache_ready_i;
 fetch_block_req_t cache_o;
 logic response_valid_i;
 logic response_ready_o;
 fetch_block_rsp_t response_i;
 logic cache_sync_valid_o;
 logic cache_sync_ready_i,cache_sync_done_i;
 frontend_status_t frontend_status_o;
 typedef struct packed {fetch_block_rsp_t payload;int due;} cache_job_t;
 typedef struct packed {dispatch_admission_t admission;int due;logic[63:0] result;logic result_sent;logic branch_sent;} execution_job_t;
 cache_job_t cache_jobs[$];execution_job_t execution_jobs[$];
 cache_job_t cj;execution_job_t ej;
 integer trace_fd;string trace_path;
 int cycle,seed,random_state,admitted,retired,cancelled,writes,peak_rob,peak_staging;
 int cache_selected,branch_selected,work_selected[RENAME_WIDTH];
 logic branch_accepted,duplicate_pending;
 rob_resolution_t duplicate_report;
 int duplicates_drained;
 logic[63:0] value_model[2][SCALAR_CAPACITY];
 generation_t value_generation[2][SCALAR_CAPACITY];
 bit value_ready[2][SCALAR_CAPACITY];
 int operand_checks,ooo_executions,unauthorized_channel,unauthorized_rejections;
 logic mixed_mode;
 logic branch_mode,fence_mode,ooo_mode,hold_restart,held_once,release_hold;
 instr_id_t held_boundary;
 int hold_started,superseded;
 logic [RENAME_WIDTH-1:0] accepted_work;
 int accepted_dispatch;
 dispatch_admissions_t captured_admission;
 logic accepted_cache,accepted_response,accepted_recovery;
 /* verilator lint_on UNUSEDSIGNAL */
 /* verilator lint_off UNUSEDSIGNAL */
 rob_head_bundle_t retirement_heads_o;
 logic accepted_recovery_valid_o;
 recovery_t accepted_recovery_o;
 /* verilator lint_on UNUSEDSIGNAL */
 eisoc_core_scheduling dut(.ordered_service_enable_i(1'b1),.*);
 function automatic int unsigned random_word();
  random_state ^= random_state<<13;random_state ^= random_state>>17;random_state ^= random_state<<5;
  return unsigned'(random_state);
 endfunction
 task automatic check(bit p,string message);assert(p)else $fatal(1,"CORE-C %s cycle=%0d",message,cycle);endtask
 task automatic tick();#5;clk_i=1;#5;clk_i=0;#1;endtask
 initial begin : waveform
  string wave;
  if($value$plusargs("WAVE=%s",wave))begin $dumpfile(wave);$dumpvars(0,tb_core_scheduling);end
 end
 initial begin
  operand_checks=0;ooo_executions=0;unauthorized_rejections=0;unauthorized_channel=-1;mixed_mode=$test$plusargs("MIXED");
  for(int b=0;b<2;b++)for(int p=0;p<SCALAR_CAPACITY;p++)begin value_model[b][p]=0;value_generation[b][p]=0;value_ready[b][p]=p<32;end
  clk_i='0;
  rst_ni='0;
  credits_i='0;
  completion_valid_i='0;
  completion_i='0;
  execution_ready_i='0;
  duplicate_pending=0;duplicate_report='0;duplicates_drained=0;
  branch_valid_i='0;
  branch_i='0;
  recovery_valid_i='0;recovery_capacity_i=1;
  recovery_i='0;
  effects_capacity_i='0;
  authorization_ready_i='0;
  cleanup_ready_i='0;
  reset_pc_i='0;
  single_live_i='0;
  access_ready_i='0;
  executable_i='0;
  cache_ready_i='0;
  response_valid_i='0;
  response_i='0;
  cache_sync_ready_i='0;
  cache_sync_done_i='0;
  trace_fd=0;if($value$plusargs("trace=%s",trace_path))trace_fd=$fopen(trace_path,"w");
  seed=1;if($value$plusargs("seed=%d",seed))begin end
  ooo_mode=$test$plusargs("OOO");hold_restart=0;held_once=0;held_boundary=0;hold_started=0;superseded=0;
  branch_mode=$test$plusargs("BRANCH");fence_mode=$test$plusargs("FENCE");credits_i.system_service=1;credits_i.lq=count_width(LQ_ENTRIES)'(LQ_ENTRIES);credits_i.sq=count_width(SQ_ENTRIES)'(SQ_ENTRIES);credits_i.atomic_service=1;
  random_state=seed;admitted=0;retired=0;cancelled=0;writes=0;peak_rob=0;peak_staging=0;
  reset_pc_i=pc_t'(RESET_VECTOR);tick();rst_ni=1;executable_i='1;
  cleanup_ready_i=1;authorization_ready_i=1;cache_sync_ready_i=1;
  for(cycle=0;cycle<2200;cycle++)begin
   access_ready_i=cycle<1400;cache_ready_i=1;cache_sync_done_i=cache_sync_valid_o;
   credits_i.int_iq=count_width(INT_IQ_DEPTH)'(INT_IQ_DEPTH-execution_jobs.size());
   if(execution_jobs.size()>=INT_IQ_DEPTH)credits_i.int_iq=0;
   if((random_word()%9)==0)credits_i.int_iq=0;
   effects_capacity_i=retire_count_t'(random_word()%(COMMIT_WIDTH+1));
   execution_ready_i=INPUT_RECORDS'(random_word());
   completion_valid_i=0;completion_i='0;branch_valid_i=0;branch_i='0;branch_selected=-1;
   if(duplicate_pending)begin branch_valid_i=1;branch_i=duplicate_report;end
   for(int c=0;c<RENAME_WIDTH;c++)work_selected[c]=-1;
   // Newest ready work first: deliberately execute out of order.
   for(int j=execution_jobs.size()-1;j>=0;j--)begin
    if(branch(execution_jobs[j].admission.instruction.decoded) && !execution_jobs[j].branch_sent && !branch_valid_i && execution_jobs[j].due<=cycle)begin
     branch_selected=j;branch_valid_i=1;branch_i.work=execution_jobs[j].admission.work;branch_i.actual_taken=1;
     branch_i.actual_target=execution_jobs[j].admission.instruction.decoded.fetched.pc+8;branch_i.actual_next_pc=branch_i.actual_target;
    end
    for(int c=0;c<RENAME_WIDTH;c++)if(!completion_valid_i[c] && !execution_jobs[j].result_sent && execution_jobs[j].due<=cycle &&
      (!execution_jobs[j].admission.instruction.decoded.mem_ctrl.store ||
       !work_matches(banks_o[bank_of(int'(execution_jobs[j].admission.work.parent.index))][row_of(int'(execution_jobs[j].admission.work.parent.index))],execution_jobs[j].admission.work) ||
       banks_o[bank_of(int'(execution_jobs[j].admission.work.parent.index))][row_of(int'(execution_jobs[j].admission.work.parent.index))].authorization_issued))begin
     completion_valid_i[c]=1;work_selected[c]=j;
     completion_i[c].work=execution_jobs[j].admission.work;
     completion_i[c].execution_done=1;
     completion_i[c].memory_complete=execution_jobs[j].admission.instruction.decoded.exec_class==EXEC_MEM;
     completion_i[c].ordered_complete=execution_jobs[j].admission.instruction.decoded.mem_ctrl.store;
     completion_i[c].effect_valid=execution_jobs[j].admission.instruction.decoded.fp_ctrl.writes_fflags;
     completion_i[c].result_valid=execution_jobs[j].admission.instruction.scalar_mapping.valid;
     completion_i[c].destination=execution_jobs[j].admission.instruction.scalar_mapping.new_mapping;
     completion_i[c].result_value=branch(execution_jobs[j].admission.instruction.decoded) ?
      execution_jobs[j].admission.instruction.decoded.fetched.pc+64'(instr_length_bytes(execution_jobs[j].admission.instruction.decoded.fetched.length)) : execution_jobs[j].result;
     break;
    end
   end
   // Independent architectural validation service; never manufactures ordinary execution.
   for(int b=0;b<ROB_BANKS;b++)for(int r=0;r<ROB_ROWS;r++)if(banks_o[b][r].live && banks_o[b][r].required.validation && !banks_o[b][r].satisfied.validation)begin
    for(int c=0;c<RENAME_WIDTH;c++)if(!completion_valid_i[c])begin
     completion_valid_i[c]=1;completion_i[c]='0;completion_i[c].work=initial_work(banks_o[b][r].instruction);completion_i[c].state_validation_complete=1;break;
    end
   end
   unauthorized_channel=-1;
   for(int slot=0;slot<SCALAR_IQ_SLOTS;slot++)if(unauthorized_channel<0 && issue_entries_o[slot].valid && issue_entries_o[slot].instruction.scalar_mapping.valid)begin
    for(int c=0;c<RENAME_WIDTH;c++)if(!completion_valid_i[c] && unauthorized_channel<0)begin
     unauthorized_channel=c;completion_valid_i[c]=1;completion_i[c]='0;
     completion_i[c].work=issue_entries_o[slot].work;completion_i[c].execution_done=1;completion_i[c].result_valid=1;
     completion_i[c].destination=issue_entries_o[slot].instruction.scalar_mapping.new_mapping;
    end
   end
   response_valid_i=0;response_i='0;cache_selected=-1;
   for(int j=0;j<cache_jobs.size();j++)if(cache_jobs[j].due<=cycle && cache_selected<0)begin
    response_valid_i=1;response_i=cache_jobs[j].payload;cache_selected=j;
   end
   if(cycle==1450)begin
    recovery_valid_i=1;recovery_i='0;recovery_i.rename_command.authorized=1;
    recovery_i.rename_command.kind=RENAME_COMMITTED;recovery_i.rename_command.retained_references_discharged=1;
    recovery_i.rename_command.scope='{cause:REC_REPLAY,scope:REC_ARCHITECTURAL,boundary_valid:1'b0,boundary:64'd0,boundary_inclusive:1'b0,redirect_valid:1'b0,redirect_pc:pc_t'(RESET_VECTOR)};
    // Model owns result values; no service retains physical source reads.
   end
   // A controlled handshake stall exposes an older branch overtaking a
   // retained younger restart; all parents and predictor state remain real RTL.
   if(ooo_mode && !held_once && dut.restart_pending)begin
    for(int b=0;b<ROB_BANKS;b++)for(int r=0;r<ROB_ROWS;r++)
     if(banks_o[b][r].live && branch(banks_o[b][r].instruction.decoded) && !banks_o[b][r].branch_resolved &&
        banks_o[b][r].instruction.decoded.fetched.instr_id<dut.restart.boundary)begin
      recovery_capacity_i=0;
      hold_restart=1;held_once=1;held_boundary=dut.restart.boundary;hold_started=cycle;
     end
   end
   #2;
   release_hold=hold_restart && dut.verdict.accepted && !dut.verdict.rejected && dut.resolution.instr_id<held_boundary;
   if(release_hold)superseded++;
   check(!hold_restart || cycle-hold_started<250,"retained restart older-resolution progress");
   check(!protocol_error_o && !frontend_status_o.release_error,"ownership protocol");
   if(unauthorized_channel>=0)begin
    check(completion_ready_o[unauthorized_channel] && !completion_applied_o[unauthorized_channel] && !write_accept_o[unauthorized_channel],"unexecuted work cannot complete");unauthorized_rejections++;
   end
   branch_accepted=branch_valid_i && branch_ready_o;
   accepted_dispatch=int'(admission_count_o);captured_admission=admission_o;
   accepted_execution=execution_valid_o & execution_ready_i;captured_execution=execution_o;
   accepted_work=completion_valid_i & completion_ready_o;
   for(int d=0;d<INPUT_RECORDS;d++)if(execution_valid_o[d] && execution_ready_i[d])begin
    bit older_blocked;older_blocked=0;
    for(int q=0;q<SCALAR_IQ_SLOTS;q++)if(issue_entries_o[q].valid && issue_entries_o[q].work.instr_id<execution_o[d].work.instr_id)
     for(int s=0;s<3;s++)if(issue_entries_o[q].instruction.scalar_src[s].valid && !issue_entries_o[q].instruction.scalar_src[s].ready && !issue_entries_o[q].instruction.scalar_src[s].constant_zero)older_blocked=1;
    if(older_blocked)ooo_executions++;
   end
   for(int d=0;d<INPUT_RECORDS;d++)if(execution_valid_o[d])for(int s=0;s<3;s++)if(execution_o[d].instruction.scalar_src[s].valid)begin
    /* verilator lint_off UNUSEDSIGNAL */
    renamed_operand_t source;bit bank;
    /* verilator lint_on UNUSEDSIGNAL */
    source=execution_o[d].instruction.scalar_src[s];bank=source.physical.reg_class==REG_FP?1:0;
    check(execution_o[d].value_valid[s],"collected source role");operand_checks++;
    if(source.constant_zero)check(execution_o[d].values[s]==0,"INT zero operand");
    else begin
     check(value_ready[bank][source.physical.index] && value_generation[bank][source.physical.index]==source.physical.generation,"independent allocation-value identity");
     check(execution_o[d].values[s]==value_model[bank][source.physical.index],"independent INT/FP operand value");
    end
   end
   for(int c=0;c<RENAME_WIDTH;c++)if(write_accept_o[c])begin
    /* verilator lint_off UNUSEDSIGNAL */
    rob_entry_t parent;
    /* verilator lint_on UNUSEDSIGNAL */
    parent=banks_o[bank_of(int'(write_o[c].work.parent.index))][row_of(int'(write_o[c].work.parent.index))];
    check(write_o[c]==completion_i[c],"accepted register payload coupling");

   end
   accepted_cache=cache_valid_o && cache_ready_i;accepted_response=response_valid_i && response_ready_o;
   accepted_recovery=recovery_valid_i && recovery_ready_o;
   admitted+=accepted_dispatch;retired+=int'(retired_count_o);cancelled+=int'(dut.cancel_count);writes+=$countones(write_accept_o);
   if(int'(occupancy_o)>peak_rob)peak_rob=int'(occupancy_o);
   if(int'(staging_count_o)>peak_staging)peak_staging=int'(staging_count_o);
   cj='0;cj.payload.request_id=cache_o.request_id;cj.due=cycle+1+int'(random_word()%13);
   for(int p=0;p<FETCH_PARCELS;p++)if(cache_o.requested_parcels[p])begin
    cj.payload.data_valid[p]=1;
    begin
     logic[31:0] instruction_word;
     instruction_word=((64'(cache_o.block_addr)+64'(2*p))%16<8) ? 32'h00128293:32'h00100313;
     if(mixed_mode)case(((64'(cache_o.block_addr)+64'(2*p))%32)/4)
      0:instruction_word=32'h00128293; // ADDI x5,x5,1
      1:instruction_word=32'hd20280d3; // FCVT.D.W f1,x5
      2:instruction_word=32'h02108153; // FADD.D f2,f1,f1
      3:instruction_word=32'h0a2081c3; // FMADD.D f3,f1,f2,f1
      4:instruction_word=32'h0012b027; // FSD f1,0(x5)
      5:instruction_word=32'h0002b207; // FLD f4,0(x5)
      6:instruction_word=32'hc20202d3; // FCVT.W.D x5,f4
      default:instruction_word=32'h00100313;
     endcase
     if(fence_mode && ((64'(cache_o.block_addr)+64'(2*p))%64)/4==6)instruction_word=32'h0000100f;
     if(branch_mode && ((64'(cache_o.block_addr)+64'(2*p))%64)/4==4)instruction_word=ooo_mode?32'h00000463:32'h008000ef;
     if(branch_mode && ((64'(cache_o.block_addr)+64'(2*p))%64)/4==10)instruction_word=32'h00000463;
     cj.payload.data[16*p+:16]=((64'(cache_o.block_addr)+64'(2*p))%4==0)?instruction_word[15:0]:instruction_word[31:16];
    end
   end
   if(trace_fd!=0)begin
    for(int l=0;l<int'(retired_count_o);l++)$fdisplay(trace_fd,"RETIRE %0d",dut.retire[l].reference.instr_id);
    for(int l=0;l<int'(dut.cancel_count);l++)$fdisplay(trace_fd,"CANCEL %0d",dut.cancel[l].instr_id);
    if(dut.u_backend.phase_q==BACKEND_FINISH && !dut.u_backend.rename_active && dut.u_backend.fence_wait_q)
     $fdisplay(trace_fd,"FENCE %0d",banks_o[bank_of(int'(dut.u_backend.fence_slot_q))][row_of(int'(dut.u_backend.fence_slot_q))].instruction.decoded.fetched.instr_id);
    if(dut.u_backend.frontend_resolution_fire && dut.verdict.accepted && !dut.verdict.rejected)$fdisplay(trace_fd,"BRANCH %0d",dut.resolution.instr_id);
    for(int c=0;c<RENAME_WIDTH;c++)if(completion_applied_o[c])$fdisplay(trace_fd,"RESULT %0d %0d %0d",completion_i[c].work.instr_id,completion_i[c].work.parent.index,completion_i[c].work.parent.generation);
    for(int l=0;l<accepted_dispatch;l++)$fdisplay(trace_fd,"ALLOC %0d %0d %0d %0d %0d %0d %0d %0d %0d %0d %0d",
     admission_o[l].work.instr_id,admission_o[l].work.parent.index,admission_o[l].work.parent.generation,
     admission_o[l].instruction.scalar_mapping.arch_index,admission_o[l].instruction.scalar_mapping.new_mapping.index,
     admission_o[l].instruction.scalar_mapping.new_mapping.generation,admission_o[l].instruction.scalar_mapping.old_mapping.index,
     admission_o[l].instruction.scalar_mapping.old_mapping.generation,admission_o[l].instruction.scalar_mapping.valid,branch(admission_o[l].instruction.decoded),admission_o[l].instruction.decoded.opcode==OP_FENCE_I);
   end
   for(int c=0;c<RENAME_WIDTH;c++)if(write_accept_o[c])begin
    bit bank;bank=write_o[c].destination.reg_class==REG_FP?1:0;
    value_model[bank][write_o[c].destination.index]=write_o[c].result_value;
    value_generation[bank][write_o[c].destination.index]=write_o[c].destination.generation;
    value_ready[bank][write_o[c].destination.index]=1;
   end
   for(int l=0;l<accepted_dispatch;l++)if(admission_o[l].instruction.scalar_mapping.valid)begin
    bit bank;bank=admission_o[l].instruction.scalar_mapping.reg_class==REG_FP?1:0;
    value_generation[bank][admission_o[l].instruction.scalar_mapping.new_mapping.index]=admission_o[l].instruction.scalar_mapping.new_mapping.generation;
    value_ready[bank][admission_o[l].instruction.scalar_mapping.new_mapping.index]=0;
   end
   tick();
   if(trace_fd!=0 && !recovery_active_o)begin
    $fwrite(trace_fd,"MAP");for(int a=0;a<32;a++)$fwrite(trace_fd," %0d %0d",rat_o[0][a].index,rat_o[0][a].generation);$fwrite(trace_fd,"\n");
    $fwrite(trace_fd,"OWN");for(int p=0;p<INT_PRF_ENTRIES;p++)if(owners_o[0][p].allocated)$fwrite(trace_fd," %0d %0d",p,owners_o[0][p].generation);$fwrite(trace_fd,"\n");
    $fwrite(trace_fd,"LIVE");for(int n=0;n<int'(occupancy_o);n++)begin
     int slot;slot=(int'(dut.u_backend.head_index)+n)%ROB_ENTRIES;
     if(banks_o[bank_of(slot)][row_of(slot)].live)$fwrite(trace_fd," %0d",banks_o[bank_of(slot)][row_of(slot)].instruction.decoded.fetched.instr_id);
    end
    $fwrite(trace_fd,"\n");
   end
   if(branch_accepted)begin
    if(duplicate_pending)begin duplicate_pending=0;duplicates_drained++;end
    else begin duplicate_report=branch_i;duplicate_pending=1;end
   end
   if(release_hold)begin recovery_capacity_i=1;hold_restart=0;end
   if(accepted_recovery)recovery_valid_i=0;
   if(accepted_response)cache_jobs.delete(cache_selected);
   if(accepted_cache)cache_jobs.push_back(cj);
   for(int j=execution_jobs.size()-1;j>=0;j--)begin
    for(int c=0;c<RENAME_WIDTH;c++)if(accepted_work[c] && work_selected[c]==j)execution_jobs[j].result_sent=1;
    if(branch_accepted && branch_selected==j)execution_jobs[j].branch_sent=1;
    if(execution_jobs[j].result_sent && (!branch(execution_jobs[j].admission.instruction.decoded) || execution_jobs[j].branch_sent))execution_jobs.delete(j);
   end
   for(int l=0;l<INPUT_RECORDS;l++)if(accepted_execution[l])begin
    ej='0;ej.admission.work=captured_execution[l].work;ej.admission.instruction=captured_execution[l].instruction;
    ej.result=captured_execution[l].values[0]+captured_execution[l].instruction.decoded.immediate;
    // Bit-preserving external execution stimulus, not an arithmetic ISA model.
    if(captured_execution[l].instruction.decoded.exec_class==EXEC_FP)
      ej.result=captured_execution[l].values[0]^captured_execution[l].values[1]^captured_execution[l].values[2]^64'h8000000000000001;
    if(captured_execution[l].instruction.decoded.mem_ctrl.load)ej.result=captured_execution[l].values[0]^64'hdeadbeefcafef00d;
    ej.due=cycle+5+int'(random_word()%35);
    if(ooo_mode && branch(ej.admission.instruction.decoded) && ej.admission.instruction.decoded.fetched.pc%64==16)ej.due=cycle+120;
    execution_jobs.push_back(ej);
   end
  end
  if(ooo_mode)check(superseded>0 && !hold_restart,"older branch superseded retained restart");
  check(retired>20 && writes>20,"real instruction progress");
  check(occupancy_o==0 && staging_count_o==0 && live_count_o==0 && !recovery_active_o,"backend final drain");
  check(rat_o==rrat_o,"rename final drain");
  for(int s=0;s<SCALAR_IQ_SLOTS;s++)check(!issue_entries_o[s].valid,"IQ drain");
  for(int d=0;d<INPUT_RECORDS;d++)check(input_states_o[d]==INPUT_FREE,"operand record drain");
  for(int b=0;b<BR_CHECKPOINTS;b++)check(!checkpoints_o[b].valid,"checkpoint drain");
  check(cache_jobs.size()==0 && execution_jobs.size()==0,"external owner drain");
  check(int'(frontend_status_o.free_ftq)==FTQ_ENTRIES && frontend_status_o.transactions_drained,"frontend FTQ drain");
  if(trace_fd!=0)$fclose(trace_fd);
  check(dut.u_frontend.u_fetch.unused_occupancy==0 && dut.u_frontend.u_decode.u_buffer.count_q==0,"frontend buffer drain");
  check(dut.u_frontend.u_predictor.unused_log_count==0 && dut.u_frontend.u_predictor.training_empty && !dut.u_frontend.u_predictor.busy,"predictor speculative drain");
  for(int b=0;b<2;b++)begin
   int allocated;allocated=0;
   for(int p=0;p<SCALAR_CAPACITY;p++)begin
    allocated+=int'(owners_o[b][p].allocated);check(!owners_o[b][p].producer_valid,"producer drain");
   end
   check(allocated==32,"committed allocation conservation");
  end
  check(unauthorized_rejections>0,"unexecuted completion rejection exercised");
  $display("PASS unexecuted completion rejections=%0d",unauthorized_rejections);
  check(ooo_executions>0,"younger execution before blocked older work");
  $display("PASS operand value checks=%0d mixed=%0d younger-before-blocked=%0d",operand_checks,mixed_mode,ooo_executions);
  $display("PASS CORE-C seed=%0d admitted=%0d retired=%0d cancelled=%0d writes=%0d peak_rob=%0d peak_staging=%0d",seed,admitted,retired,cancelled,writes,peak_rob,peak_staging);
  check(!duplicate_pending && (!branch_mode || duplicates_drained>0),"duplicate branch service drain");
  $display("PASS duplicate branch ingress drained=%0d",duplicates_drained);$finish;
 end
endmodule
`default_nettype wire
