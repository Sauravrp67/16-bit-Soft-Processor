`default_nettype none
module eisoc_dispatch_buffer
    import eisoc_config_pkg::*;
    import eisoc_types_pkg::*;
    import eisoc_frontend_pkg::*;
    import eisoc_decode_pkg::*;
    import eisoc_fetch_pkg::*;
    import eisoc_frontend_integration_pkg::*;
    import eisoc_rename_pkg::*;
    import eisoc_dispatch_pkg::*;
(
    input logic clk_i,rst_ni,hold_i,
    input decode_out_count_t transfer_count_i,
    input decoded_bundle_t transfer_i,
    output decode_out_count_t capacity_o,
    output rename_count_t offer_count_o,
    output decoded_bundle_t offer_o,
    input rename_count_t dequeue_i,
    input logic recovery_fire_i,
    input recovery_t recovery_i,
    output backend_release_count_t cancel_count_o,
    output backend_release_batch_t cancel_o,
    output staging_count_t occupancy_o,
    output staging_records_t records_o
);
    staging_records_t records_q,records_d;
    staging_count_t count_q,count_d;
    assign occupancy_o=count_q;
    assign records_o=records_q;
    always_comb begin
        capacity_o='0;offer_count_o='0;offer_o='0;
        if(rst_ni && !hold_i && !recovery_fire_i)begin
            capacity_o=decode_out_count_t'(DISPATCH_BUFFER_DEPTH-int'(count_q)>RENAME_WIDTH ? RENAME_WIDTH : DISPATCH_BUFFER_DEPTH-int'(count_q));
            offer_count_o=rename_count_t'(int'(count_q)>RENAME_WIDTH ? RENAME_WIDTH : int'(count_q));
            for(int i=0;i<RENAME_WIDTH;i++)if(i<int'(offer_count_o))offer_o[i]=records_q[i];
        end
    end
    always_comb begin
        int n;
        n=0;records_d=records_q;count_d=count_q;
        cancel_count_o='0;
        for(int i=0;i<BACKEND_RELEASE_CAPACITY;i++)cancel_o[i]='0;
        if(rst_ni && !hold_i && !recovery_fire_i) begin
            for(int i=0;i<DISPATCH_BUFFER_DEPTH;i++)if(i>=int'(dequeue_i) && i<int'(count_q))begin
                records_d[n]=records_q[i];n++;
            end
            for(int i=0;i<RENAME_WIDTH;i++)if(i<int'(transfer_count_i))begin
                records_d[n]=transfer_i[i];n++;
            end
            count_d=staging_count_t'(n);
        end
        if(recovery_fire_i && recovery_i.scope==REC_ARCHITECTURAL)begin
            n=0;
            for(int i=0;i<DISPATCH_BUFFER_DEPTH;i++)if(i<int'(count_q))begin
                if(killed(recovery_i,records_q[i].fetched.instr_id))begin
                    cancel_o[cancel_count_o]='{ftq_ref:records_q[i].fetched.ftq_ref,instr_id:records_q[i].fetched.instr_id};
                    cancel_count_o=cancel_count_o+1'b1;
                end else begin records_d[n]=records_q[i];n++;end
            end
            count_d=staging_count_t'(n);
        end
    end
    always_ff @(posedge clk_i)begin
        if(!rst_ni)begin
            count_q<=0;
            for(int i=0;i<DISPATCH_BUFFER_DEPTH;i++)records_q[i]<='0;
        end else begin
            records_q<=records_d;count_q<=count_d;
            // synthesis translate_off
            assert(transfer_count_i<=capacity_o)else $fatal(1,"DISPATCH actual transfer exceeds capacity");
            assert(dequeue_i<=offer_count_o)else $fatal(1,"DISPATCH invalid dequeue");
            assert(int'(count_d)<=DISPATCH_BUFFER_DEPTH)else $fatal(1,"DISPATCH occupancy");
            // synthesis translate_on
        end
    end
endmodule
`default_nettype wire
