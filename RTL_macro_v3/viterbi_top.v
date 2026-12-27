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
    wire [1:0] symbol, best_state, tb_reg;
    wire [2:0] trace_ptr;
    wire d0, d1, d2, d3;

    ctrl_unit u_ctrl (
        .clk(clk), .rstn(rstn), .viterbi_enable(viterbi_enable),
        .input_data(input_data), .tb_reg(tb_reg),
        .transaction_init(transaction_init), .bmu_en(bmu_en),
        .acs_en(acs_en), .pmu_en(pmu_en),
        .tbu_load_state(tbu_load_state), .tbu_en(tbu_en),
        .symbol(symbol), .trace_ptr(trace_ptr),
        .output_data(output_data), .output_done(output_done)
    );

    dp_unit u_dp (
        .clk(clk), .rstn(rstn),
        .transaction_init(transaction_init), .bmu_en(bmu_en),
        .acs_en(acs_en), .pmu_en(pmu_en), .symbol(symbol),
        .d0(d0), .d1(d1), .d2(d2), .d3(d3),
        .best_state(best_state)
    );

    mem_tb_unit u_mem_tb (
        .clk(clk), .rstn(rstn),
        .pmu_en(pmu_en), .tbu_load_state(tbu_load_state), .tbu_en(tbu_en),
        .d0(d0), .d1(d1), .d2(d2), .d3(d3),
        .best_state(best_state), .trace_ptr(trace_ptr),
        .tb_reg(tb_reg)
    );
endmodule
`default_nettype wire
