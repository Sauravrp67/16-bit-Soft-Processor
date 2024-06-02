`default_nettype none
// Ports were atomically assigned at issue. There is no second read arbiter.
module eisoc_register_read
    import eisoc_config_pkg::*;
    import eisoc_types_pkg::*;
    import eisoc_backend_pkg::*;
    import eisoc_rename_pkg::*;
    import eisoc_rob_pkg::*;
    import eisoc_issue_pkg::*;
    import eisoc_prf_pkg::*;
(
    input logic[INPUT_RECORDS-1:0] request_i,
    input execution_inputs_t records_i,
    input scalar_owners_t owners_i,
    input logic[RENAME_WIDTH-1:0] write_accept_i,
    input rob_completions_t write_i,
    output prf_reads_t read_o,
    input prf_values_t read_value_i,
    output logic[INPUT_RECORDS-1:0][2:0] valid_o,
    output logic[INPUT_RECORDS-1:0][2:0][63:0] value_o
);
    always_comb begin
        read_o='0;
        for(int d=0;d<INPUT_RECORDS;d++)for(int s=0;s<3;s++)
            if(request_i[d] && records_i[d].instruction.scalar_src[s].valid && !records_i[d].instruction.scalar_src[s].constant_zero)
                read_o[records_i[d].read_port[s]]='{valid:1'b1,physical:records_i[d].instruction.scalar_src[s].physical};
    end
    for(genvar d=0;d<INPUT_RECORDS;d++)begin:g_destination
        for(genvar s=0;s<3;s++)begin:g_source
            eisoc_operand_bypass u_bypass(.permitted_i(request_i[d]),.source_i(records_i[d].instruction.scalar_src[s]),
                .owners_i,.stored_i(read_value_i[records_i[d].read_port[s]]),.write_accept_i,.write_i,
                .valid_o(valid_o[d][s]),.value_o(value_o[d][s]));
        end
    end
    /* verilator lint_off UNUSEDSIGNAL */
    logic unused_payload;
    assign unused_payload=^records_i;
    /* verilator lint_on UNUSEDSIGNAL */
endmodule
`default_nettype wire
