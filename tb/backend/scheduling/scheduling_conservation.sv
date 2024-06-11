bind tb_core_scheduling tb_allocation_conservation u_scheduling_conservation(
 .banks_i(banks_o),.occupied_i(int'(occupancy_o)),
 .clk_i(clk_i),.rst_ni(rst_ni),.publish_i(dut.u_frontend.u_fetch.candidate_ready),
 .instruction_i(dut.u_frontend.u_fetch.published),
 .release_count_i(dut.u_frontend.u_fetch.releases_count),.release_i(dut.u_frontend.u_fetch.releases),
 .fetch_owners_i(int'(dut.u_frontend.u_fetch.unused_occupancy)),
 .decode_owners_i(int'(dut.u_frontend.u_decode.u_buffer.count_q)),
 .staging_owners_i(int'(staging_count_o)),.rob_owners_i(int'(live_count_o))
);
`default_nettype wire
