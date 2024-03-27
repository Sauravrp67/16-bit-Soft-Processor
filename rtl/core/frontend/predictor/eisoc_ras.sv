`default_nettype none
module eisoc_ras
    (input logic clk_i, rst_ni,
     output logic top_valid_o,
     output eisoc_types_pkg::pc_t top_address_o,
     input logic action_valid_i,
     input eisoc_frontend_pkg::ras_action_e action_i,
     input eisoc_types_pkg::pc_t return_address_i,
     output eisoc_predictor_pkg::ras_state_t state_o,
     input logic restore_valid_i,
     input eisoc_predictor_pkg::ras_state_t restore_state_i);
    import eisoc_config_pkg::*;
    import eisoc_types_pkg::*;
    import eisoc_frontend_pkg::*;
    import eisoc_predictor_pkg::*;
    ras_state_t state_q, state_d;
    int pointer, count;
    assign state_o = state_q;
    assign top_valid_o = rst_ni && state_q.count != 0;
    assign top_address_o =
               top_valid_o
                   ? state_q.addresses[(int'(state_q.next_push) + RAS_ENTRIES - 1) % RAS_ENTRIES]
                   : '0;
    always_comb begin
        state_d = state_q;
        pointer = int'(state_q.next_push);
        count = int'(state_q.count);
        if (action_valid_i) begin
            if ((action_i == RAS_POP || action_i == RAS_POP_PUSH) && count != 0) begin
                pointer = (pointer + RAS_ENTRIES - 1) % RAS_ENTRIES;
                count--;
            end
            if (action_i == RAS_PUSH || action_i == RAS_POP_PUSH) begin
                state_d.addresses[pointer] = return_address_i;
                pointer = (pointer + 1) % RAS_ENTRIES;
                if (count < RAS_ENTRIES)
                    count++;
            end
        end
        state_d.next_push = index_width(RAS_ENTRIES)'(pointer);
        state_d.count = count_width(RAS_ENTRIES)'(count);
    end
    always_ff @(posedge clk_i) begin
        if (!rst_ni) begin
            state_q.next_push <= '0;
            state_q.count <= '0;
        end else if (restore_valid_i)
            state_q <= restore_state_i;
        else
            state_q <= state_d;
    end
    assert property (@(posedge clk_i) disable iff(!rst_ni) int'(state_q.count) <= RAS_ENTRIES);
endmodule
`default_nettype wire
