`default_nettype none
module tb_backend_corrections;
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
    /* verilator lint_on UNUSEDSIGNAL */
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
  if($value$plusargs("WAVE=%s",wave))begin $dumpfile(wave);$dumpvars(0,tb_backend_corrections);end
 end
 initial begin
  selected_case=0;decode_word=0;compressed_word=0;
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

  if(selected_case==0 || selected_case==1)begin
   for(int dep=0;dep<13;dep++)begin
    decoded_instr_t d;
    d='0;d.disposition=DISP_EXEC;d.exec_class=EXEC_INT;d.opcode=OP_ADD;
    case(dep)
     0:d.state_dependencies.fs=1;1:d.state_dependencies.vs=1;2:d.state_dependencies.frm=1;
     3:d.state_dependencies.fflags=1;4:d.state_dependencies.vxrm=1;5:d.state_dependencies.vxsat=1;
     6:d.state_dependencies.vtype=1;7:d.state_dependencies.vl=1;8:d.state_dependencies.vstart=1;
     9:d.state_dependencies.vector_group=1;10:d.state_dependencies.csr_permissions=1;
     11:d.state_dependencies.ordered_csr=1;12:d.state_dependencies.privilege=1;
     default:begin end
    endcase
    check(obligations(d).validation==!(dep inside {3,4,5,11}),"state dependency classification");
   end
   // Decode real scalar and compressed FP memory encodings, not synthetic class tags.
   for(int n=0;n<8;n++)begin
    case(n)
     0:decode_word=32'h00012287; // FLW f5,0(x2)
     1:decode_word=32'h00013287; // FLD f5,0(x2)
     2:decode_word=32'h00512027; // FSW f5,0(x2)
     3:decode_word=32'h00513027; // FSD f5,0(x2)
     default:begin
      case(n) 4:compressed_word=16'h2000;5:compressed_word=16'ha000;
       6:compressed_word=16'h2082;default:compressed_word=16'ha002;endcase
      #1;check(compressed && compressed_legal && !compressed_hint,"legal compressed FP memory");decode_word=canonical_word;
     end
    endcase
    #1;check(memory_decoded.matched && memory_decoded.instruction.state_dependencies.fs,"decoder FS dependency");
    transfer_i='0;transfer_i[0]=memory_decoded.instruction;transfer_i[0].fetched.instr_id=64'd100+64'(n);
    transfer_count_i=1;tick();transfer_count_i=0;#1;check(admission_count_o==1,"FP memory admission");
    saved[0]=admission_o[0].instruction;tick();#1;
    check(head_service_o.required.validation,"FP memory requires state validation");
    completion_i='0;completion_i[0].work=initial_work(saved[0]);completion_i[0].execution_done=1;
    completion_i[0].memory_complete=1;completion_i[0].ordered_complete=1;
    completion_i[0].result_valid=saved[0].scalar_mapping.valid;completion_i[0].destination=saved[0].scalar_mapping.new_mapping;
    completion_valid_i=1;tick();completion_valid_i=0;#1;
    check(retire_offer_o==0,"FP memory cannot retire before validation");
    if(saved[0].decoded.mem_ctrl.store)check(!authorization_valid_o,"FP store legality precedes authorization");
    completion_i='0;completion_i[0].work=initial_work(saved[0]);completion_i[0].state_validation_complete=1;
    completion_valid_i=1;tick();completion_valid_i=0;#1;
    if(saved[0].decoded.mem_ctrl.store)begin
     check(authorization_valid_o,"validated FP store authorization");authorization_ready_i=1;tick();authorization_ready_i=0;
     completion_i[0].memory_complete=1;completion_i[0].ordered_complete=1;completion_valid_i=1;tick();completion_valid_i=0;#1;
    end
    check(retire_offer_o==1,"validated FP memory eligible");retire_accept_i=1;tick();retire_accept_i=0;
   end
   transfer_i='0;transfer_i[0]=memory_decoded.instruction;transfer_i[0].fetched.instr_id=120;transfer_count_i=1;
   tick();transfer_count_i=0;#1;saved[0]=admission_o[0].instruction;tick();
   completion_i='0;completion_i[0].work=initial_work(saved[0]);completion_i[0].fault='{recorded:1'b1,selection_complete:1'b1,state_complete:1'b1,cause:64'd2,trap_value:64'h55,trap_value_valid:1'b1};
   completion_valid_i=1;tick();completion_valid_i=0;#1;
   check(fault_valid_o && retire_offer_o==0 && !authorization_valid_o,"FP legality fault is precise");clear_all();
   $display("PASS correction FP memory validation");
  end
  if(selected_case==0 || selected_case==2)begin
   allocate(200,5,0);completion_i='0;completion_i[0].work=initial_work(saved[0]);
   completion_i[0].fault='{recorded:1'b1,selection_complete:1'b0,state_complete:1'b0,cause:64'd2,trap_value:64'habcd,trap_value_valid:1'b1};
   completion_valid_i=1;tick();completion_valid_i=0;#1;check(!fault_valid_o,"recorded fault not selected");
   completion_i[0].fault.selection_complete=1;completion_valid_i=1;tick();completion_valid_i=0;#1;
   check(!fault_valid_o && retire_offer_o==0,"selected fault waits for state");
   completion_i[0].fault.state_complete=1;completion_i[1]=completion_i[0];completion_i[1].execution_done=1;
   completion_valid_i=RENAME_WIDTH'(3);#1;
   check($countones(completion_applied_o)==1,"fault state bank contention accepts one report");
   if(completion_ready_o[0])begin tick();completion_valid_i[0]=0;end
   else begin tick();completion_valid_i[1]=0;end
   #1;check(fault_valid_o,"late fault state completion establishes trap eligibility");
   tick();completion_valid_i=0;
   completion_i[0].fault.cause=64'd7;completion_i[0].fault.trap_value=64'hbad;completion_i[0].fault.state_complete=0;
   completion_valid_i=1;tick();completion_valid_i=0;#1;
   check(head_service_o.fault.cause==2 && head_service_o.fault.trap_value==64'habcd && head_service_o.fault.state_complete,"selected fault evidence immutable");clear_all();
   allocate(220,5,0);completion_i='0;completion_i[0].work=initial_work(saved[0]);completion_i[0].fault.recorded=1;
   completion_valid_i=1;tick();completion_valid_i=0;recover(220,1);drain_recovery();check(!fault_valid_o,"killed incomplete fault never traps");
   completion_valid_i=1;tick();completion_valid_i=0;check(!fault_valid_o,"late killed fault update rejected");
   $display("PASS correction independent fault progression");
  end
  if(selected_case==0 || selected_case==3)begin
   allocate(300,1,0,1);allocate(310,2,1,1);
   send_branch(1);
   // Duplicate while the original is retained but not yet forwarded.
   branch_valid_i=1;#1;check(branch_ready_o,"pending duplicate drains");tick();branch_valid_i=0;
   verdict(1,0,0);tick();check(!checkpoints_o[saved[1].checkpoint.index].valid,"correct checkpoint released once");
   duplicate(1);check(!checkpoints_o[saved[1].checkpoint.index].valid,"duplicate cannot reacquire checkpoint");
   send_branch(0);verdict(0,1,0);duplicate(0);
   check(checkpoints_o[saved[0].checkpoint.index].valid,"duplicate restart retains original checkpoint");clear_all();
   allocate(320,1,0,1);send_branch(0,1);
   // Ordinary completion chooses final evidence on the same edge as branch fault.
   completion_i='0;completion_i[0].work=initial_work(saved[0]);
   completion_i[0].fault='{recorded:1'b1,selection_complete:1'b1,state_complete:1'b0,cause:64'd2,trap_value:64'h77,trap_value_valid:1'b1};
   completion_valid_i=1;verdict(0,0,1);completion_valid_i=0;
   check(head_service_o.fault.recorded && head_service_o.fault.selection_complete && head_service_o.fault.cause==2,"branch and completion fault merge");
   duplicate(0);
   completion_i[0].fault.state_complete=1;completion_valid_i=1;tick();completion_valid_i=0;#1;
   check(fault_valid_o,"faulting branch accepts late state completion");clear_all();
   // EX-IF01: ordinary resolution must not escape when matching fault wins.
   allocate(340,1,0,1);send_branch(0);
   completion_i='0;completion_i[0].work=initial_work(saved[0]);
   completion_i[0].fault='{recorded:1'b1,selection_complete:1'b1,state_complete:1'b0,
    cause:64'd2,trap_value:64'h99,trap_value_valid:1'b1};
   completion_valid_i=1;frontend_resolution_ready_i=1;#1;
   check(!frontend_resolution_valid_o,"accepted fault suppresses ordinary predictor resolution");
   tick();completion_valid_i=0;frontend_resolution_ready_i=0;
   check(!frontend_resolution_valid_o && checkpoints_o[saved[0].checkpoint.index].valid,
    "faulted ordinary branch cannot release checkpoint through success");
   duplicate(0);
   completion_i[0].fault.state_complete=1;completion_valid_i=1;tick();completion_valid_i=0;#1;
   check(fault_valid_o,"suppressed ordinary branch retains independent fault-state progress");clear_all();
   $display("PASS correction duplicate branch resolution");
  end
  check(occupancy_o==0 && rat_o==rrat_o,"correction final drain");
  $display("PASS BACKEND corrections");$finish;
 end
endmodule
`default_nettype wire
