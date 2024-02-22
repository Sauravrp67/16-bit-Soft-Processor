`default_nettype none
module eisoc_fetch_pc
    (input logic clk_i, rst_ni,
     input eisoc_types_pkg::pc_t reset_pc_i,
     input logic redirect_valid_i,
     input eisoc_types_pkg::pc_t redirect_pc_i,
     input logic admit_i, stop_i,
     output eisoc_types_pkg::pc_t pc_o, base_o, next_block_o,
     output logic [$clog2(eisoc_config_pkg::FETCH_BYTES) - 1 : 0] offset_o,
     output logic overflow_o);
    import eisoc_config_pkg::*;
    import eisoc_types_pkg::*;
    import eisoc_fetch_pkg::*;

    pc_t pc_q;
    logic [$bits(pc_t) : 0] next_extended;
    logic overflow_q;
    assign pc_o = pc_q;
    assign base_o = block_base(pc_q);
    assign offset_o = pc_q[$clog2(FETCH_BYTES) - 1 : 0];
    assign next_extended = {1'b0, base_o} + ($bits(pc_t) + 1)'(FETCH_BYTES);
    assign next_block_o = next_extended[$bits(pc_t)] ? base_o : pc_t'(next_extended);
    assign overflow_o = overflow_q;

    always_ff @(posedge clk_i) begin
        if (!rst_ni) begin
            pc_q <= reset_pc_i;
            overflow_q <= 0;
        end else if (redirect_valid_i) begin
            pc_q <= redirect_pc_i;
            overflow_q <= 0;
        end else if (admit_i && !stop_i && !overflow_q) begin
            // Admit the final block once; its ordered access fault owns trap handling.
            overflow_q <= next_extended[$bits(pc_t)];
            if (!next_extended[$bits(pc_t)])
                pc_q <= next_block_o;
        end
    end
    assert property (@(posedge clk_i) disable iff(!rst_ni) overflow_q &&
                         !redirect_valid_i |=> !rst_ni ||
                     (overflow_q && $stable(pc_q)));
    assert property (@(posedge clk_i) disable iff(!rst_ni) stop_i &&
                         !redirect_valid_i |=> !rst_ni ||
                     $stable(pc_q));
endmodule
`default_nettype wire
