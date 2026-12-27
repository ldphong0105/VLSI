`timescale 1ns/1ps
`default_nettype none

module viterbi_top (
    input  wire        clk,
    input  wire        rstn,
    input  wire        viterbi_enable,
    input  wire [15:0] input_data,
    output wire [7:0]  output_data,
    output wire        output_done
);
    wire       transaction_init;
    wire       bmu_en;
    wire       acs_en;
    wire       pmu_en;
    wire       tbu_load_state;
    wire       tbu_en;
    wire [1:0] symbol;
    wire [2:0] trace_ptr;

    wire [1:0] h1, h2, h3, h4, h5, h6, h7, h8;
    wire [4:0] pm0, pm1, pm2, pm3;
    wire       d0, d1, d2, d3;
    wire [7:0] p0, p1, p2, p3;
    wire [1:0] best_state;
    wire [1:0] tb_reg;

    fsm_control u_fsm_ctrl (
        .clk              (clk),
        .rstn             (rstn),
        .viterbi_enable   (viterbi_enable),
        .input_data       (input_data),
        .tb_reg           (tb_reg),
        .transaction_init (transaction_init),
        .bmu_en           (bmu_en),
        .acs_en           (acs_en),
        .pmu_en           (pmu_en),
        .tbu_load_state   (tbu_load_state),
        .tbu_en           (tbu_en),
        .symbol           (symbol),
        .trace_ptr        (trace_ptr),
        .output_data      (output_data),
        .output_done      (output_done)
    );

    bmu bmu (
        .clk     (clk),
        .rstn    (rstn),
        .bmu_en  (bmu_en),
        .in_data (symbol),
        .h1      (h1),
        .h2      (h2),
        .h3      (h3),
        .h4      (h4),
        .h5      (h5),
        .h6      (h6),
        .h7      (h7),
        .h8      (h8)
    );

    acs #(.INIT_PM(5'd0)) u_acs1 (
        .clk              (clk),
        .rstn             (rstn),
        .transaction_init (transaction_init),
        .acs_en           (acs_en),
        .pmu_en           (pmu_en),
        .sum_h_ina        (pm0),
        .sum_h_inb        (pm1),
        .h_a              (h1),
        .h_b              (h2),
        .pm_out           (pm0),
        .sur_h_out        (d0)
    );

    acs #(.INIT_PM(5'd31)) u_acs2 (
        .clk              (clk),
        .rstn             (rstn),
        .transaction_init (transaction_init),
        .acs_en           (acs_en),
        .pmu_en           (pmu_en),
        .sum_h_ina        (pm2),
        .sum_h_inb        (pm3),
        .h_a              (h5),
        .h_b              (h6),
        .pm_out           (pm1),
        .sur_h_out        (d1)
    );

    acs #(.INIT_PM(5'd31)) u_acs3 (
        .clk              (clk),
        .rstn             (rstn),
        .transaction_init (transaction_init),
        .acs_en           (acs_en),
        .pmu_en           (pmu_en),
        .sum_h_ina        (pm0),
        .sum_h_inb        (pm1),
        .h_a              (h3),
        .h_b              (h4),
        .pm_out           (pm2),
        .sur_h_out        (d2)
    );

    acs #(.INIT_PM(5'd31)) u_acs4 (
        .clk              (clk),
        .rstn             (rstn),
        .transaction_init (transaction_init),
        .acs_en           (acs_en),
        .pmu_en           (pmu_en),
        .sum_h_ina        (pm2),
        .sum_h_inb        (pm3),
        .h_a              (h7),
        .h_b              (h8),
        .pm_out           (pm3),
        .sur_h_out        (d3)
    );

    pmu pmu (
        .clk    (clk),
        .rstn   (rstn),
        .pmu_en (pmu_en),
        .p0_in  (d0),
        .p1_in  (d1),
        .p2_in  (d2),
        .p3_in  (d3),
        .p0     (p0),
        .p1     (p1),
        .p2     (p2),
        .p3     (p3)
    );

    tbd tbd (
        .sta0       (pm0),
        .sta1       (pm1),
        .sta2       (pm2),
        .sta3       (pm3),
        .best_state (best_state)
    );

    tbu tbu (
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
