module tb_imm_gen;
    import eisoc_decode_pkg::*;
    logic [31 : 0] instruction;
    logic [63 : 0] immediate, expected;
    imm_kind_e kind;
    logic [31 : 0] input_word;
    integer fd, n, k, count;
    string path;
    eisoc_imm_gen u_dut(instruction,
                        kind,
                        immediate);
    initial begin
        if (!$value$plusargs("VECTORS=%s", path))
            $fatal;
        fd = $fopen({path, "/immediates.txt"}, "r");
        if (fd == 0)
            $fatal;
        count = 0;
        while (!$feof(fd)) begin
            n = $fscanf(fd, "%h %d %h\n", input_word, k, expected);
            if (n != 3)
                $fatal;
            kind = imm_kind_e'(k);
            instruction = input_word;
            #1;
            assert (immediate == expected)
            else
                $fatal(1, "immediate kind %0d input %h", k, instruction);
            count++;
        end
        $display("PASS immediate %0d vectors", count);
        $finish;
    end
endmodule
