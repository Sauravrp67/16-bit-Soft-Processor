`default_nettype none
// Data only. Allocation, generation and readiness remain in rename.
module eisoc_prf
    import eisoc_config_pkg::*;
    import eisoc_types_pkg::*;
    import eisoc_isa_pkg::*;
    import eisoc_backend_pkg::*;
    import eisoc_rob_pkg::*;
    import eisoc_prf_pkg::*;
(
    input logic clk_i,rst_ni,
    input logic[RENAME_WIDTH-1:0] write_accept_i,
    input rob_completions_t write_i,
    input prf_reads_t read_i,
    output prf_values_t value_o
);
    logic[63:0] integer_q[INT_PRF_ENTRIES];
    logic[63:0] floating_q[FP_PRF_ENTRIES];
    logic[INT_PRF_WRITE_PORTS-1:0] int_write_valid;
    logic[FP_PRF_WRITE_PORTS-1:0] fp_write_valid;
    phys_idx_t[INT_PRF_WRITE_PORTS-1:0] int_write_address;
    phys_idx_t[FP_PRF_WRITE_PORTS-1:0] fp_write_address;
    logic[INT_PRF_WRITE_PORTS-1:0][63:0] int_write_data;
    logic[FP_PRF_WRITE_PORTS-1:0][63:0] fp_write_data;
    int int_writes,fp_writes;
    // Routing only: the backend already made the single authoritative acceptance decision.
    always_comb begin
        int_write_valid='0;fp_write_valid='0;int_write_address='0;fp_write_address='0;
        int_write_data='0;fp_write_data='0;int_writes=0;fp_writes=0;
        for(int c=0;c<RENAME_WIDTH;c++)if(write_accept_i[c])begin
            if(write_i[c].destination.reg_class==REG_INT)begin
                if(int_writes<INT_PRF_WRITE_PORTS)begin
                    int_write_valid[int_writes]=1;int_write_address[int_writes]=write_i[c].destination.index;
                    int_write_data[int_writes]=write_i[c].result_value;
                end
                int_writes++;
            end
            if(write_i[c].destination.reg_class==REG_FP)begin
                if(fp_writes<FP_PRF_WRITE_PORTS)begin
                    fp_write_valid[fp_writes]=1;fp_write_address[fp_writes]=write_i[c].destination.index;
                    fp_write_data[fp_writes]=write_i[c].result_value;
                end
                fp_writes++;
            end
        end
    end
    always_comb begin
        value_o='0;
        for(int p=0;p<SCALAR_READ_PORTS;p++)begin
            if(read_i[p].valid)begin
                if(p<INT_PRF_READ_PORTS && read_i[p].physical.reg_class==REG_INT && int'(read_i[p].physical.index)<INT_PRF_ENTRIES && read_i[p].physical.index!=0)
                    value_o[p]=integer_q[read_i[p].physical.index];
                if(p>=INT_PRF_READ_PORTS && read_i[p].physical.reg_class==REG_FP && int'(read_i[p].physical.index)<FP_PRF_ENTRIES)
                    value_o[p]=floating_q[read_i[p].physical.index];
            end
        end
    end
    // Generated row registers avoid simulator-dependent reset-loop unrolling limits.
    for(genvar row=0;row<INT_PRF_ENTRIES;row++)begin:g_integer_row
        always_ff @(posedge clk_i)begin
            if(!rst_ni)integer_q[row]<='0;
            else if(row!=0)for(int w=0;w<INT_PRF_WRITE_PORTS;w++)
                if(int_write_valid[w] && int_write_address[w]==phys_idx_t'(row))
                    integer_q[row]<=int_write_data[w];
        end
    end
    for(genvar row=0;row<FP_PRF_ENTRIES;row++)begin:g_floating_row
        always_ff @(posedge clk_i)begin
            if(!rst_ni)floating_q[row]<='0;
            else for(int w=0;w<FP_PRF_WRITE_PORTS;w++)
                if(fp_write_valid[w] && fp_write_address[w]==phys_idx_t'(row))
                    floating_q[row]<=fp_write_data[w];
        end
    end
    always_ff @(posedge clk_i)begin
        if(rst_ni)begin
            // synthesis translate_off
            assert(int_writes<=INT_PRF_WRITE_PORTS && fp_writes<=FP_PRF_WRITE_PORTS)else $fatal(1,"PRF typed write capacity exceeded");
            for(int w=0;w<RENAME_WIDTH;w++)if(write_accept_i[w])begin
                assert(legal_scalar(write_i[w].destination))else $fatal(1,"PRF illegal accepted destination");
                for(int v=0;v<w;v++)if(write_accept_i[v])
                    assert(write_i[v].destination.reg_class!=write_i[w].destination.reg_class || write_i[v].destination.index!=write_i[w].destination.index)
                        else $fatal(1,"PRF conflicting row writes");
            end
            // synthesis translate_on
        end
    end
    // Read qualification uses generation in the caller; unused payload bits are intentional here.
    /* verilator lint_off UNUSEDSIGNAL */
    logic unused_payload;
    assign unused_payload=^{write_i,read_i};
    /* verilator lint_on UNUSEDSIGNAL */
endmodule
`default_nettype wire
