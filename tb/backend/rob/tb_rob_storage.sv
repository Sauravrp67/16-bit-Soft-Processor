`default_nettype none
module tb_rob_storage;
 import eisoc_config_pkg::*;import eisoc_types_pkg::*;import eisoc_isa_pkg::*;import eisoc_frontend_pkg::*;
 import eisoc_decode_pkg::*;import eisoc_backend_pkg::*;import eisoc_rename_pkg::*;import eisoc_rob_pkg::*;
 import eisoc_dispatch_pkg::*;import eisoc_fetch_pkg::*;import eisoc_frontend_integration_pkg::*;
 /* verilator lint_off UNUSEDSIGNAL */
 logic clk=0,rst=0,hold=0,fire=0,reclaim=0;
 proposed_parents_t parents;logic[RENAME_WIDTH-1:0] valid;logic exhausted;
 rename_count_t alloc;renamed_bundle_t instructions;retire_count_t retire;
 logic[ROB_BANKS-1:0][ROB_ROWS-1:0] writes;
 rob_banks_t updates,banks;rob_head_bundle_t heads;rob_idx_t head,tail;rob_count_t count,live;
 recovery_t scope;backend_release_count_t cancels;backend_release_batch_t releases;
 decode_out_count_t enqueue,capacity;decoded_bundle_t input_bundle,offered;rename_count_t offers,dequeue;
 staging_count_t staging_count;staging_records_t staging_records;backend_release_count_t staging_cancels;backend_release_batch_t staging_releases;
 int ident=1;
 /* verilator lint_on UNUSEDSIGNAL */
 eisoc_rob dut(clk,rst,hold,parents,valid,exhausted,alloc,instructions,retire,writes,updates,fire,scope,reclaim,cancels,releases,banks,heads,head,tail,count,live);
 eisoc_dispatch_buffer fifo(clk,rst,hold,enqueue,input_bundle,capacity,offers,offered,dequeue,fire,scope,staging_cancels,staging_releases,staging_count,staging_records);
 task automatic tick();#5;clk=1;#5;clk=0;#1;endtask
 task automatic check(bit p,string message);assert(p)else $fatal(1,"ROB-A %s",message);endtask
 initial begin : waveform
  string wave;
  if($value$plusargs("WAVE=%s",wave))begin $dumpfile(wave);$dumpvars(0,tb_rob_storage);end
 end
 initial begin
  alloc=0;retire=0;writes='0;scope='0;enqueue=0;dequeue=0;input_bundle='0;instructions='0;
  for(int b=0;b<ROB_BANKS;b++)for(int r=0;r<ROB_ROWS;r++)updates[b][r]='0;
  tick();rst=1;#1;check(count==0 && head==tail,"empty pointers");
  for(int round=0;round<3;round++)begin
   for(int k=0;k<ROB_ENTRIES/RENAME_WIDTH;k++)begin
    for(int l=0;l<RENAME_WIDTH;l++)begin
     check(valid[l],"proposal available");check(int'(parents[l].index)==(int'(tail)+l)%ROB_ENTRIES,"compact proposal");
     check(parents[l].generation==(64'(round)+1),"retained slot generation");
     instructions[l]='0;instructions[l].parent=parents[l];instructions[l].decoded.disposition=DISP_HINT;
     instructions[l].decoded.fetched.instr_id=64'(ident);ident+=7;
    end
    alloc=rename_count_t'(RENAME_WIDTH);tick();alloc=0;#1;
   end
   check(int'(count)==ROB_ENTRIES && head==tail && valid==0,"full distinguishes equal pointers");
   retire=retire_count_t'(COMMIT_WIDTH);#1;check(valid==0,"retired slots unavailable on same edge");tick();retire=0;#1;
   check(valid!=0,"retired slots available next cycle");
   for(int k=COMMIT_WIDTH;k<ROB_ENTRIES;k+=COMMIT_WIDTH)begin retire=retire_count_t'(COMMIT_WIDTH);tick();end
   retire=0;#1;check(count==0 && live==0,"drain");
  end
  // Unaligned occupancy then a full-width allocation crosses a row.
  instructions[0]='0;instructions[0].parent=parents[0];instructions[0].decoded.disposition=DISP_HINT;
  instructions[0].decoded.fetched.instr_id=1000;alloc=1;tick();alloc=0;#1;
  for(int l=0;l<RENAME_WIDTH;l++)begin instructions[l]='0;instructions[l].parent=parents[l];instructions[l].decoded.disposition=DISP_HINT;instructions[l].decoded.fetched.instr_id=(64'd1001+64'(l));end
  alloc=rename_count_t'(RENAME_WIDTH);tick();alloc=0;#1;
  scope.scope=REC_ARCHITECTURAL;scope.boundary_valid=1;scope.boundary=1000;fire=1;#1;
  check(int'(cancels)==RENAME_WIDTH,"newly killed cancellation batch");check(releases[0].instr_id==1001,"cancellation identity");
  tick();fire=0;hold=1;#1;check(int'(count)==RENAME_WIDTH+1 && live==1,"retained killed storage");
  updates=banks;for(int b=0;b<ROB_BANKS;b++)for(int r=0;r<ROB_ROWS;r++)if(banks[b][r].occupied && !banks[b][r].live)begin
   check(banks[b][r].ftq_release_consumed,"terminal FTQ release");updates[b][r].mapping_undo_consumed=1;updates[b][r].cleanup_consumed=1;writes[b][r]=1;
  end
  tick();writes='0;reclaim=1;tick();reclaim=0;hold=0;#1;check(count==1 && tail==1,"reclaimed compact suffix");
  // Staging consumes only actual transfers; no flow-through.
  enqueue=decode_out_count_t'(RENAME_WIDTH);for(int l=0;l<RENAME_WIDTH;l++)input_bundle[l].fetched.instr_id=(64'd2000+64'(l));
  #1;check(offers==0,"no flow through");tick();enqueue=0;#1;check(int'(staging_count)==RENAME_WIDTH && offered[0].fetched.instr_id==2000,"actual prefix enqueued");
  dequeue=1;enqueue=1;input_bundle[0].fetched.instr_id=3000;tick();dequeue=0;enqueue=0;#1;
  check(int'(staging_count)==RENAME_WIDTH && staging_records[RENAME_WIDTH-1].fetched.instr_id==3000,"simultaneous compact enqueue dequeue");
  scope.scope=REC_FRONTEND_ONLY;fire=1;#1;check(staging_cancels==0,"frontend correction preserves staging");tick();fire=0;
  scope.scope=REC_ARCHITECTURAL;scope.boundary=2500;fire=1;#1;check(staging_cancels==1 && staging_releases[0].instr_id==3000,"staging suffix cancellation");tick();fire=0;
  check(int'(staging_count)==RENAME_WIDTH-1,"staging survivors");
  #1;check(!exhausted && heads[0].instruction.decoded.fetched.instr_id==1000 && capacity!=0,"status");
  $display("PASS ROB-A storage and staging");$finish;
 end
endmodule
`default_nettype wire
