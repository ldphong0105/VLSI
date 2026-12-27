`timescale 1ns/1ps
`default_nettype none

module traceback (
    input  wire       clk,
    input  wire       rstn,
    input  wire       pmu_en,
    input  wire [1:0] sub_state,
    input  wire       d_in,
    input  wire       tbu_load_state,
    input  wire       tbu_en,
    input  wire [1:0] best_state,
    input  wire [2:0] trace_ptr,
    output wire [1:0] tb_reg
);
    wire [7:0] p0, p1, p2, p3;

    pmu u_pmu (
        .clk       (clk),
        .rstn      (rstn),
        .pmu_en    (pmu_en),
        .sub_state (sub_state),
        .d_in      (d_in),
        .p0        (p0),
        .p1        (p1),
        .p2        (p2),
        .p3        (p3)
    );

    tbu u_tbu (
        .clk            (clk),
        .rstn           (rstn),
        .tbu_load_state (tbu_load_state),
        .tbu_en         (tbu_en),
        .best_state     (best_state),
        .trace_ptr      (trace_ptr),
        .p0             (p0),
        .p1             (p1),
        .p2             (p2),
        .p3             (p3),
        .tb_reg         (tb_reg)
    );
endmodule

`default_nettype wire
