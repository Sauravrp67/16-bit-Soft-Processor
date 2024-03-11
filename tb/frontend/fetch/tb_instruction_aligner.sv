module tb_instruction_aligner;
    import eisoc_config_pkg::*;
    import eisoc_types_pkg::*;
    import eisoc_isa_pkg::*;
    import eisoc_frontend_pkg::*;
    import eisoc_fetch_pkg::*;
    logic clk = 0, rst = 0, rv = 0, discard = 0, stop = 0, bv = 0, done, cv, ready = 0;
    recovery_t recovery = '0;
    fetch_ordered_block_t block_record = '0;
    fetch_candidate_t candidate, held;
    fetch_carry_t carry;
    logic [FTQ_ENTRIES - 1 : 0] owners;
    always
        #5 clk <= !clk;
    eisoc_instruction_aligner u_dut(clk,
                                    rst,
                                    rv,
                                    recovery,
                                    discard,
                                    stop,
                                    bv,
                                    block_record,
                                    done,
                                    cv,
                                    ready,
                                    candidate,
                                    owners,
                                    carry);
    task automatic tick;
        @(posedge clk);
        #1;
        @(negedge clk);
    endtask
    task automatic recover;
        rv = 1;
        recovery.boundary_valid = 0;
        tick();
        rv = 0;
        bv = 0;
        stop = 0;
    endtask
    task automatic block_at
        (input pc_t pc,
         input int slot,
         input int id);
        assert (slot >= 0 && slot < FTQ_ENTRIES)
        else
            $fatal;
        block_record = '0;
        block_record.origin = '{pc, 64'(id), 64'd1, '{ftq_idx_t'(slot), 64'd3}};
        block_record.lookup.request = block_record.origin;
        block_record.response.request_id = 64'(id);
        block_record.response.data_valid = '1;
        for (int i = 0; i < FETCH_PARCELS; i++)
            block_record.response.data[16 * i +: 16] = 16'h0001;
        bv = 1;
    endtask
    task automatic take
        (input pc_t pc,
         input raw_instr_t raw,
         input instr_len_e length,
         input int slot,
         input logic fault,
         input logic [3 : 0] bytes_valid);
        int cycles;
        assert (slot >= 0 && slot < FTQ_ENTRIES)
        else
            $fatal;
        cycles = 0;
        #1;
        while (!cv) begin
            tick();
            cycles++;
            assert (cycles < 10)
            else
                $fatal(1, "candidate progress");
        end
        assert (candidate.instruction.pc == pc && candidate.instruction.raw == raw &&
                candidate.instruction.length == length &&
                candidate.instruction.ftq_ref.index == ftq_idx_t'(slot) &&
                candidate.instruction.raw_byte_valid == bytes_valid &&
                candidate.instruction.fault.valid == fault)
        else
            $fatal(1, "assembled instruction");
        held = candidate;
        repeat (2) begin
            tick();
            assert (cv && candidate == held)
            else
                $fatal(1, "candidate stall");
        end
        assert (owners[candidate.instruction.ftq_ref.index])
        else
            $fatal(1, "candidate ownership");
        ready = 1;
        #1;
        if (done) begin
            tick();
            bv = 0;
        end else
            tick();
        ready = 0;
    endtask
    initial begin
        if ($test$plusargs("TRACE")) begin
            $dumpfile("tb_instruction_aligner.fst");
            $dumpvars;
        end
        tick();
        rst = 1;
        for (int offset = 0; offset < FETCH_PARCELS; offset++) begin
            block_at(64'h80000000 + 64'(2 * offset), 0, offset);
            for (int i = offset; i < FETCH_PARCELS; i++)
                take(64'h80000000 + 64'(2 * i), 32'd1, ILEN_16, 0, 0, 4'b0011);
            assert (!bv)
            else
                $fatal(1, "block completion");
        end
        block_at(64'h80000000, 0, 20);
        for (int i = 0; i < FETCH_PARCELS / 2; i++)
            block_record.response.data[32 * i +: 32] = 32'h00100093;
        for (int i = 0; i < FETCH_PARCELS / 2; i++)
            take(64'h80000000 + 64'(4 * i), 32'h00100093, ILEN_32, 0, 0, 4'b1111);
        block_at(64'h80000000 + 64'(CACHE_LINE_BYTES) - 64'd2, 0, 21);
        block_record.response.data[16 * (FETCH_PARCELS - 1) +: 16] = 16'h0093;
        #1;
        assert (done)
        else
            $fatal(1, "carry extraction");
        tick();
        bv = 0;
        assert (carry.valid && carry.original_pc == 64'h80000000 + 64'(CACHE_LINE_BYTES) - 64'd2 &&
                owners[0])
        else
            $fatal;
        block_at(64'h80000000 + 64'(CACHE_LINE_BYTES), 1, 22);
        block_record.response.data[15 : 0] = 16'h1234;
        take(64'h80000000 + 64'(CACHE_LINE_BYTES) - 64'd2, 32'h12340093, ILEN_32, 0, 0, 4'b1111);
        assert (held.origin_request_id == 21 && held.origin_lookup.request.request_id == 21 &&
                !carry.valid)
        else
            $fatal(1, "split provenance");
        take(64'h80000000 + 64'(CACHE_LINE_BYTES) + 64'd2, 32'd1, ILEN_16, 1, 0, 4'b0011);
        recover();
        block_at(64'h80000000 + 64'(FETCH_BYTES) - 64'd2, 0, 23);
        block_record.response.data[16 * (FETCH_PARCELS - 1) +: 16] = 16'h0093;
        tick();
        bv = 0;
        block_at(64'h80000000 + 64'(FETCH_BYTES), 1, 24);
        block_record.response.data_valid[0] = 0;
        block_record.response.access_fault[0] = 1;
        take(64'h80000000 + 64'(FETCH_BYTES) - 64'd2, 32'h0093, ILEN_32, 0, 1, 4'b0011);
        assert (held.instruction.fault.fault_addr == 64'h80000000 + 64'(FETCH_BYTES))
        else
            $fatal;
        recover();
        block_at(64'h80000000, 0, 25);
        block_record.response.data[15 : 0] = 16'h001f;
        take(64'h80000000, 32'h001f, ILEN_UNSUPPORTED, 0, 0, 4'b0011);
        stop = 1;
        repeat (3)
            tick();
        assert (!cv)
        else
            $fatal;
        recover();
        block_at(64'h80000000 + 64'(FETCH_BYTES) - 64'd2, 0, 26);
        block_record.response.data[16 * (FETCH_PARCELS - 1) +: 16] = 16'h0093;
        tick();
        bv = 0;
        assert (carry.valid)
        else
            $fatal;
        recover();
        assert (carry == '0 || !carry.valid)
        else
            $fatal;
        block_at(64'h80001000, 1, 27);
        take(64'h80001000, 32'd1, ILEN_16, 1, 0, 4'b0011);
        tick();
        assert (cv)
        else
            $fatal(1, "unpublished recovery setup");
        held = candidate;
        recovery.boundary_valid = 1;
        recovery.boundary_inclusive = 0;
        recovery.boundary = $test$plusargs("PRESERVE_CANDIDATE") ? held.instruction.instr_id
                                                                   : held.instruction.instr_id - 1;
        rv = 1;
        tick();
        rv = 0;
        bv = 0;
        #1;
        assert (!cv && owners == 0 && !carry.valid)
        else
            $fatal(1, "unpublished candidate retained after recovery");
        block_at(64'h80002000, 2, 28);
        take(64'h80002000, 32'd1, ILEN_16, 2, 0, 4'b0011);
        assert (candidate.instruction.instr_id > recovery.boundary)
        else
            $fatal(1, "recovery reused instruction identity");
        $display("PASS alignment offsets, widths, split provenance, faults and recovery");
        $finish;
    end
    initial begin
        #100000;
        $fatal(1, "aligner timeout");
    end
endmodule
