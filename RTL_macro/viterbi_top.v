`timescale 1ns/1ps
`default_nettype none
module viterbi_top (
    input wire clk,
    input wire rstn,
    input wire viterbi_enable,
    input wire [15:0] input_data,
    output wire [7:0] output_data,
    output wire output_done
);
    wire transaction_init, bmu_en, acs_en, pmu_en, tbu_load_state, tbu_en;
    wire [1:0] symbol, tb_reg;
    wire [2:0] trace_ptr;
    wire [1:0] h1, h2, h3, h4, h5, h6, h7, h8;
    wire [4:0] pm0, pm1, pm2, pm3;
    wire d0, d1, d2, d3;
    wire [7:0] p0, p1, p2, p3;

    ctrl_unit u_ctrl (
        .clk(clk), .rstn(rstn), .viterbi_enable(viterbi_enable),
        .input_data(input_data), .tb_reg(tb_reg),
        .transaction_init(transaction_init), .bmu_en(bmu_en),
        .acs_en(acs_en), .pmu_en(pmu_en),
        .tbu_load_state(tbu_load_state), .tbu_en(tbu_en),
        .symbol(symbol), .trace_ptr(trace_ptr),
        .output_data(output_data), .output_done(output_done)
    );

    bmu u_bmu (
        .clk(clk), .rstn(rstn), .bmu_en(bmu_en), .in_data(symbol),
        .h1(h1), .h2(h2), .h3(h3), .h4(h4), .h5(h5), .h6(h6), .h7(h7), .h8(h8)
    );

    acs_unit u_acs (
        .clk(clk), .rstn(rstn),
        .transaction_init(transaction_init), .acs_en(acs_en), .pmu_en(pmu_en),
        .h1(h1), .h2(h2), .h3(h3), .h4(h4), .h5(h5), .h6(h6), .h7(h7), .h8(h8),
        .pm0(pm0), .pm1(pm1), .pm2(pm2), .pm3(pm3),
        .d0(d0), .d1(d1), .d2(d2), .d3(d3)
    );

    pmu u_pmu (
        .clk(clk), .rstn(rstn), .pmu_en(pmu_en),
        .p0_in(d0), .p1_in(d1), .p2_in(d2), .p3_in(d3),
        .p0(p0), .p1(p1), .p2(p2), .p3(p3)
    );

    tb_unit u_tb (
        .clk(clk), .rstn(rstn),
        .tbu_load_state(tbu_load_state), .tbu_en(tbu_en),
        .pm0(pm0), .pm1(pm1), .pm2(pm2), .pm3(pm3),
        .trace_ptr(trace_ptr),
        .p0(p0), .p1(p1), .p2(p2), .p3(p3),
        .tb_reg(tb_reg)
    );
endmodule
`default_nettype wire
