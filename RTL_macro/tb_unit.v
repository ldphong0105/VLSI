`timescale 1ns/1ps
`default_nettype none
module tb_unit (
    input wire clk,
    input wire rstn,
    input wire tbu_load_state,
    input wire tbu_en,
    input wire [4:0] pm0, pm1, pm2, pm3,
    input wire [2:0] trace_ptr,
    input wire [7:0] p0, p1, p2, p3,
    output wire [1:0] tb_reg
);
    wire [1:0] best_state;

    tbd u_tbd (
        .sta0(pm0), .sta1(pm1), .sta2(pm2), .sta3(pm3),
        .best_state(best_state)
    );
    tbu u_tbu (
        .clk(clk), .rstn(rstn),
        .tbu_load_state(tbu_load_state), .tbu_en(tbu_en),
        .best_state(best_state), .trace_ptr(trace_ptr),
        .p0(p0), .p1(p1), .p2(p2), .p3(p3),
        .tb_reg(tb_reg)
    );
endmodule
`default_nettype wire
