`default_nettype none
module eisoc_operand_bypass
    import eisoc_config_pkg::*;
    import eisoc_types_pkg::*;
    import eisoc_isa_pkg::*;
    import eisoc_backend_pkg::*;
    import eisoc_rename_pkg::*;
    import eisoc_rob_pkg::*;
(
    input logic permitted_i,
    input renamed_operand_t source_i,
    input scalar_owners_t owners_i,
    input logic[63:0] stored_i,
    input logic[RENAME_WIDTH-1:0] write_accept_i,
    input rob_completions_t write_i,
    output logic valid_o,
    output logic[63:0] value_o
);
    always_comb begin
        valid_o=0;value_o='0;
        if(permitted_i && source_i.valid)begin
            if(source_i.constant_zero && source_i.physical.reg_class==REG_INT)begin valid_o=1;value_o=0;end
            else if(legal_scalar(source_i.physical))begin
                if(owners_i[scalar_bank(source_i.physical.reg_class)][source_i.physical.index].allocated &&
                   owners_i[scalar_bank(source_i.physical.reg_class)][source_i.physical.index].generation==source_i.physical.generation)begin
                    if(owners_i[scalar_bank(source_i.physical.reg_class)][source_i.physical.index].ready)begin valid_o=1;value_o=stored_i;end
                    for(int w=0;w<RENAME_WIDTH;w++)if(write_accept_i[w] && write_i[w].destination==source_i.physical)begin
                        valid_o=1;value_o=write_i[w].result_value;
                    end
                end
            end
        end
    end
    /* verilator lint_off UNUSEDSIGNAL */
    logic unused_payload;
    assign unused_payload=^{source_i,owners_i,write_i};
    /* verilator lint_on UNUSEDSIGNAL */
endmodule
`default_nettype wire
