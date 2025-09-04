`timescale 1ns/1ps

module tb_state_register;

    reg         clk;
    reg         rst_n;

    reg         write_en;
    reg  [31:0] write_data;
    reg  [31:0] write_mask;

    reg  [31:0] set_bits;
    reg  [31:0] clear_bits;

    reg         exception_entry;
    reg         eret;

    wire [31:0] status;
    wire        ie, exl, erl, bev;
    wire [1:0]  ksu;
    wire [7:0]  im;
    wire [3:0]  cu;

    // DUT instantiation
    state_register dut (
        .clk(clk),
        .rst_n(rst_n),
        .write_en(write_en),
        .write_data(write_data),
        .write_mask(write_mask),
        .set_bits(set_bits),
        .clear_bits(clear_bits),
        .exception_entry(exception_entry),
        .eret(eret),
        .status(status),
        .ie(ie),
        .exl(exl),
        .erl(erl),
        .ksu(ksu),
        .im(im),
        .bev(bev),
        .cu(cu)
    );

    // Clock
    initial clk = 0;
    always #5 clk = ~clk;

    initial begin
        $dumpfile("waveform.vcd");
        $dumpvars(0, tb_state_register);

        // Init
        write_en = 0;
        write_data = 0;
        write_mask = 0;
        set_bits = 0;
        clear_bits = 0;
        exception_entry = 0;
        eret = 0;

        // Reset sequence
        rst_n = 0;
        repeat (2) @(posedge clk);
        rst_n = 1;
        @(posedge clk);

        $display("After reset: status=0x%08x", status);

        // Enable IE using masked write
        write_en   = 1;
        write_mask = 32'h0000_0001;
        write_data = 32'h0000_0001;
        @(posedge clk);
        write_en   = 0;
        @(posedge clk);
        $display("IE bit set, status=0x%08x", status);

        // Set IM=0xA5
        write_en   = 1;
        write_mask = 32'h0000_ff00;
        write_data = 32'h0000_a500;
        @(posedge clk);
        write_en   = 0;
        @(posedge clk);
        $display("IM set, status=0x%08x", status);

        // Set KSU = 2'b10
        set_bits   = (2'b10 << 3);
        @(posedge clk);
        set_bits   = 0;
        @(posedge clk);
        $display("KSU set, status=0x%08x", status);

        // Trigger exception
        exception_entry = 1;
        @(posedge clk);
        exception_entry = 0;
        @(posedge clk);
        $display("Exception -> EXL=1, status=0x%08x", status);

        // ERET
        eret = 1;
        @(posedge clk);
        eret = 0;
        @(posedge clk);
        $display("ERET -> EXL=0, status=0x%08x", status);

        // Clear IE
        clear_bits = 32'h0000_0001;
        @(posedge clk);
        clear_bits = 0;
        @(posedge clk);
        $display("IE cleared, status=0x%08x", status);

        $display("Simulation finished.");
        $finish;
    end

endmodule
