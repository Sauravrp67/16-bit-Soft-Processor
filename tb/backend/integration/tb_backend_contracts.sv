`default_nettype none
module tb_backend_contracts;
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
 task automatic tick();#5;check(!protocol_error_o,"protocol");clk_i=1;#5;clk_i=0;#1;endtask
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
  if($value$plusargs("WAVE=%s",wave))begin $dumpfile(wave);$dumpvars(0,tb_backend_contracts);end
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
  // FP IQ admission is independent of INT physical destination selection.
  transfer_i='0;transfer_count_i=1;transfer_i[0].disposition=DISP_EXEC;
  transfer_i[0].opcode=OP_FCVT_W_S;transfer_i[0].exec_class=EXEC_FP;transfer_i[0].fetched.instr_id=10;
  transfer_i[0].src[0]='{valid:1'b1,reg_class:REG_FP,index:5'd0};
  transfer_i[0].dst='{valid:1'b1,reg_class:REG_INT,index:5'd5};
  credits_i.fp_iq=0;tick();transfer_count_i=0;#1;check(admission_count_o==0,"FP resource demand");
  credits_i.fp_iq=1;#1;check(admission_count_o==1,"FP conversion admission");
  check(admission_o[0].instruction.scalar_src[0].physical.reg_class==REG_FP && admission_o[0].instruction.scalar_mapping.new_mapping.reg_class==REG_INT,"mixed class mapping");
  saved[0]=admission_o[0].instruction;tick();result(0);completion_i[0].state_validation_complete=1;tick();completion_valid_i=0;#1;
  check(retire_offer_o==1,"FP validation complete");retire_accept_i=1;tick();retire_accept_i=0;
  // Static fault is recorded at allocation; only an older successful prefix retires.
  transfer_i='0;transfer_count_i=2;transfer_i[0].disposition=DISP_HINT;transfer_i[0].fetched.instr_id=20;
  transfer_i[1].disposition=DISP_EXCEPTION;transfer_i[1].opcode=OP_FENCE_I;transfer_i[1].fetched.instr_id=30;transfer_i[1].fetched.pc=64'h1234;
  transfer_i[1].exception.valid=1;transfer_i[1].exception.cause=64'd2;transfer_i[1].exception.raw_valid=1;transfer_i[1].exception.raw=32'hffffffff;
  tick();transfer_count_i=0;#1;saved[1]=admission_o[1].instruction;tick();
  check(retire_offer_o==1 && !fault_valid_o,"older eligible prefix before static fault");
  retire_accept_i=1;tick();retire_accept_i=0;#1;
  check(retire_offer_o==0 && fault_valid_o && !frontend_fence_valid_o && head_service_o.instruction.decoded.fetched.pc==64'h1234 && head_service_o.fault.cause==2,"precise static fault boundary");
  allocate(35,5,2);recover(35,1);
  recovery_i='0;recovery_i.rename_command.authorized=1;recovery_i.rename_command.kind=RENAME_COMMITTED;
  recovery_i.rename_command.retained_references_discharged=1;recovery_i.rename_command.scope.scope=REC_ARCHITECTURAL;recovery_i.rename_command.scope.cause=REC_EXCEPTION;
  recovery_i.boundary_owner='{parent:saved[1].parent,instr_id:64'd30};recovery_valid_i=1;#1;check(recovery_ready_o,"older precise trap supersedes active undo");tick();recovery_valid_i=0;drain_recovery();
  // An unresolved older branch cancels a younger fault; it must never request a trap.
  allocate(40,1,0,1);
  transfer_i='0;transfer_count_i=1;transfer_i[0].disposition=DISP_EXCEPTION;transfer_i[0].fetched.instr_id=50;
  transfer_i[0].exception.valid=1;transfer_i[0].exception.cause=64'd2;tick();transfer_count_i=0;tick();
  check(!fault_valid_o && retire_offer_o==0,"wrong-path fault waits for architectural order");
  recovery_i='0;recovery_i.rename_command.authorized=1;recovery_i.rename_command.kind=RENAME_CHECKPOINT;
  recovery_i.rename_command.scope='{cause:REC_BRANCH,scope:REC_ARCHITECTURAL,boundary_valid:1'b1,boundary:64'd40,boundary_inclusive:1'b0,redirect_valid:1'b1,redirect_pc:64'h2000};
  recovery_i.boundary_owner='{parent:saved[0].parent,instr_id:64'd40};
  recovery_i.rename_command.branch='{checkpoint:saved[0].checkpoint,producer:recovery_i.boundary_owner};recovery_valid_i=1;tick();recovery_valid_i=0;drain_recovery();
  check(live_count_o==1 && !fault_valid_o,"wrong-path fault cancelled");
  recovery_i='0;recovery_i.rename_command.authorized=1;recovery_i.rename_command.kind=RENAME_COMMITTED;
  recovery_i.rename_command.retained_references_discharged=1;recovery_i.rename_command.scope.scope=REC_ARCHITECTURAL;recovery_i.rename_command.scope.cause=REC_REPLAY;
  recovery_valid_i=1;tick();recovery_valid_i=0;drain_recovery();
  // Older selective extension exactly on the first bulk-restoration done pulse.
  allocate(800,5,0);allocate(810,1,1,1);allocate(820,5,2);allocate(830,5,3);
  recovery_i='0;recovery_i.rename_command.authorized=1;recovery_i.rename_command.kind=RENAME_CHECKPOINT;
  recovery_i.rename_command.scope='{cause:REC_BRANCH,scope:REC_ARCHITECTURAL,boundary_valid:1'b1,boundary:64'd810,boundary_inclusive:1'b0,redirect_valid:1'b1,redirect_pc:64'h2000};
  recovery_i.boundary_owner='{parent:saved[1].parent,instr_id:64'd810};
  recovery_i.rename_command.branch='{checkpoint:saved[1].checkpoint,producer:recovery_i.boundary_owner};recovery_valid_i=1;tick();recovery_valid_i=0;
  tick();check(dut.rename_done && dut.phase_q==BACKEND_BULK,"bulk completion boundary");
  recover(800,1);drain_recovery();
  // Qualified age arbitration: older branch repair beats younger external replay.
  allocate(900,1,0,1);allocate(910,5,1);allocate(920,6,2);
  frontend_restart_i='{cause:REC_BRANCH,scope:REC_ARCHITECTURAL,boundary_valid:1'b1,
   boundary:64'd900,boundary_inclusive:1'b0,redirect_valid:1'b1,redirect_pc:64'h4000};
  frontend_restart_pending_i=1;frontend_restart_valid_i=1;
  recovery_i='0;recovery_i.rename_command.authorized=1;recovery_i.rename_command.kind=RENAME_UNDO;
  recovery_i.rename_command.scope='{cause:REC_REPLAY,scope:REC_ARCHITECTURAL,boundary_valid:1'b1,
   boundary:64'd920,boundary_inclusive:1'b1,redirect_valid:1'b1,redirect_pc:64'h5000};
  recovery_i.boundary_owner='{parent:saved[2].parent,instr_id:64'd920};
  recovery_valid_i=1;#1;
  check(frontend_restart_ready_o && !recovery_ready_o && !frontend_recovery_valid_o,
   "older branch repair wins over younger external replay");
  tick();frontend_restart_pending_i=0;frontend_restart_valid_i=0;recovery_valid_i=0;
  drain_recovery();check(live_count_o==1,"older repair preserves only its surviving prefix");
  recover(900,1);drain_recovery();

  // Reverse port ordering: an older replay must supersede the younger restart.
  allocate(1000,5,0);allocate(1010,1,1,1);allocate(1020,6,2);
  frontend_restart_i.boundary=1010;frontend_restart_pending_i=1;frontend_restart_valid_i=1;
  recovery_i='0;recovery_i.rename_command.authorized=1;recovery_i.rename_command.kind=RENAME_UNDO;
  recovery_i.rename_command.scope='{cause:REC_REPLAY,scope:REC_ARCHITECTURAL,boundary_valid:1'b1,
   boundary:64'd1000,boundary_inclusive:1'b1,redirect_valid:1'b1,redirect_pc:64'h6000};
  recovery_i.boundary_owner='{parent:saved[0].parent,instr_id:64'd1000};
  recovery_valid_i=1;#1;
  check(recovery_ready_o && frontend_recovery_valid_o && !frontend_restart_ready_o,
   "older external replay wins over younger branch repair");
  tick();frontend_restart_pending_i=0;frontend_restart_valid_i=0;recovery_valid_i=0;
  drain_recovery();check(live_count_o==0,"inclusive older replay removes both candidates");

  // An older head FENCE.I cannot be blocked by a pending younger branch event.
  transfer_i='0;transfer_count_i=1;transfer_i[0].disposition=DISP_EXEC;
  transfer_i[0].opcode=OP_FENCE_I;transfer_i[0].exec_class=EXEC_SYS;
  transfer_i[0].fetched.instr_id=1100;transfer_i[0].fetched.pc=64'h7000;
  transfer_i[0].fetched.length=ILEN_32;
  tick();transfer_count_i=0;#1;check(admission_count_o==1,"head fence admission");
  saved[0]=admission_o[0].instruction;tick();
  allocate(1110,1,1,1);
  frontend_restart_i.boundary=1110;frontend_restart_pending_i=1;frontend_restart_valid_i=1;
  frontend_fence_ready_i=1;#1;
  check(frontend_fence_valid_o && !frontend_restart_ready_o && frontend_fence_o.boundary==1100,
   "oldest head fence wins over younger restart");
  tick();frontend_restart_pending_i=0;frontend_restart_valid_i=0;frontend_fence_ready_i=0;
  frontend_fence_done_i=1;tick();frontend_fence_done_i=0;drain_recovery();
  check(live_count_o==1 && retire_offer_o==1,"fence survives younger cleanup and completes once");
  retire_accept_i=1;tick();retire_accept_i=0;
  check(occupancy_o==0,"age arbitration final drain");
  // Fill the actual ROB without consuming physical registers: ROB pressure wins.
  for(int n=0;n<ROB_ENTRIES;n++)begin
   transfer_i='0;transfer_count_i=1;transfer_i[0].disposition=DISP_HINT;transfer_i[0].fetched.instr_id=64'd2000+64'(n);
   tick();transfer_count_i=0;#1;check(admission_count_o==1,"ROB-only capacity admission");tick();
  end
  enqueue(3000,5);check(admission_count_o==0 && int'(occupancy_o)==ROB_ENTRIES && rat_o==rrat_o,"ROB exhaustion leaks no physical allocation");
  // The retained old branch reference now addresses occupied, reused storage.
  branch_i='0;branch_i.work=initial_work(saved[1]);branch_valid_i=1;#1;
  check(branch_ready_o && !dut.branch_live,"late branch after parent reuse");tick();branch_valid_i=0;
  check(!frontend_resolution_valid_o,"stale branch does not reach predictor");
  result(1);#1;check(completion_ready_o[0] && !completion_applied_o[0] && !write_accept_o[0],"late link result after parent reuse");tick();completion_valid_i=0;
  recovery_i='0;recovery_i.rename_command.authorized=1;recovery_i.rename_command.kind=RENAME_COMMITTED;
  recovery_i.rename_command.retained_references_discharged=1;recovery_i.rename_command.scope.scope=REC_ARCHITECTURAL;recovery_i.rename_command.scope.cause=REC_REPLAY;
  recovery_valid_i=1;tick();recovery_valid_i=0;drain_recovery();
  check(occupancy_o==0 && rat_o==rrat_o,"contract final drain");
  $display("PASS BACKEND contracts FP static fault wrong-path cancellation");$finish;
 end
endmodule
`default_nettype wire
