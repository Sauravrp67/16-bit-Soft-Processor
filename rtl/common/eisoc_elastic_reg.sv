`default_nettype none

module eisoc_elastic_reg
    #(parameter type PAYLOAD_T = logic[31 : 0])
    (input logic clk_i,
     input logic rst_ni,
     input logic flush_i,
     input logic in_valid_i,
     output logic in_ready_o,
     input PAYLOAD_T in_payload_i,
     output logic out_valid_o,
     input logic out_ready_i,
     output PAYLOAD_T out_payload_o);
    logic valid_q;
    PAYLOAD_T payload_q;

    assign in_ready_o = rst_ni && !flush_i && (!valid_q || out_ready_i);
    assign out_valid_o = rst_ni && !flush_i && valid_q;
    assign out_payload_o = payload_q;

    always_ff @(posedge clk_i) begin
        if (!rst_ni) begin
            valid_q <= 1'b0;
        end else if (flush_i) begin
            valid_q <= 1'b0;
        end else if (in_ready_o) begin
            valid_q <= in_valid_i;
            if (in_valid_i)
                payload_q <= in_payload_i;
        end
    end

// synthesis translate_off
a_stall_stable:
    assert property (@(posedge clk_i) disable iff(!rst_ni || flush_i) out_valid_o &&
                     !out_ready_i |=> out_valid_o && $stable(out_payload_o));
a_no_transfer_on_cancel:
    assert property (@(posedge clk_i) (!rst_ni || flush_i) |-> (!in_ready_o && !out_valid_o));
a_empty_after_cancel:
    assert property (@(posedge clk_i) (!rst_ni || flush_i) |=> !valid_q);

    // synthesis translate_on
endmodule
`default_nettype wire
