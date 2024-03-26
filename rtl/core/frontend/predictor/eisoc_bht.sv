`default_nettype none
module eisoc_bht
    (input logic clk_i, rst_ni,
     input eisoc_types_pkg::pc_t lookup_pc_i,
     output logic predicted_taken_o,
     output logic [1 : 0] counter_o,
     input logic update_valid_i,
     input eisoc_types_pkg::pc_t update_pc_i,
     input logic actual_taken_i);
    import eisoc_config_pkg::*;
    import eisoc_predictor_pkg::*;
    logic [BHT_ENTRIES - 1 : 0][1 : 0] counters_q;
    bht_idx_t lookup_index, update_index;
    logic unused_pc;
    assign unused_pc = ^{
      lookup_pc_i, update_pc_i
    };
    assign lookup_index = bht_idx_t'(lookup_pc_i >> 1);
    assign update_index = bht_idx_t'(update_pc_i >> 1);
    assign counter_o = counters_q[lookup_index];
    assign predicted_taken_o = counter_o[1];

    always_ff @(posedge clk_i) begin
        if (!rst_ni) begin
            counters_q <= {BHT_ENTRIES{2'b01}};
        end else if (update_valid_i) begin
            if (actual_taken_i && counters_q[update_index] != 2'b11)
                counters_q[update_index] <= counters_q[update_index] + 2'd1;
            else if (!actual_taken_i && counters_q[update_index] != 2'b00)
                counters_q[update_index] <= counters_q[update_index] - 2'd1;
        end
    end
endmodule
`default_nettype wire
