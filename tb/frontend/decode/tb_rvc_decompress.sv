module tb_rvc_decompress;
    logic [15 : 0] instruction;
    logic [31 : 0] canonical, expected;
    logic compressed, legal, hint;
    logic [31 : 0] input_word;
    integer fd, n, l, h, c, count;
    string path;
    eisoc_rvc_decompress u_dut(instruction,
                               canonical,
                               compressed,
                               legal,
                               hint);
    initial begin
        if (!$value$plusargs("VECTORS=%s", path))
            $fatal(1, "missing VECTORS");
        fd = $fopen({path, "/rvc.txt"}, "r");
        if (fd == 0)
            $fatal;
        count = 0;
        while (!$feof(fd)) begin
            n = $fscanf(fd, "%h %h %d %d %d\n", input_word, expected, l, h, c);
            if (n != 5)
                $fatal(1, "bad vector");
            assert (input_word < 65536)
            else
                $fatal;
            instruction = 16'(input_word);
            #1;
            assert (int'(legal) == l && int'(hint) == h && int'(compressed) == c)
            else
                $fatal(1, "RVC classification %h actual %b%b%b expected %0d%0d%0d", instruction,
                       legal, hint, compressed, l, h, c);
            if (legal)
                assert (canonical == expected)
                else
                    $fatal(1, "RVC expansion %h got %h expected %h", instruction, canonical,
                           expected);
            count++;
        end
        assert (count == 65536)
        else
            $fatal;
        $display("PASS RVC %0d parcels", count);
        $finish;
    end
endmodule
