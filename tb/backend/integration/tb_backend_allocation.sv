`default_nettype none
module tb_backend_allocation;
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
 /* verilator lint_off UNUSEDSIGNAL */
 logic clk_i,rst_ni;
 decode_out_count_t transfer_count_i;
 decoded_bundle_t transfer_i;
 decode_out_count_t capacity_o;
 dispatch_credits_t credits_i;
 rename_count_t admission_count_o;
 dispatch_admissions_t admission_o;
 logic[RENAME_WIDTH-1:0] completion_valid_i;
 rob_completions_t completion_i;
 logic[RENAME_WIDTH-1:0] completion_ready_o,completion_applied_o;
 logic[RENAME_WIDTH-1:0] write_capacity_i;
 logic[RENAME_WIDTH-1:0] write_accept_o;
 rob_completions_t write_o;
 logic branch_valid_i;
 rob_resolution_t branch_i;
 logic branch_ready_o;
 logic frontend_resolution_valid_o;
 branch_resolution_t frontend_resolution_o;
 logic frontend_resolution_ready_i;
 resolution_verdict_t frontend_verdict_i;
 logic recovery_valid_i,recovery_capacity_i;
 backend_recovery_t recovery_i;
 logic recovery_ready_o;
 logic frontend_recovery_valid_o;
 recovery_t frontend_recovery_o;
 logic frontend_recovery_ready_i;
 logic frontend_restart_valid_i,frontend_restart_pending_i;
 recovery_t frontend_restart_i;
 logic frontend_restart_ready_o;
 retire_count_t effects_capacity_i;
 retire_count_t retire_offer_o;
 retire_bundle_t retire_o;
 retire_count_t retire_accept_i;
 retire_count_t retired_count_o;
 logic authorization_valid_o;
 logic authorization_ready_i;
 rob_entry_t head_service_o;
 logic fault_valid_o;
 logic cleanup_valid_o;
 rob_cleanup_t cleanup_o;
 logic cleanup_ready_i;
 logic frontend_fence_valid_o;
 recovery_t frontend_fence_o;
 logic frontend_fence_ready_i,frontend_fence_done_i;
 backend_release_count_t cancel_count_o;
 backend_release_batch_t cancel_o;
 rob_banks_t banks_o;
 rob_count_t occupancy_o,live_count_o;
 staging_count_t staging_count_o;
 scalar_maps_t rat_o,rrat_o;
 scalar_owners_t owners_o;
 rename_checkpoints_t checkpoints_o;
 logic recovery_active_o,protocol_error_o,exhaustion_o;
 renamed_instr_t saved[16];
 /* verilator lint_on UNUSEDSIGNAL */
    /* verilator lint_off UNUSEDSIGNAL */
    logic unused_scheduling_recovery_fire;
    recovery_t unused_scheduling_recovery;
    /* verilator lint_on UNUSEDSIGNAL */
 /* verilator lint_off UNUSEDSIGNAL */
 rob_head_bundle_t retirement_heads_o;
 /* verilator lint_on UNUSEDSIGNAL */
 eisoc_backend_allocation dut(.ordered_service_enable_i(1'b1),.scheduling_recovery_fire_o(unused_scheduling_recovery_fire),.scheduling_recovery_o(unused_scheduling_recovery),.*);
 task automatic tick();#5;if(protocol_error_o && dut.undo_valid && !dut.undo_ready)$fatal(1,"BACKEND-B invalid retained mapping undo");check(!protocol_error_o,"protocol");clk_i=1;#5;clk_i=0;#1;endtask
 task automatic check(bit p,string message);assert(p)else $fatal(1,"BACKEND-B %s",message);endtask
 task automatic enqueue(int id,arch_reg_idx_t dst,bit jump=0);
  transfer_count_i=1;transfer_i='0;transfer_i[0].disposition=DISP_EXEC;
  transfer_i[0].opcode=jump?OP_JAL:OP_ADD;transfer_i[0].exec_class=EXEC_INT;
  transfer_i[0].fetched.instr_id=64'(id);
  transfer_i[0].dst='{valid:1'b1,reg_class:REG_INT,index:arch_reg_idx_t'(dst)};
  tick();transfer_count_i=0;#1;
 endtask
 task automatic allocate(int id,arch_reg_idx_t dst,logic[3:0] h,bit jump=0);
  enqueue(id,dst,jump);check(admission_count_o==1,"admit one");saved[h]=admission_o[0].instruction;tick();
 endtask
 task automatic result(logic[3:0] h);
  completion_i='0;completion_i[0].work=initial_work(saved[h]);completion_i[0].result_valid=1;
  completion_i[0].destination=saved[h].scalar_mapping.new_mapping;completion_i[0].execution_done=1;completion_valid_i=1;#1;
 endtask
 task automatic recover(int id,bit inclusive);
  recovery_i='0;recovery_i.rename_command.authorized=1;recovery_i.rename_command.kind=RENAME_UNDO;
  recovery_i.rename_command.scope='{cause:REC_REPLAY,scope:REC_ARCHITECTURAL,boundary_valid:1'b1,boundary:64'(id),boundary_inclusive:inclusive,redirect_valid:1'b1,redirect_pc:64'h1000};
  for(int h=0;h<16;h++)if(saved[h].decoded.fetched.instr_id==64'(id))
   recovery_i.boundary_owner='{parent:saved[h].parent,instr_id:64'(id)};
  recovery_valid_i=1;#1;check(recovery_ready_o,"qualified recovery");tick();recovery_valid_i=0;#1;
 endtask
 task automatic drain_recovery();
  for(int t=0;t<ROB_ENTRIES*3+20;t++)begin
   if(!recovery_active_o)return;
   tick();
  end
  $fatal(1,"BACKEND-B recovery timeout");
 endtask
 initial begin : waveform
  string wave;
  if($value$plusargs("WAVE=%s",wave))begin $dumpfile(wave);$dumpvars(0,tb_backend_allocation);end
 end
 initial begin
  clk_i='0;
  rst_ni='0;
  transfer_count_i='0;
  transfer_i='0;
  credits_i='0;
  completion_valid_i='0;
  completion_i='0;
  write_capacity_i='0;
  branch_valid_i='0;
  branch_i='0;
  frontend_resolution_ready_i='0;
  frontend_verdict_i='0;
  recovery_valid_i='0;recovery_capacity_i=1;
  recovery_i='0;
  frontend_recovery_ready_i='0;
  frontend_restart_valid_i='0;frontend_restart_pending_i=0;
  frontend_restart_i='0;
  effects_capacity_i='0;
  retire_accept_i='0;
  authorization_ready_i='0;
  cleanup_ready_i='0;
  frontend_fence_ready_i='0;
  frontend_fence_done_i='0;
  for(int h=0;h<16;h++)saved[h]='0;
  tick();rst_ni=1;
  credits_i.int_iq=count_width(INT_IQ_DEPTH)'(INT_IQ_DEPTH);credits_i.fp_iq=count_width(FP_IQ_DEPTH)'(FP_IQ_DEPTH);credits_i.mem_iq=count_width(MEM_IQ_DEPTH)'(MEM_IQ_DEPTH);
  credits_i.lq=count_width(LQ_ENTRIES)'(LQ_ENTRIES);credits_i.sq=count_width(SQ_ENTRIES)'(SQ_ENTRIES);credits_i.system_service=1;
  write_capacity_i='1;effects_capacity_i=retire_count_t'(COMMIT_WIDTH);frontend_recovery_ready_i=1;cleanup_ready_i=1;
  allocate(10,5,0);allocate(20,5,1);
  check(saved[0].scalar_mapping.new_mapping.index==32 && saved[1].scalar_mapping.old_mapping.index==32,"ordered map history");
  result(1);write_capacity_i=0;#1;check(write_accept_o==0 && !completion_ready_o[0],"result backpressure");tick();
  check(!owners_o[0][33].ready,"stalled result remains busy");
  write_capacity_i='1;#1;check(write_accept_o[0],"result acceptance");tick();completion_valid_i=0;#1;
  check(retire_offer_o==0,"incomplete head blocks retirement");
  result(0);#1;check(retire_offer_o==0,"no completion retirement forwarding");tick();completion_valid_i=0;#1;
  check(retire_offer_o==2,"ordered eligible prefix");effects_capacity_i=1;#1;check(retire_offer_o==1,"effect prequalification");
  retire_accept_i=1;tick();retire_accept_i=0;#1;check(occupancy_o==1 && rrat_o[0][5].index==32,"partial accepted retirement");
  retire_accept_i=1;tick();retire_accept_i=0;#1;check(occupancy_o==0 && rrat_o[0][5].index==33,"ordered reclamation");
  result(0);#1;check(completion_ready_o[0] && !completion_applied_o[0] && !write_accept_o[0],"stale completion consumed");tick();completion_valid_i=0;
  allocate(30,5,2);allocate(40,5,3);allocate(50,5,4);
  recover(40,1);drain_recovery();check(live_count_o==1 && occupancy_o==1 && rat_o[0][5]==map_entry(saved[2].scalar_mapping.new_mapping),"reverse history restore");
  result(2);tick();completion_valid_i=0;#1;retire_accept_i=1;tick();retire_accept_i=0;
  allocate(60,5,5);allocate(70,5,6);allocate(80,5,7);allocate(90,5,8);
  recover(80,1);tick();recover(70,1);drain_recovery();
  check(live_count_o==1 && rat_o[0][5]==map_entry(saved[5].scalar_mapping.new_mapping),"monotonic recovery extension");
  result(5);tick();completion_valid_i=0;#1;retire_accept_i=1;tick();retire_accept_i=0;
  // Two unresolved branches, younger correct resolution, then older checkpoint recovery.
  allocate(100,1,0,1);allocate(110,2,1,1);allocate(120,5,2);
  branch_i='0;branch_i.work=initial_work(saved[1]);branch_i.actual_taken=1;branch_valid_i=1;#1;
  check(branch_ready_o,"younger branch report retention");tick();branch_valid_i=0;
  frontend_resolution_ready_i=1;frontend_verdict_i='{accepted:1'b1,correct:1'b1,restart:1'b0,rejected:1'b0,fault:1'b0};
  #1;check(frontend_resolution_valid_o,"retained resolution");tick();frontend_resolution_ready_i=0;frontend_verdict_i='0;tick();
  check(checkpoints_o[saved[0].checkpoint.index].valid && !checkpoints_o[saved[1].checkpoint.index].valid,"younger-first checkpoint release");
  // Model the predictor's accepted restart verdict for B0, preserving its link result.
  branch_i.work=initial_work(saved[0]);branch_valid_i=1;tick();branch_valid_i=0;
  frontend_resolution_ready_i=1;frontend_verdict_i='{accepted:1'b1,correct:1'b0,restart:1'b1,rejected:1'b0,fault:1'b0};tick();frontend_resolution_ready_i=0;frontend_verdict_i='0;
  frontend_restart_i='{cause:REC_BRANCH,scope:REC_ARCHITECTURAL,boundary_valid:1'b1,boundary:64'd100,boundary_inclusive:1'b0,redirect_valid:1'b1,redirect_pc:64'h2000};
  frontend_restart_pending_i=1;frontend_restart_valid_i=1;#1;check(frontend_restart_ready_o,"checkpoint restart admission");tick();frontend_restart_pending_i=0;frontend_restart_valid_i=0;
  drain_recovery();check(live_count_o==1 && rat_o[0][1]==map_entry(saved[0].scalar_mapping.new_mapping),"branch link survives");
  result(0);tick();completion_valid_i=0;#1;check(retire_offer_o==1,"branch recovery discharged");retire_accept_i=1;tick();retire_accept_i=0;
  // Fault evidence blocks retirement before architectural fault selection finishes.
  allocate(130,5,3);completion_i='0;completion_i[0].work=initial_work(saved[3]);completion_i[0].fault.recorded=1;
  completion_valid_i=1;tick();completion_valid_i=0;#1;check(!fault_valid_o && retire_offer_o==0,"fault selection incomplete");
  completion_i[0].fault.selection_complete=1;completion_i[0].fault.state_complete=1;completion_valid_i=1;tick();completion_valid_i=0;#1;
  check(fault_valid_o,"precise selected fault");
  recovery_i='0;recovery_i.rename_command.authorized=1;recovery_i.rename_command.kind=RENAME_COMMITTED;
  recovery_i.rename_command.retained_references_discharged=1;
  recovery_i.rename_command.scope.scope=REC_ARCHITECTURAL;recovery_i.rename_command.scope.cause=REC_EXCEPTION;
  recovery_i.boundary_owner='{parent:saved[3].parent,instr_id:64'd130};recovery_valid_i=1;#1;check(recovery_ready_o,"authorized trap flush");tick();recovery_valid_i=0;drain_recovery();
  // Independent bank reports, stale generation/attempt, and bounded arbitration.
  for(int h=0;h<ROB_BANKS+1;h++)allocate(200+h,arch_reg_idx_t'(h+5),4'(h));
  completion_i='0;completion_valid_i=1;completion_i[0].work=initial_work(saved[0]);completion_i[0].execution_done=1;
  completion_i[0].work.parent.generation-=1;#1;check(completion_ready_o[0] && !completion_applied_o[0],"stale parent generation");tick();
  completion_i[0].work=initial_work(saved[0]);completion_i[0].work.attempt=1;#1;check(!completion_applied_o[0],"unrecognized attempt");tick();completion_valid_i=0;
  completion_i='0;completion_valid_i=3;
  completion_i[0].work=initial_work(saved[0]);completion_i[0].execution_done=1;
  completion_i[1].work=initial_work(saved[ROB_BANKS]);completion_i[1].execution_done=1;
  #1;check($countones(completion_applied_o)==1,"one report per bank");
  begin
   logic[RENAME_WIDTH-1:0] granted;granted=completion_applied_o;tick();completion_valid_i &= ~granted;#1;
   check($countones(completion_applied_o)==1,"same-bank retained report progresses");tick();completion_valid_i=0;
  end
  recovery_i='0;recovery_i.rename_command.authorized=1;recovery_i.rename_command.kind=RENAME_COMMITTED;
  recovery_i.rename_command.retained_references_discharged=1;recovery_i.rename_command.scope.scope=REC_ARCHITECTURAL;recovery_i.rename_command.scope.cause=REC_REPLAY;
  recovery_valid_i=1;tick();recovery_valid_i=0;drain_recovery();
  // Mixed resource shortage cannot skip the blocked load.
  transfer_i='0;transfer_count_i=2;
  transfer_i[0].disposition=DISP_EXEC;transfer_i[0].opcode=OP_ADD;transfer_i[0].exec_class=EXEC_INT;
  transfer_i[0].fetched.instr_id=300;transfer_i[0].dst='{valid:1'b1,reg_class:REG_INT,index:5'd5};
  transfer_i[1].disposition=DISP_EXEC;transfer_i[1].opcode=OP_LD;transfer_i[1].exec_class=EXEC_MEM;
  transfer_i[1].mem_ctrl.load=1;transfer_i[1].fetched.instr_id=301;transfer_i[1].dst='{valid:1'b1,reg_class:REG_INT,index:5'd6};
  credits_i.mem_iq=0;tick();transfer_count_i=0;#1;check(admission_count_o==1,"resource-feasible prefix");saved[0]=admission_o[0].instruction;tick();
  check(admission_count_o==0 && staging_count_o==1,"blocked load retained");
  transfer_i='0;transfer_count_i=1;transfer_i[0].disposition=DISP_HINT;transfer_i[0].fetched.instr_id=302;tick();transfer_count_i=0;#1;
  check(admission_count_o==0,"younger cannot skip blocked load");
  credits_i.mem_iq=1;#1;check(admission_count_o==2,"load resource restored");saved[1]=admission_o[0].instruction;tick();
  // Dynamically recognized MMIO must obtain head permission before memory completion.
  completion_i='0;completion_valid_i=1;completion_i[0].work=initial_work(saved[1]);completion_i[0].authorization_needed=1;tick();completion_valid_i=0;
  check(!authorization_valid_o,"younger MMIO cannot authorize");
  result(0);tick();completion_valid_i=0;#1;retire_accept_i=1;tick();retire_accept_i=0;#1;
  check(authorization_valid_o,"head MMIO authorization");authorization_ready_i=1;tick();authorization_ready_i=0;
  result(1);completion_i[0].memory_complete=1;completion_i[0].ordered_complete=1;tick();completion_valid_i=0;#1;
  check(retire_offer_o==1,"authorized MMIO finishes");retire_accept_i=1;tick();retire_accept_i=0;
  #1;check(retire_offer_o==1,"hint ordered tracking");retire_accept_i=1;tick();retire_accept_i=0;
  // FENCE.I waits for both younger undo and frontend synchronization.
  transfer_i='0;transfer_count_i=1;transfer_i[0].disposition=DISP_EXEC;transfer_i[0].opcode=OP_FENCE_I;
  transfer_i[0].exec_class=EXEC_SYS;transfer_i[0].fetched.instr_id=400;tick();transfer_count_i=0;tick();
  allocate(410,5,0);frontend_fence_ready_i=1;#1;check(frontend_fence_valid_o,"head fence request");tick();frontend_fence_ready_i=0;
  repeat(8)tick();check(recovery_active_o && retire_offer_o==0,"fence waits synchronization");
  frontend_fence_done_i=1;tick();frontend_fence_done_i=0;drain_recovery();
  check(retire_offer_o==1,"fence combined completion");retire_accept_i=1;tick();retire_accept_i=0;
  // Destinationless work still blocks younger retirement until its execution finishes.
  transfer_i='0;transfer_count_i=2;
  for(int l=0;l<2;l++)begin
   transfer_i[l].disposition=DISP_EXEC;transfer_i[l].opcode=OP_ADD;transfer_i[l].exec_class=EXEC_INT;transfer_i[l].fetched.instr_id=64'd500+64'(l);
  end
  tick();transfer_count_i=0;#1;for(int l=0;l<2;l++)saved[l]=admission_o[l].instruction;tick();
  completion_i='0;completion_valid_i=1;completion_i[0].work=initial_work(saved[1]);completion_i[0].execution_done=1;tick();completion_valid_i=0;#1;
  check(retire_offer_o==0,"incomplete head blocks retirement");
  completion_i[0].work=initial_work(saved[0]);completion_valid_i=1;tick();completion_valid_i=0;effects_capacity_i=retire_count_t'(COMMIT_WIDTH);#1;
  check(retire_offer_o==2,"destinationless completion");retire_accept_i=2;tick();retire_accept_i=0;effects_capacity_i=1;
  // Symbolic vector service only: no vector group RTL or actual vector execution.
  transfer_i='0;transfer_count_i=1;transfer_i[0].disposition=DISP_EXEC;transfer_i[0].opcode=OP_VMV_X_S;
  transfer_i[0].exec_class=EXEC_VEC;transfer_i[0].vec_ctrl.valid=1;transfer_i[0].fetched.instr_id=600;
  transfer_i[0].src[0]='{valid:1'b1,reg_class:REG_VEC,index:5'd4};
  transfer_i[0].dst='{valid:1'b1,reg_class:REG_INT,index:5'd5};tick();transfer_count_i=0;#1;
  check(admission_count_o==0,"unimplemented vector service blocked");credits_i.vector_service=1;#1;
  check(admission_count_o==1,"combined scalar vector admission");saved[0]=admission_o[0].instruction;check(!saved[0].scalar_src[0].valid && saved[0].decoded.src[0].reg_class==REG_VEC,"symbolic vector source preserved");tick();credits_i.vector_service=0;
  // The external model reports arithmetic progress, but closure/effect validation remains pending.
  result(0);tick();completion_valid_i=0;#1;check(retire_offer_o==0,"vector aggregate obligations pending");
  completion_i='0;completion_i[0].work=initial_work(saved[0]);completion_i[0].fault.recorded=1;completion_valid_i=1;tick();completion_valid_i=0;#1;
  check(!fault_valid_o && retire_offer_o==0,"vector fault selection incomplete");
  completion_i[0].fault.selection_complete=1;completion_i[0].fault.state_complete=1;completion_valid_i=1;tick();completion_valid_i=0;#1;
  check(fault_valid_o,"modeled vector fault selected");
  // Cancel the symbolic instruction; this is not a vector partial-state restore test.
  recovery_i='0;recovery_i.rename_command.authorized=1;recovery_i.rename_command.kind=RENAME_COMMITTED;
  recovery_i.rename_command.retained_references_discharged=1;recovery_i.rename_command.scope.scope=REC_ARCHITECTURAL;recovery_i.rename_command.scope.cause=REC_REPLAY;
  recovery_valid_i=1;tick();recovery_valid_i=0;drain_recovery();
  // A checkpoint supersedes a partially consumed walk without re-reclaiming its youngest allocation.
  allocate(700,1,0,1);allocate(710,5,1);allocate(720,5,2);allocate(730,5,3);
  recover(720,1);tick();
  recovery_i='0;recovery_i.rename_command.authorized=1;recovery_i.rename_command.kind=RENAME_CHECKPOINT;
  recovery_i.rename_command.scope='{cause:REC_BRANCH,scope:REC_ARCHITECTURAL,boundary_valid:1'b1,boundary:64'd700,boundary_inclusive:1'b0,redirect_valid:1'b1,redirect_pc:64'h2000};
  recovery_i.boundary_owner='{parent:saved[0].parent,instr_id:64'd700};
  recovery_i.rename_command.branch='{checkpoint:saved[0].checkpoint,producer:recovery_i.boundary_owner};recovery_valid_i=1;#1;
  check(recovery_ready_o,"checkpoint supersedes reverse walk");tick();recovery_valid_i=0;drain_recovery();
  check(live_count_o==1 && rat_o[0][1]==map_entry(saved[0].scalar_mapping.new_mapping),"superseding checkpoint preserves branch");
  recovery_i='0;recovery_i.rename_command.authorized=1;recovery_i.rename_command.kind=RENAME_COMMITTED;
  recovery_i.rename_command.retained_references_discharged=1;recovery_i.rename_command.scope.scope=REC_ARCHITECTURAL;recovery_i.rename_command.scope.cause=REC_REPLAY;
  recovery_valid_i=1;tick();recovery_valid_i=0;drain_recovery();
  // Exhaust actual scalar capacity against actual ROB capacity, then cancel both owner locations.
  for(int n=0;n<((INT_PRF_ENTRIES-32<ROB_ENTRIES)?INT_PRF_ENTRIES-32:ROB_ENTRIES);n++)begin
   enqueue(1000+n,5);check(admission_count_o==1,"capacity admission");tick();
  end
  enqueue(2000,5);check(admission_count_o==0,"allocation exhaustion blocks atomically");
  for(int n=1;n<DISPATCH_BUFFER_DEPTH;n++)enqueue(2000+n,5);
  check(capacity_o==0 && int'(staging_count_o)==DISPATCH_BUFFER_DEPTH,"staging full under backend exhaustion");
  check(int'(occupancy_o)==((INT_PRF_ENTRIES-32<ROB_ENTRIES)?INT_PRF_ENTRIES-32:ROB_ENTRIES),"exhaustion occupancy");
  recovery_i='0;recovery_i.rename_command.authorized=1;recovery_i.rename_command.kind=RENAME_COMMITTED;
  recovery_i.rename_command.retained_references_discharged=1;recovery_i.rename_command.scope.scope=REC_ARCHITECTURAL;recovery_i.rename_command.scope.cause=REC_REPLAY;
  recovery_valid_i=1;#1;check(int'(cancel_count_o)==int'(live_count_o)+int'(staging_count_o),"combined cancellation batch");tick();recovery_valid_i=0;drain_recovery();
  check(occupancy_o==0 && rat_o==rrat_o,"final map drain");
  $display("PASS BACKEND-B admission completion retirement reverse recovery");$finish;
 end
endmodule
`default_nettype wire
