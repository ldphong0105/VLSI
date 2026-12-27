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
    wire       commit_pm;
    wire       tbd_init;
    wire       tbd_en;
    wire       tbu_load_state;
    wire       tbu_en;
    wire [1:0] sub_state;
    wire [1:0] symbol;
    wire [2:0] trace_ptr;

    wire [1:0] h_a;
    wire [4:0] pm_scan;
    wire       d_out;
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
        .commit_pm        (commit_pm),
        .tbd_init         (tbd_init),
        .tbd_en           (tbd_en),
        .tbu_load_state   (tbu_load_state),
        .tbu_en           (tbu_en),
        .sub_state        (sub_state),
        .symbol           (symbol),
        .trace_ptr        (trace_ptr),
        .output_data      (output_data),
        .output_done      (output_done)
    );

    bmu u_bmu (
        .clk       (clk),
        .rstn      (rstn),
        .bmu_en    (bmu_en),
        .in_data   (symbol),
        .sub_state (sub_state),
        .h_a       (h_a)
    );

    acs u_acs (
        .clk              (clk),
        .rstn             (rstn),
        .transaction_init (transaction_init),
        .acs_en           (acs_en),
        .pmu_en           (pmu_en),
        .commit_pm        (commit_pm),
        .sub_state        (sub_state),
        .h_a              (h_a),
        .pm_scan          (pm_scan),
        .d_out            (d_out)
    );

    pmu u_pmu (
        .clk       (clk),
        .rstn      (rstn),
        .pmu_en    (pmu_en),
        .sub_state (sub_state),
        .d_in      (d_out),
        .p0        (p0),
        .p1        (p1),
        .p2        (p2),
        .p3        (p3)
    );

    tbd u_tbd (
        .clk        (clk),
        .rstn       (rstn),
        .tbd_init   (tbd_init),
        .tbd_en     (tbd_en),
        .sub_state  (sub_state),
        .pm_in      (pm_scan),
        .best_state (best_state)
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
