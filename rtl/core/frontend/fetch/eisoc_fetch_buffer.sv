`default_nettype none
module eisoc_fetch_buffer
    (input logic clk_i, rst_ni,
     input logic enq_valid_i,
     output logic enq_ready_o,
     input eisoc_frontend_pkg::fetched_instr_t enq_instr_i,
     output eisoc_frontend_pkg::prefix_count_t decode_count_o,
     output eisoc_frontend_pkg::fetched_bundle_t decode_bundle_o,
     input eisoc_frontend_pkg::prefix_count_t decode_accept_count_i,
     input logic recovery_valid_i,
     input eisoc_frontend_pkg::recovery_t recovery_i,
     output eisoc_fetch_pkg::fetch_buffer_count_t cancel_count_o,
     output eisoc_fetch_pkg::fetch_cancel_batch_t cancel_o,
     output eisoc_fetch_pkg::fetch_buffer_count_t occupancy_o,
     output eisoc_fetch_pkg::fetch_buffer_byte_count_t credits_o);
    import eisoc_config_pkg::*;
    import eisoc_types_pkg::*;
    import eisoc_frontend_pkg::*;
    import eisoc_fetch_pkg::*;
    logic unused_recovery;
    assign unused_recovery = ^recovery_i;
    fetched_instr_t [FETCH_BUFFER_SLOTS - 1 : 0] records_q, records_d;
    int count_q, count_d, bytes_q, bytes_d, offered, kept, credits;
    logic [63 : 0] accepted_q, delivered_q, cancelled_q;
    assign occupancy_o = fetch_buffer_count_t'(count_q);
    assign credits_o = fetch_buffer_byte_count_t'(bytes_q);
    always_comb begin
        decode_bundle_o = '0;
        offered = count_q < DECODE_WIDTH ? count_q : DECODE_WIDTH;
        if (!rst_ni || recovery_valid_i)
            offered = 0;
        decode_count_o = prefix_count_t'(offered);
        for (int i = 0; i < DECODE_WIDTH; i++)
            if (i < offered)
                decode_bundle_o[i] = records_q[i];
    end
    always_comb begin
        for (int i = 0; i < FETCH_BUFFER_SLOTS; i++) begin
            records_d[i] = '0;
            cancel_o[i] = '0;
        end
        cancel_count_o = 0;
        kept = 0;
        credits = 0;
        for (int i = 0; i < FETCH_BUFFER_SLOTS; i++) begin
            if (i < count_q) begin
                if (recovery_valid_i &&
                    recovery_kills_instr(recovery_i.scope, recovery_i.boundary_valid,
                                         recovery_i.boundary, recovery_i.boundary_inclusive,
                                         records_q[i].instr_id, 1'b1)) begin
                    cancel_o[cancel_count_o] = '{records_q[i].ftq_ref, records_q[i].instr_id};
                    cancel_count_o = cancel_count_o + 1'b1;
                end else if (recovery_valid_i || i >= int'(decode_accept_count_i)) begin
                    records_d[kept] = records_q[i];
                    kept++;
                    credits += int'(byte_charge(records_q[i]));
                end
            end
        end
        enq_ready_o = rst_ni && !recovery_valid_i && kept < FETCH_BUFFER_SLOTS &&
                      credits + int'(byte_charge(enq_instr_i)) <= FETCH_BUFFER_BYTES;
        if (enq_valid_i && enq_ready_o) begin
            records_d[kept] = enq_instr_i;
            kept++;
            credits += int'(byte_charge(enq_instr_i));
        end
        count_d = kept;
        bytes_d = credits;
    end
    always_ff @(posedge clk_i) begin
        if (!rst_ni) begin
            count_q <= 0;
            bytes_q <= 0;
            accepted_q <= 0;
            delivered_q <= 0;
            cancelled_q <= 0;
            for (int i = 0; i < FETCH_BUFFER_SLOTS; i++)
                records_q[i] <= '0;
        end else begin
            records_q <= records_d;
            count_q <= count_d;
            bytes_q <= bytes_d;
            accepted_q <= accepted_q + 64'(enq_valid_i && enq_ready_o);
            delivered_q <= delivered_q + 64'(decode_accept_count_i);
            cancelled_q <= cancelled_q + 64'(cancel_count_o);
            assert (prefix_counts_valid(decode_count_o, decode_accept_count_i))
            else
                $fatal(1, "fetch prefix");
            assert (count_q <= FETCH_BUFFER_SLOTS && bytes_q <= FETCH_BUFFER_BYTES)
            else
                $fatal(1, "fetch capacity");
            assert (accepted_q == delivered_q + cancelled_q + 64'(count_q))
            else
                $fatal(1, "fetch conservation");
        end
    end
endmodule
`default_nettype wire
