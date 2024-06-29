`default_nettype none

module eisoc_result_arbiter
    import eisoc_config_pkg::*;
    import eisoc_types_pkg::*;
    import eisoc_issue_pkg::*;
    import eisoc_execution_pkg::*;
#(
    parameter int SOURCES = INPUT_RECORDS + RENAME_WIDTH + 1
)(
    input logic clk_i,
    input logic rst_ni,
    input logic [SOURCES-1:0] valid_i,
    output logic [SOURCES-1:0] ready_o,
    input execution_result_t [SOURCES-1:0] result_i,

    output logic [RENAME_WIDTH-1:0] valid_o,
    input logic [RENAME_WIDTH-1:0] ready_i,
    output execution_completions_t result_o,
    output logic [RENAME_WIDTH-1:0] cancel_o
);
    typedef logic [index_width(SOURCES)-1:0] source_index_t;
    source_index_t [RENAME_WIDTH-1:0] selected_q, selected_d;
    logic [RENAME_WIDTH-1:0] occupied_q, occupied_d;
    source_index_t next_q, next_d;

    for (genvar lane = 0; lane < RENAME_WIDTH; lane++) begin : g_offer
        assign result_o[lane] = occupied_q[lane] ? result_i[selected_q[lane]] : '0;
        assign valid_o[lane] = rst_ni && occupied_q[lane] && valid_i[selected_q[lane]];
        assign cancel_o[lane] = rst_ni && occupied_q[lane] && !valid_i[selected_q[lane]];
    end
    always_comb begin
        ready_o = '0;
        for (int lane = 0; lane < RENAME_WIDTH; lane++) begin
            if (occupied_q[lane]) ready_o[selected_q[lane]] = rst_ni && ready_i[lane] && valid_i[selected_q[lane]];
        end
    end

    always_comb begin
        logic [SOURCES-1:0] reserved;
        integer selected, candidate;

        selected_d = selected_q;
        occupied_d = occupied_q;
        next_d = next_q;
        reserved = '0;
        selected = -1;
        candidate = 0;
        for (int lane = 0; lane < RENAME_WIDTH; lane++) begin
            if (occupied_q[lane]) reserved[selected_q[lane]] = 1'b1;
            if (cancel_o[lane] || (valid_o[lane] && ready_i[lane])) occupied_d[lane] = 1'b0;
        end
        // Reserve only currently free channel records. A stalled offer retains
        // its producer association until acceptance or explicit cancellation.
        for (int lane = 0; lane < RENAME_WIDTH; lane++) begin
            if (!occupied_q[lane]) begin
                selected = -1;
                for (int offset = 0; offset < SOURCES; offset++) begin
                    candidate = (int'(next_d) + offset) % SOURCES;
                    if (selected < 0 && valid_i[candidate] && !reserved[candidate]) selected = candidate;
                end
                if (selected >= 0) begin
                    occupied_d[lane] = 1'b1;
                    selected_d[lane] = source_index_t'(selected);
                    reserved[selected] = 1'b1;
                    next_d = source_index_t'((selected + 1) % SOURCES);
                end
            end
        end
    end

    always_ff @(posedge clk_i) begin
        if (!rst_ni) begin
            occupied_q <= '0;
            selected_q <= '0;
            next_q <= '0;
        end else begin
            occupied_q <= occupied_d;
            selected_q <= selected_d;
            next_q <= next_d;
            for (int lane = 0; lane < RENAME_WIDTH; lane++) begin
                for (int other = 0; other < lane; other++) begin
                    assert (!(occupied_q[lane] && occupied_q[other] && selected_q[lane] == selected_q[other]))
                        else $fatal(1, "EX duplicate completion producer reservation");
                end
            end
        end
    end
endmodule

`default_nettype wire
