`default_nettype none
module tb_prf;
 import eisoc_config_pkg::*;import eisoc_types_pkg::*;import eisoc_isa_pkg::*;
 import eisoc_backend_pkg::*;import eisoc_rename_pkg::*;import eisoc_rob_pkg::*;import eisoc_prf_pkg::*;
 /* verilator lint_off UNUSEDSIGNAL */
 logic clk_i=0,rst_ni=0;
 logic[RENAME_WIDTH-1:0] write_accept_i;
 rob_completions_t write_i;
 prf_reads_t read_i;prf_values_t value_o;
 logic permitted_i,valid_o;logic[63:0] value;
 renamed_operand_t source_i;scalar_owners_t owners_i;
 eisoc_prf dut(.*);
 eisoc_operand_bypass bypass(.permitted_i,.source_i,.owners_i,.stored_i(source_i.physical.reg_class==REG_FP ? value_o[INT_PRF_READ_PORTS]:value_o[0]),.write_accept_i,.write_i,.valid_o,.value_o(value));
 task automatic tick();#5;clk_i=1;#5;clk_i=0;#1;endtask
 task automatic check(bit ok,string msg);assert(ok)else $fatal(1,"PRF-C %s",msg);endtask
 task automatic source(reg_class_e cls,int idx,generation_t generation=64'(1));
  source_i='{valid:1'b1,constant_zero:cls==REG_INT && idx==0,physical:'{reg_class:cls,index:phys_idx_t'(idx),generation:generation},ready:1'b1};
  read_i='0;read_i[cls==REG_FP?INT_PRF_READ_PORTS:0]='{valid:1'b1,physical:source_i.physical};#1;
 endtask
 initial begin
  write_accept_i=0;write_i='0;read_i='0;source_i='0;permitted_i=1;
  for(int b=0;b<2;b++)for(int p=0;p<SCALAR_CAPACITY;p++)owners_i[b][p]='{allocated:1'b1,generation:64'(1),producer_valid:1'b0,producer:'0,ready:1'b1};
  tick();rst_ni=1;
  for(int b=0;b<2;b++)for(int p=0;p<32;p++)begin source(b==0?REG_INT:REG_FP,p);check(valid_o && value==0,"initialized ready mappings");end
  write_accept_i=1;write_i[0].destination='{reg_class:REG_FP,index:phys_idx_t'(0),generation:64'(1)};write_i[0].result_value=64'hfedcba9876543210;tick();write_accept_i=0;
  source(REG_FP,0);check(valid_o && value==64'hfedcba9876543210,"FP P0 ordinary data");
  read_i[0]='{valid:1'b1,physical:source_i.physical};#1;check(value_o[0]==0,"FP data cannot use INT read port");
  source(REG_INT,0);check(valid_o && value==0,"independent INT zero");
  for(int c=0;c<RENAME_WIDTH;c++)begin write_i[c].destination='{reg_class:REG_INT,index:phys_idx_t'(c+1),generation:64'(1)};write_i[c].result_value=64'h8000000000000000+64'(c);end
  write_accept_i='1;tick();write_accept_i=0;
  for(int c=0;c<RENAME_WIDTH;c++)begin source(REG_INT,c+1);check(valid_o && value==64'h8000000000000000+64'(c),"distinct full-width row writes");end
  source(REG_INT,1);write_i[0].result_value=64'h1122334455667788;write_accept_i=1;#1;
  check(value==64'h1122334455667788,"accepted collision forwarding");
  write_i[0].destination.generation=64'(2);#1;check(value==64'h8000000000000000,"generation-mismatched forwarding rejected");
  write_i[0].destination.generation=64'(1);write_accept_i=0;#1;check(value==64'h8000000000000000,"unaccepted forwarding rejected");
  owners_i[0][1].ready=0;#1;check(!valid_o,"busy allocation cannot expose old bits");
  write_accept_i=1;#1;check(valid_o && value==64'h1122334455667788,"accepted write supplies busy source");
  owners_i[0][1].generation=64'(2);#1;check(!valid_o,"obsolete allocation blocked");
  write_accept_i=0;source(REG_INT,1,64'(2));#1;check(!valid_o,"reused busy allocation cannot consume obsolete row");
  write_i[0].destination.generation=64'(2);write_accept_i=1;#1;check(valid_o && value==64'h1122334455667788,"new allocation qualified value");
  tick();write_accept_i=0;owners_i[0][1].ready=1;#1;check(valid_o && value==64'h1122334455667788,"new allocation stored value");
  owners_i[0][1].generation=64'(2);permitted_i=0;#1;check(!valid_o,"killed request blocked");
  $display("PASS PRF storage and qualified bypass");$finish;
 end
endmodule
`default_nettype wire
