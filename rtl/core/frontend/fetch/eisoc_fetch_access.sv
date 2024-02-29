`default_nettype none
module eisoc_fetch_access
    (input eisoc_types_pkg::pc_t requested_pc_i,
     input eisoc_fetch_pkg::fetch_parcel_mask_t executable_i,
     output eisoc_fetch_pkg::fetch_parcel_mask_t applicable_o,
     output eisoc_fetch_pkg::fetch_parcel_mask_t permitted_o,
     output eisoc_fetch_pkg::fetch_parcel_mask_t fault_o,
     output logic address_valid_o,
     output logic misaligned_o);
    import eisoc_config_pkg::*;
    import eisoc_types_pkg::*;
    import eisoc_fetch_pkg::*;
    logic denied;
    pc_t parcel_pc;
    always_comb begin
        applicable_o = '0;
        permitted_o = '0;
        fault_o = '0;
        misaligned_o = requested_pc_i[0];
        address_valid_o = !(|requested_pc_i[63 : PADDR_WIDTH]) && !misaligned_o;
        denied = 0;
        parcel_pc = '0;
        for (int i = 0; i < FETCH_PARCELS; i++) begin
            parcel_pc = block_base(requested_pc_i) + pc_t'(2 * i);
            if (i >= int'((requested_pc_i & (pc_t'(FETCH_BYTES) - 64'd1)) >> 1)) begin
                applicable_o[i] = 1;
                if (!denied) begin
                    if (!address_valid_o || (parcel_pc >= (64'd1 << PADDR_WIDTH)) ||
                        !executable_i[i]) begin
                        fault_o[i] = 1;
                        denied = 1;
                    end else
                        permitted_o[i] = 1;
                end
            end
        end
    end
endmodule
`default_nettype wire
