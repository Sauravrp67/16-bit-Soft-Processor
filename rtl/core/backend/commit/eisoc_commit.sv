`default_nettype none

module eisoc_commit
    import eisoc_config_pkg::*;
    import eisoc_types_pkg::*;
    import eisoc_isa_pkg::*;
    import eisoc_opcode_pkg::*;
    import eisoc_frontend_integration_pkg::*;
    import eisoc_rob_pkg::*;
    import eisoc_execution_pkg::*;
(
    input logic clk_i,
    input logic rst_ni,
    input pc_t reset_pc_i,
    input rob_head_bundle_t heads_i,
    input parent_effects_t parent_effects_i,
    input logic [ROB_ENTRIES-1:0] effect_complete_i,
    input logic block_i,
    input logic synchronization_capacity_i,
    output retire_count_t effects_capacity_o,
    input retire_count_t final_count_i,

    output logic [COMMIT_WIDTH-1:0] publication_o,
    output retirement_effects_t effects_o,
    output logic [ROB_ENTRIES-1:0] retired_rows_o,
    output logic synchronization_valid_o,
    output parent_effect_t synchronization_o,
    output logic synchronization_publish_o,

    input logic trap_publish_i,
    input pc_t trap_target_i,
    output pc_t committed_next_pc_o
);
    pc_t next_pc_q, next_pc_d;

    for (genvar lane = 0; lane < COMMIT_WIDTH; lane++) begin : g_effect_payload
        assign effects_o[lane] = parent_effects_i[heads_i[lane].instruction.parent.index].payload;
        assign publication_o[lane] = lane < int'(final_count_i);
    end
    assign synchronization_o = parent_effects_i[heads_i[0].instruction.parent.index];
    assign synchronization_valid_o = rst_ni && !block_i && complete(heads_i[0])
        && effect_complete_i[heads_i[0].instruction.parent.index]
        && effects_o[0].present[EFFECT_SYSTEM]
        && effects_o[0].system_effect.kind inside {SYSTEM_MRET, SYSTEM_PMP_SYNC};
    assign synchronization_publish_o = final_count_i != 0 && effects_o[0].present[EFFECT_SYSTEM]
        && effects_o[0].system_effect.kind inside {SYSTEM_MRET, SYSTEM_PMP_SYNC};

    always_comb begin
        logic stopped, singleton, synchronization;
        integer slot;
        effects_capacity_o = '0;
        stopped = block_i || !rst_ni;
        singleton = 1'b0;
        synchronization = 1'b0;
        slot = 0;
        for (int lane = 0; lane < COMMIT_WIDTH; lane++) begin
            slot = int'(heads_i[lane].instruction.parent.index);
            singleton = heads_i[lane].instruction.decoded.exec_class == EXEC_SYS;
            synchronization = effects_o[lane].present[EFFECT_SYSTEM]
                && effects_o[lane].system_effect.kind inside {SYSTEM_MRET, SYSTEM_PMP_SYNC};
            if (singleton && lane != 0) stopped = 1'b1;
            if (!complete(heads_i[lane]) || !effect_complete_i[slot]
                || parent_effects_i[slot].owner != initial_work(heads_i[lane].instruction)) stopped = 1'b1;
            if (synchronization && !synchronization_capacity_i) stopped = 1'b1;
            if (!stopped) effects_capacity_o = retire_count_t'(lane + 1);
            if (singleton) stopped = 1'b1;
        end
    end
    always_comb begin
        retired_rows_o = '0;
        for (int lane = 0; lane < COMMIT_WIDTH; lane++) begin
            if (publication_o[lane]) retired_rows_o[heads_i[lane].instruction.parent.index] = 1'b1;
        end
    end

    always_comb begin
        next_pc_d = next_pc_q;
        for (int lane = 0; lane < COMMIT_WIDTH; lane++) begin
            if (publication_o[lane]) next_pc_d = effects_o[lane].next_pc;
        end
        if (trap_publish_i) next_pc_d = trap_target_i;
    end

    assign committed_next_pc_o = next_pc_q;
    always_ff @(posedge clk_i) begin
        if (!rst_ni) next_pc_q <= reset_pc_i;
        else begin
            next_pc_q <= next_pc_d;
            assert (final_count_i <= effects_capacity_o)
                else $fatal(1, "CM final acceptance exceeds prepared effect prefix");
            assert (!(trap_publish_i && final_count_i != 0))
                else $fatal(1, "CM trap must publish at F=0");
            if (synchronization_publish_o) begin
                assert (final_count_i == 1 && synchronization_capacity_i)
                    else $fatal(1, "CM synchronization lacks singleton publication capacity");
            end
        end
    end
endmodule

`default_nettype wire
