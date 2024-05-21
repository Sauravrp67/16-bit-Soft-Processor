`default_nettype none
/* verilator lint_off UNUSEDSIGNAL */
module tb_allocation_conservation
 import eisoc_config_pkg::*;
 import eisoc_types_pkg::*;
 import eisoc_frontend_pkg::*;
 import eisoc_fetch_pkg::*;
 import eisoc_rob_pkg::*;
(
 input logic clk_i,rst_ni,publish_i,
 input fetched_instr_t instruction_i,
 input ftq_release_count_t release_count_i,
 input ftq_release_batch_t release_i,
 input rob_banks_t banks_i,
 input int occupied_i,
 input int fetch_owners_i,decode_owners_i,staging_owners_i,rob_owners_i
);
 /* verilator lint_off UNUSEDSIGNAL */
 ftq_ref_t references[instr_id_t];
 bit live[instr_id_t];
 int published=0,terminal=0;
 /* verilator lint_on UNUSEDSIGNAL */
 // Testbench event scoreboard applies ordered contributions before checking post-edge RTL.
 /* verilator lint_off BLKSEQ */
 always @(posedge clk_i)begin
  if(!rst_ni)begin references.delete();live.delete();published=0;terminal=0;end
  else begin
   if(publish_i)begin
    assert(references.exists(instruction_i.instr_id)==0)else $fatal(1,"CONSERVATION duplicate publication");
    references[instruction_i.instr_id]=instruction_i.ftq_ref;live[instruction_i.instr_id]=1;published++;
   end
   for(int r=0;r<int'(release_count_i);r++)begin
    assert(live.exists(release_i[r].instr_id)!=0 && live[release_i[r].instr_id] &&
     references[release_i[r].instr_id]==release_i[r].ftq_ref)else $fatal(1,"CONSERVATION terminal identity");
    live[release_i[r].instr_id]=0;terminal++;
   end
   #1;
   begin
    int occupied,parents,retained;occupied=0;parents=0;retained=0;
    for(int b=0;b<ROB_BANKS;b++)for(int r=0;r<ROB_ROWS;r++)begin
     occupied+=int'(banks_i[b][r].occupied);parents+=int'(banks_i[b][r].live);
     retained+=int'(banks_i[b][r].occupied && !banks_i[b][r].live);
     if(banks_i[b][r].live)begin
      assert(banks_i[b][r].occupied && live.exists(banks_i[b][r].instruction.decoded.fetched.instr_id)!=0 &&
       live[banks_i[b][r].instruction.decoded.fetched.instr_id])else $fatal(1,"CONSERVATION live ROB ownership");
     end
    end
    assert(occupied==occupied_i && parents==rob_owners_i && occupied==parents+retained)
     else $fatal(1,"CONSERVATION retained ROB occupancy");
   end
   assert(published==terminal+fetch_owners_i+decode_owners_i+staging_owners_i+rob_owners_i)
    else $fatal(1,"CONSERVATION published instruction owners");
  end
 end
 /* verilator lint_on BLKSEQ */
 final begin
  assert(published==terminal)else $fatal(1,"CONSERVATION undrained published owners");
  $display("PASS end-to-end publication conservation published=%0d terminal=%0d",published,terminal);
 end
endmodule
bind tb_core_allocation tb_allocation_conservation u_conservation(
 .banks_i(banks_o),.occupied_i(int'(occupancy_o)),
 .clk_i(clk_i),.rst_ni(rst_ni),.publish_i(dut.u_frontend.u_fetch.candidate_ready),
 .instruction_i(dut.u_frontend.u_fetch.published),
 .release_count_i(dut.u_frontend.u_fetch.releases_count),.release_i(dut.u_frontend.u_fetch.releases),
 .fetch_owners_i(int'(dut.u_frontend.u_fetch.unused_occupancy)),
 .decode_owners_i(int'(dut.u_frontend.u_decode.u_buffer.count_q)),
 .staging_owners_i(int'(staging_count_o)),.rob_owners_i(int'(live_count_o))
);
`default_nettype wire
