`timescale 1ns/1ps
`default_nettype none
module tb_viterbi_top;
    localparam integer LATENCY=110;
    reg clk=0;
    reg rstn=0;
    reg viterbi_enable=0;
    reg [15:0] input_data=0;
    wire [7:0] output_data;
    wire output_done;
    integer transactions=0;
    integer aborted=0;
    integer n,i,b,rc,fi,fo,count;
    reg [15:0] encoded, file_input;
    reg [7:0] file_output;
    reg [1023:0] input_filename,expected_filename;
    reg [7:0] previous_output=0;
    reg previous_done=0;
    viterbi_top dut(.clk(clk),.rstn(rstn),.viterbi_enable(viterbi_enable),
        .input_data(input_data),.output_data(output_data),.output_done(output_done));
    always #2.5 clk=~clk; // 200 MHz stimulus, NOT a claim of timing closure.
    `include "viterbi_reference.vh"
    task fail;
        input [1023:0] reason;
        begin $display("FAIL: %0s time=%0t",reason,$time); $finish; end
    endtask
    always @(posedge clk) begin
        #0.002;
        if (!rstn) begin previous_done=0; previous_output=0; end
        else begin
            if ((output_done!==1'b0)&&(output_done!==1'b1)) fail("unknown done");
            if ((^output_data)===1'bx) fail("unknown output");
            if (previous_done && output_done) fail("done longer than one cycle");
            if (!output_done && output_data!==previous_output) fail("output changed without done");
            previous_done=output_done; previous_output=output_data;
        end
    end
    task wait_clear;
        begin
            @(posedge clk); #0.001;
            if (output_done!==0) fail("done did not clear");
        end
    endtask
    task decode_and_check;
        input [15:0] word;
        input inject_busy_noise;
        integer cycle;
        reg [7:0] expected,old_output;
        begin
            expected=reference_decode(word); old_output=output_data;
            @(negedge clk); input_data=word; viterbi_enable=1;
            @(posedge clk); #0.001;
            if (output_done!==0) fail("done at request acceptance");
            @(negedge clk); viterbi_enable=0;
            for (cycle=1;cycle<=LATENCY;cycle=cycle+1) begin
                @(posedge clk); #0.001;
                if (cycle<LATENCY) begin
                    if (output_done!==0) fail("early done");
                    if (output_data!==old_output) fail("output not held during busy");
                end else begin
                    if (output_done!==1 || output_data!==expected) begin
                        $display("word=%h expected=%h actual=%h cycle=%0d",word,expected,output_data,cycle);
                        fail("decode or latency mismatch");
                    end
                end
                @(negedge clk);
                // Verify input latching and that busy requests are not queued.
                input_data=word^(16'h51A7+cycle);
                viterbi_enable=inject_busy_noise && (cycle<LATENCY) && ((cycle%3)==0);
            end
            viterbi_enable=0; transactions=transactions+1;
            wait_clear;
        end
    endtask
    task abort_transaction;
        input integer offset;
        integer cycle;
        begin
            @(negedge clk); input_data=16'hE17E; viterbi_enable=1;
            @(posedge clk); #0.001;
            @(negedge clk); viterbi_enable=0;
            for (cycle=0;cycle<offset;cycle=cycle+1) begin
                @(posedge clk); #0.001;
                if (output_done!==0) fail("done before reset test");
                @(negedge clk);
            end
            // Assert and release between clock edges: checks ASYNCHRONOUS reset.
            #0.4; rstn=0; #0.01;
            if (output_done!==0 || output_data!==0) fail("asynchronous reset output");
            previous_done=0; previous_output=0;
            #0.6; rstn=1;
            for (cycle=0;cycle<LATENCY+2;cycle=cycle+1) begin
                @(posedge clk); #0.001;
                if (output_done!==0 || output_data!==0) fail("ghost completion after abort");
            end
            aborted=aborted+1;
            decode_and_check(16'hE17E,1'b1);
        end
    endtask
    task held_enable_test;
        integer word_index,cycle;
        reg [15:0] word;
        reg [7:0] expected;
        begin
            @(negedge clk); word=16'hE17E; input_data=word; viterbi_enable=1;
            @(posedge clk); #0.001; // first accepted request
            for (word_index=0;word_index<3;word_index=word_index+1) begin
                expected=reference_decode(word);
                for (cycle=1;cycle<=LATENCY;cycle=cycle+1) begin
                    @(posedge clk); #0.001;
                    if (cycle<LATENCY && output_done!==0) fail("held enable caused early restart");
                    if (cycle==LATENCY && (output_done!==1 || output_data!==expected))
                        fail("held enable result or 34-cycle latency");
                end
                transactions=transactions+1;
                @(negedge clk);
                if (word_index<2) begin
                    word=word^16'hAC53; input_data=word;
                    @(posedge clk); #0.001; // next request, 35 cycles after prior acceptance
                    if (output_done!==0) fail("held enable done clear/II=35");
                end else viterbi_enable=0;
            end
            wait_clear;
        end
    endtask
    initial begin
        if ($test$plusargs("VCD")) begin
            $dumpfile("build/viterbi_top.vcd"); $dumpvars(0,tb_viterbi_top);
        end
        // Produce a definite falling edge, independent of power-up initialization.
        #0.1; rstn=1; #0.1; rstn=0;
        #0.01; if (output_data!==0 || output_done!==0) fail("initial async reset");
        repeat(2) @(negedge clk);
        rstn=1;
        repeat(3) begin @(posedge clk); #0.001; if (output_done!==0) fail("idle done"); end
        decode_and_check(16'hE17E,1'b1);
        decode_and_check(16'h0000,1'b1);
        decode_and_check(16'hFFFF,1'b1);
        decode_and_check(16'hAAAA,1'b1);
        decode_and_check(16'h5555,1'b1);
        // All 256 clean codewords, plus selected injected single-bit errors.
        for (i=0;i<256;i=i+1) begin
            encoded=encode_word(i);
            if (reference_decode(encoded)!==i[7:0]) fail("encoder/reference self-check");
            decode_and_check(encoded,1'b1);
            if ((i%17)==0)
                for (b=0;b<16;b=b+1) decode_and_check(encoded^(16'h0001<<b),1'b1);
        end
        for (n=0;n<34;n=n+1) abort_transaction(n);
        held_enable_test;
        // Reset during the done pulse, outside a clock edge.
        @(negedge clk); input_data=16'hE17E; viterbi_enable=1;
        @(posedge clk); @(negedge clk); viterbi_enable=0;
        repeat(LATENCY) @(posedge clk);
        #0.001; if (output_done!==1 || output_data!==8'hB2) fail("done reset setup");
        transactions=transactions+1;
        #0.1; rstn=0; #0.01;
        if (output_done!==0 || output_data!==0) fail("reset did not clear active done");
        previous_done=0; previous_output=0;
        @(negedge clk); rstn=1;
        decode_and_check(16'hE17E,1'b0);
        if (!$test$plusargs("QUICK")) begin
            for (i=0;i<65536;i=i+1) begin
                decode_and_check(i,1'b0);
                if ((i%8192)==8191) $display("Exhaustive progress %0d/65536",i+1);
            end
        end
        // Optional teacher vectors: hex per line by default, or binary with +BIN_FILES.
        rc=$value$plusargs("INPUT_FILE=%s",input_filename);
        if (rc) begin
            if (!$value$plusargs("EXPECTED_FILE=%s",expected_filename)) fail("missing EXPECTED_FILE");
            fi=$fopen(input_filename,"r"); fo=$fopen(expected_filename,"r");
            if (!fi || !fo) fail("cannot open vector files");
            count=0;
            while (!$feof(fi)) begin
                if ($test$plusargs("BIN_FILES")) rc=$fscanf(fi,"%b",file_input);
                else rc=$fscanf(fi,"%h",file_input);
                if (rc==1) begin
                    if ($test$plusargs("BIN_FILES")) begin
                        if ($fscanf(fo,"%b",file_output)!=1) fail("expected binary vector missing");
                    end else begin
                        if ($fscanf(fo,"%h",file_output)!=1) fail("expected vector missing");
                    end
                    if (reference_decode(file_input)!==file_output) fail("vector conventions differ from spec");
                    decode_and_check(file_input,1'b0); count=count+1;
                end else if (!$feof(fi)) fail("invalid input vector format");
            end
            if ($test$plusargs("BIN_FILES")) rc=$fscanf(fo,"%b",file_output);
            else rc=$fscanf(fo,"%h",file_output);
            if (rc==1) fail("extra expected vectors");
            if (rc==0) fail("invalid expected vector format");
            if (count==0) fail("empty vector files");
            $fclose(fi); $fclose(fo);
        end else if ($value$plusargs("EXPECTED_FILE=%s",expected_filename)) fail("missing INPUT_FILE");
        $display("PASS: tb_viterbi_top transactions=%0d reset_aborts=%0d",transactions,aborted);
        $finish;
    end
    initial begin #100000000; fail("global simulation watchdog"); end
endmodule
`default_nettype wire
