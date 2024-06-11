`default_nettype none
module tb_writeback;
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
    import eisoc_prf_pkg::*;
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

 prf_reads_t reads;
 prf_values_t values;
 eisoc_prf prf(.clk_i,.rst_ni,.write_accept_i(write_accept_o),.write_i(write_o),.read_i(reads),.value_o(values));
 logic [31:0] decode_word,canonical_word;
 logic [15:0] compressed_word;
 logic compressed,compressed_legal,compressed_hint;
 family_result_t memory_decoded;
 int selected_case;
 eisoc_rvc_decompress rvc(compressed_word,canonical_word,compressed,compressed_legal,compressed_hint);
 eisoc_memory_decode memory_decoder(decode_word,memory_decoded);
    /* verilator lint_off UNUSEDSIGNAL */
    logic unused_scheduling_recovery_fire;
    recovery_t unused_scheduling_recovery;
   
 /* verilator lint_off UNUSEDSIGNAL */
 rob_head_bundle_t retirement_heads_o;
 /* verilator lint_on UNUSEDSIGNAL */
 eisoc_backend_allocation dut(.ordered_service_enable_i(1'b1),.scheduling_recovery_fire_o(unused_scheduling_recovery_fire),.scheduling_recovery_o(unused_scheduling_recovery),.*);
 task automatic clear_all();
  completion_valid_i=0;branch_valid_i=0;frontend_resolution_ready_i=0;frontend_verdict_i='0;
  recovery_i='0;recovery_i.rename_command.authorized=1;recovery_i.rename_command.kind=RENAME_COMMITTED;
  recovery_i.rename_command.retained_references_discharged=1;recovery_i.rename_command.scope.scope=REC_ARCHITECTURAL;
  recovery_i.rename_command.scope.cause=REC_REPLAY;recovery_valid_i=1;#1;check(recovery_ready_o,"correction cleanup accepted");
  tick();recovery_valid_i=0;drain_recovery();
 endtask
 task automatic send_branch(logic[3:0] h,bit fault=0);
  branch_i='0;branch_i.work=initial_work(saved[h]);branch_i.actual_taken=1;branch_i.actual_target=64'h2000;
  branch_i.fault.recorded=fault;branch_i.fault.cause=64'd3;
  branch_i.actual_next_pc=64'h2000;branch_valid_i=1;#1;check(branch_ready_o,"branch ingress available");tick();branch_valid_i=0;
 endtask
 task automatic verdict(bit correct,bit restart,bit fault);
  frontend_verdict_i='{accepted:1'b1,correct:correct,restart:restart,rejected:1'b0,fault:fault};
  frontend_resolution_ready_i=1;#1;check(frontend_resolution_valid_o,"fresh branch reaches predictor");tick();
  frontend_resolution_ready_i=0;frontend_verdict_i='0;
 endtask
 task automatic duplicate(logic[3:0] h);
  send_branch(h);#1;check(!frontend_resolution_valid_o,"duplicate branch drained without predictor effect");
 endtask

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
  if($value$plusargs("WAVE=%s",wave))begin $dumpfile(wave);$dumpvars(0,tb_writeback);end
 end
 initial begin
  reads='0;selected_case=0;decode_word=0;compressed_word=0;
  if($value$plusargs("CASE=%d",selected_case))begin end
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


  for(int n=0;n<RENAME_WIDTH;n++)begin
   transfer_i='0;transfer_count_i=1;
   transfer_i[0].disposition=DISP_EXEC;transfer_i[0].exec_class=EXEC_FP;transfer_i[0].fu_class=FU_FP;
   transfer_i[0].opcode=OP_FADD_D;transfer_i[0].fetched.instr_id=64'(n)+64'd1;
   transfer_i[0].dst='{valid:1'b1,reg_class:REG_FP,index:arch_reg_idx_t'(n)};
   tick();transfer_count_i=0;#1;check(admission_count_o==1,"FP allocation");saved[n]=admission_o[0].instruction;tick();
  end
  completion_valid_i='1;completion_i='0;
  for(int c=0;c<RENAME_WIDTH;c++)begin
   completion_i[c].work=initial_work(saved[c]);completion_i[c].result_valid=1;
   completion_i[c].execution_done=1;completion_i[c].state_validation_complete=1;completion_i[c].effect_valid=1;
   completion_i[c].destination=saved[c].scalar_mapping.new_mapping;completion_i[c].result_value=64'hffffffff00000000+64'(c);
  end
  #1;check($countones(write_accept_o)==(RENAME_WIDTH<FP_PRF_WRITE_PORTS?RENAME_WIDTH:FP_PRF_WRITE_PORTS),"typed FP write capacity");
  begin
   logic[RENAME_WIDTH-1:0] accepted;
   accepted=write_accept_o;tick();
   for(int c=0;c<RENAME_WIDTH;c++)begin
    check(owners_o[1][saved[c].scalar_mapping.new_mapping.index].ready==accepted[c],"atomic readiness with FP storage");
    completion_valid_i[c]=!accepted[c];
   end
   #1;check($countones(write_accept_o)==RENAME_WIDTH-$countones(accepted),"retained FP write fairness");tick();completion_valid_i=0;
  end
  for(int c=0;c<RENAME_WIDTH;c++)begin
   reads[INT_PRF_READ_PORTS]='{valid:1'b1,physical:saved[c].scalar_mapping.new_mapping};#1;
   check(values[INT_PRF_READ_PORTS]==64'hffffffff00000000+64'(c),"accepted FP data storage");
  end
  // Duplicate accepted results contribute no data write or new progress.
  completion_valid_i='1;#1;check(write_accept_o==0 && completion_applied_o==0,"duplicate accepted result suppression");tick();completion_valid_i=0;
  // Wrong generation cannot update data or readiness.
  completion_i[0].work.parent.generation++;completion_valid_i=1;#1;
  check(completion_ready_o[0] && !write_accept_o[0] && !completion_applied_o[0],"stale write rejection");tick();completion_valid_i=0;
  $display("PASS WRITEBACK typed ports, bank arbitration, atomic data/readiness and stale suppression");$finish;
 end
endmodule
`default_nettype wire
