`default_nettype none
module eisoc_predictor_training
    (input logic clk_i, rst_ni,
     input logic admit_enable_i,
     input logic train_valid_i,
     output logic train_ready_o,
     input eisoc_predictor_pkg::predictor_train_t train_i,
     output logic update_valid_o,
     input logic update_ready_i,
     output eisoc_predictor_pkg::predictor_train_t update_o,
     output logic empty_o);
    import eisoc_predictor_pkg::*;
    predictor_train_t [TRAINING_ENTRIES - 1 : 0] records_q, records_d;
    training_count_t count_q;
    int count_next;
    logic enqueue, dequeue;
    logic [63 : 0] accepted_q, applied_q;
    assign update_valid_o = rst_ni && count_q != 0;
    assign update_o = records_q[0];
    assign dequeue = update_valid_o && update_ready_i;
    assign train_ready_o =
               rst_ni && admit_enable_i && (int'(count_q) < TRAINING_ENTRIES || dequeue);
    assign enqueue = train_valid_i && train_ready_o;
    assign empty_o = count_q == 0;
    always_comb begin
        records_d = records_q;
        count_next = int'(count_q);
        if (dequeue) begin
            for (int i = 0; i < TRAINING_ENTRIES - 1; i++)
                records_d[i] = records_q[i + 1];
            count_next--;
        end
        if (enqueue) begin
            records_d[count_next] = train_i;
            count_next++;
        end
    end
    always_ff @(posedge clk_i) begin
        if (!rst_ni) begin
            count_q <= '0;
            accepted_q <= 0;
            applied_q <= 0;
        end else begin
            records_q <= records_d;
            count_q <= training_count_t'(count_next);
            if (enqueue)
                accepted_q <= accepted_q + 1;
            if (dequeue)
                applied_q <= applied_q + 1;
        end
    end
    assert property (@(posedge clk_i) disable iff(!rst_ni) accepted_q == applied_q + 64'(count_q));
    assert property (@(posedge clk_i) disable iff(!rst_ni) count_next <= TRAINING_ENTRIES);
endmodule
`default_nettype wire
