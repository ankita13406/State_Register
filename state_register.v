`timescale 1ns/1ps

module state_register #(
    parameter [31:0] RESET_VALUE = 32'h0040_0004
)(
    input  wire        clk,
    input  wire        rst_n,            // active-low reset

    input  wire        write_en,
    input  wire [31:0] write_data,
    input  wire [31:0] write_mask,

    input  wire [31:0] set_bits,
    input  wire [31:0] clear_bits,

    input  wire        exception_entry,
    input  wire        eret,

    output reg  [31:0] status,

    output wire        ie,
    output wire        exl,
    output wire        erl,
    output wire [1:0]  ksu,
    output wire [7:0]  im,
    output wire        bev,
    output wire [3:0]  cu
);

    // Bit positions (localparams must be integers, not SystemVerilog int)
    parameter BIT_IE  = 0;
    parameter BIT_EXL = 1;
    parameter BIT_ERL = 2;
    parameter KSU_L   = 3;
    parameter KSU_H   = 4;
    parameter IM_L    = 8;
    parameter IM_H    = 15;
    parameter BIT_BEV = 22;
    parameter CU_L    = 28;
    parameter CU_H    = 31;

    reg [31:0] next_status;

    always @* begin
        next_status = status;

        if (write_en) begin
            next_status = (status & ~write_mask) | (write_data & write_mask);
        end

        next_status = (next_status | set_bits) & ~clear_bits;

        if (eret)
            next_status[BIT_EXL] = 1'b0;
        if (exception_entry)
            next_status[BIT_EXL] = 1'b1;
    end

    always @(posedge clk) begin
        if (!rst_n)
            status <= RESET_VALUE;
        else
            status <= next_status;
    end

    assign ie  = status[BIT_IE];
    assign exl = status[BIT_EXL];
    assign erl = status[BIT_ERL];
    assign ksu = status[KSU_H:KSU_L];
    assign im  = status[IM_H:IM_L];
    assign bev = status[BIT_BEV];
    assign cu  = status[CU_H:CU_L];

endmodule
