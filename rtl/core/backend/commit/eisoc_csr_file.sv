`default_nettype none

module eisoc_csr_file
    import eisoc_config_pkg::*;
    import eisoc_types_pkg::*;
    import eisoc_decode_pkg::*;
    import eisoc_execution_pkg::*;
(
    input logic clk_i,
    input logic rst_ni,

    input csr_ctrl_t request_i,
    input xlen_t source_i,
    input xlen_t time_i,
    input logic external_pending_i,
    input logic timer_pending_i,
    output prepared_csr_t prepared_o,
    output logic illegal_o,

    input logic [COMMIT_WIDTH-1:0] retirement_i,
    input retirement_effects_t effects_i,
    input logic trap_publish_i,
    input architectural_event_t trap_i,

    output xlen_t mstatus_o,
    output xlen_t mie_o,
    output xlen_t mip_o,
    output xlen_t mtvec_o,
    output xlen_t mepc_o,
    output logic [2:0] frm_o,
    output logic [4:0] fflags_o,
    output xlen_t cycle_o,
    output xlen_t instret_o,
    output logic [PMP_ENTRIES-1:0][7:0] pmpcfg_o,
    output logic [PMP_ENTRIES-1:0][PADDR_WIDTH-3:0] pmpaddr_o
);
    typedef struct packed {
        xlen_t status;
        xlen_t interrupt_enable;
        xlen_t vector_base;
        xlen_t scratch;
        xlen_t exception_pc;
        xlen_t cause;
        xlen_t trap_value;
        xlen_t cycle_count;
        xlen_t instruction_count;
        logic [2:0] inhibit;
        logic [2:0] rounding;
        logic [4:0] flags;
        logic [PMP_ENTRIES-1:0][7:0] protection_config;
        logic [PMP_ENTRIES-1:0][PADDR_WIDTH-3:0] protection_address;
    } csr_state_t;

    csr_state_t state_q, state_d;
    xlen_t old_value, candidate, mask, normalized;
    logic exists, writable, fp_address;
    integer address_index;

    function automatic xlen_t status_warl(xlen_t value);
        xlen_t result;
        result = (value & 64'h6688) | 64'h1800;
        result[63] = result[14:13] == 2'b11 || result[10:9] == 2'b11;
        return result;
    endfunction

    function automatic logic cause_legal(xlen_t value);
        return value inside {64'd0, 64'd1, 64'd2, 64'd3, 64'd4, 64'd5,
            64'd6, 64'd7, 64'd11, 64'h8000_0000_0000_0007, 64'h8000_0000_0000_000b};
    endfunction

    function automatic logic [7:0] config_warl(logic [7:0] value);
        logic [7:0] result;
        result = value & 8'h9f;
        if (!result[0]) result[1] = 1'b0;
        return result;
    endfunction

    assign mstatus_o = state_q.status;
    assign mie_o = state_q.interrupt_enable;
    assign mip_o = {52'b0, external_pending_i, 3'b0, timer_pending_i, 7'b0};
    assign mtvec_o = state_q.vector_base;
    assign mepc_o = state_q.exception_pc;
    assign frm_o = state_q.rounding;
    assign fflags_o = state_q.flags;
    assign cycle_o = state_q.cycle_count;
    assign instret_o = state_q.instruction_count;
    assign pmpcfg_o = state_q.protection_config;
    assign pmpaddr_o = state_q.protection_address;

    // The accepted head-service record owns the sample; this port is combinational.
    always_comb begin
        old_value = '0;
        mask = '0;
        exists = 1'b1;
        writable = request_i.address[11:10] != 2'b11;
        fp_address = request_i.address inside {12'h001, 12'h002, 12'h003};
        address_index = int'(request_i.address) - 'h3b0;

        case (request_i.address)
            12'h001: begin old_value = {59'b0, state_q.flags}; mask = 64'h1f; end
            12'h002: begin old_value = {61'b0, state_q.rounding}; mask = 64'h7; end
            12'h003: begin old_value = {56'b0, state_q.rounding, state_q.flags}; mask = 64'hff; end
            12'h300: begin old_value = state_q.status; mask = 64'h6688; end
            12'h301: old_value = 64'h8000_0000_0020_112d;
            12'h304: begin old_value = state_q.interrupt_enable; mask = 64'h880; end
            12'h305: begin old_value = state_q.vector_base; mask = '1; end
            12'h320: begin old_value = {61'b0, state_q.inhibit}; mask = 64'h5; end
            12'h340: begin old_value = state_q.scratch; mask = '1; end
            12'h341: begin old_value = state_q.exception_pc; mask = 64'hffff_ffff_ffff_fffe; end
            12'h342: begin old_value = state_q.cause; mask = '1; end
            12'h343: begin old_value = state_q.trap_value; mask = '1; end
            12'h344: old_value = mip_o;
            12'hb00, 12'hc00: begin old_value = state_q.cycle_count; mask = '1; end
            12'hb02, 12'hc02: begin old_value = state_q.instruction_count; mask = '1; end
            12'hc01: old_value = time_i;
            12'hf11, 12'hf12, 12'hf13, 12'hf15: old_value = '0;
            12'hf14: old_value = XLEN'(HART_ID);
            12'h3a0, 12'h3a2: begin
                for (int byte_index = 0; byte_index < 8; byte_index++) begin
                    for (int entry_index = 0; entry_index < PMP_ENTRIES; entry_index++) begin
                        if (entry_index == byte_index + (request_i.address == 12'h3a2 ? 8 : 0)) begin
                            old_value[byte_index*8 +: 8] = state_q.protection_config[entry_index];
                            mask[byte_index*8 +: 8] = state_q.protection_config[entry_index][7] ? 8'h00 : 8'h9f;
                        end
                    end
                end
            end
            default: begin
                if (address_index >= 0 && address_index < PMP_ENTRIES) begin
                    old_value = XLEN'(state_q.protection_address[address_index]);
                    mask = XLEN'({(PADDR_WIDTH-2){1'b1}});
                    if (state_q.protection_config[address_index][7]) mask = '0;
                    for (int next_entry = 1; next_entry < PMP_ENTRIES; next_entry++) begin
                        if (address_index == next_entry - 1
                            && state_q.protection_config[next_entry][7]
                            && state_q.protection_config[next_entry][4:3] == 2'b01) mask = '0;
                    end
                end else if ((request_i.address >= 12'hb03 && request_i.address <= 12'hb1f)
                    || (request_i.address >= 12'h323 && request_i.address <= 12'h33f)) begin
                    old_value = '0;
                end else exists = 1'b0;
            end
        endcase

        // Read-only aliases have no writable fields, including legal read-only forms.
        if (!writable) mask = '0;

        case (request_i.operation)
            2'b01: candidate = source_i;
            2'b10: candidate = old_value | source_i;
            2'b11: candidate = old_value & ~source_i;
            default: candidate = old_value;
        endcase
        normalized = (old_value & ~mask) | (candidate & mask);
        if (request_i.address == 12'h300) normalized = status_warl(normalized);
        if (request_i.address == 12'h305)
            normalized[1:0] = MTVEC_VECTORED_EN != 0 && candidate[1:0] == 2'b01 ? 2'b01 : 2'b00;
        if (request_i.address == 12'h342 && !cause_legal(normalized)) normalized = '0;
        if (request_i.address inside {12'h3a0, 12'h3a2}) begin
            for (int byte_index = 0; byte_index < 8; byte_index++)
                normalized[byte_index*8 +: 8] = config_warl(normalized[byte_index*8 +: 8]);
        end

        illegal_o = request_i.valid && (!exists || (request_i.write_intent && !writable)
            || (fp_address && state_q.status[14:13] == 0));
        prepared_o = '0;
        prepared_o.valid = request_i.valid && !illegal_o;
        prepared_o.address = request_i.address;
        prepared_o.operation = request_i.operation;
        prepared_o.read_intent = request_i.read_intent;
        prepared_o.write_intent = request_i.write_intent;
        prepared_o.sampled_old = request_i.read_intent ? old_value : '0;
        prepared_o.source = source_i;
        prepared_o.writable_mask = mask;
        prepared_o.prepared_value = normalized;
        prepared_o.permission_ok = !illegal_o;
        prepared_o.warl_applied = 1'b1;
    end

    always_comb begin
        state_d = state_q;
        if (!state_q.inhibit[0]) state_d.cycle_count = state_q.cycle_count + 64'd1;
        for (int lane = 0; lane < COMMIT_WIDTH; lane++) begin
            if (retirement_i[lane]) begin
                if (!state_q.inhibit[2]) state_d.instruction_count = state_d.instruction_count + 64'd1;
                if (effects_i[lane].present[EFFECT_FLAGS]) state_d.flags |= effects_i[lane].fflags;
                if (effects_i[lane].present[EFFECT_CSR] && effects_i[lane].csr.write_intent) begin
                    case (effects_i[lane].csr.address)
                        12'h001: state_d.flags = effects_i[lane].csr.prepared_value[4:0];
                        12'h002: state_d.rounding = effects_i[lane].csr.prepared_value[2:0];
                        12'h003: begin
                            state_d.flags = effects_i[lane].csr.prepared_value[4:0];
                            state_d.rounding = effects_i[lane].csr.prepared_value[7:5];
                        end
                        12'h300: state_d.status = effects_i[lane].csr.prepared_value;
                        12'h304: state_d.interrupt_enable = effects_i[lane].csr.prepared_value;
                        12'h305: state_d.vector_base = effects_i[lane].csr.prepared_value;
                        12'h320: state_d.inhibit = effects_i[lane].csr.prepared_value[2:0];
                        12'h340: state_d.scratch = effects_i[lane].csr.prepared_value;
                        12'h341: state_d.exception_pc = effects_i[lane].csr.prepared_value;
                        12'h342: state_d.cause = effects_i[lane].csr.prepared_value;
                        12'h343: state_d.trap_value = effects_i[lane].csr.prepared_value;
                        12'hb00: state_d.cycle_count = effects_i[lane].csr.prepared_value;
                        12'hb02: state_d.instruction_count = effects_i[lane].csr.prepared_value;
                        12'h3a0, 12'h3a2: begin
                            for (int index = 0; index < PMP_ENTRIES; index++) begin
                                if ((index < 8 && effects_i[lane].csr.address == 12'h3a0)
                                    || (index >= 8 && effects_i[lane].csr.address == 12'h3a2))
                                    state_d.protection_config[index] = effects_i[lane].csr.prepared_value[(index%8)*8 +: 8];
                            end
                        end
                        default: begin
                            for (int index = 0; index < PMP_ENTRIES; index++) begin
                                if (effects_i[lane].csr.address == 12'h3b0 + 12'(index))
                                    state_d.protection_address[index] = effects_i[lane].csr.prepared_value[PADDR_WIDTH-3:0];
                            end
                        end
                    endcase
                end
                if (effects_i[lane].present[EFFECT_FS_DIRTY] && effects_i[lane].fs_dirty)
                    state_d.status[14:13] = 2'b11;
                if (effects_i[lane].present[EFFECT_VS_DIRTY] && effects_i[lane].vs_dirty)
                    state_d.status[10:9] = 2'b11;
                if (effects_i[lane].present[EFFECT_SYSTEM])
                    state_d.status = (state_d.status & ~effects_i[lane].system_effect.status_mask)
                        | (effects_i[lane].system_effect.status_value & effects_i[lane].system_effect.status_mask);
            end
        end
        if (trap_publish_i) begin
            state_d.exception_pc = trap_i.mepc & 64'hffff_ffff_ffff_fffe;
            state_d.cause = trap_i.cause;
            state_d.trap_value = trap_i.trap_value_valid ? trap_i.trap_value : '0;
            state_d.status = (state_d.status & ~trap_i.status_mask)
                | (trap_i.status_value & trap_i.status_mask);
        end
        state_d.status = status_warl(state_d.status);
    end

    always_ff @(posedge clk_i) begin
        if (!rst_ni) begin
            state_q <= '0;
            state_q.status <= 64'h1800;
            state_q.vector_base <= XLEN'(RESET_VECTOR);
        end else begin
            state_q <= state_d;
            assert (!(trap_publish_i && |retirement_i))
                else $fatal(1, "CM trap publication conflicts with retirement");
            for (int lane = 0; lane < COMMIT_WIDTH; lane++) begin
                if (retirement_i[lane] && effects_i[lane].present[EFFECT_CSR]) begin
                    assert (effects_i[lane].csr.valid && effects_i[lane].csr.permission_ok
                        && effects_i[lane].csr.warl_applied)
                        else $fatal(1, "CM unpublished or illegal CSR effect");
                    assert ($countones(retirement_i) == 1)
                        else $fatal(1, "CM CSR publication must be singleton");
                end
            end
        end
    end

    initial begin
        assert (PMP_ENTRIES == 16 && PMP_GRANULARITY_BYTES == 4)
            else $fatal(1, "CM selected scalar PMP organization unsupported");
    end

    /* verilator lint_off UNUSEDSIGNAL */
    logic unused_fields;
    assign unused_fields = ^{request_i.immediate, trap_i};
    /* verilator lint_on UNUSEDSIGNAL */
endmodule

`default_nettype wire
