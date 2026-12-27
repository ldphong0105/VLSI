`timescale 1ns/1ps
`default_nettype none

module acs (
    input  wire       clk,
    input  wire       rstn,
    input  wire       transaction_init,
    input  wire       acs_en,
    input  wire       pmu_en,
    input  wire [1:0] h1, h2, h3, h4, h5, h6, h7, h8,
    output wire [4:0] pm0, pm1, pm2, pm3,
    output wire       d0, d1, d2, d3
);
    acs_butterfly #(.INIT_PM(5'd0)) u_acs1 (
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

    acs_butterfly #(.INIT_PM(5'd31)) u_acs2 (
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

    acs_butterfly #(.INIT_PM(5'd31)) u_acs3 (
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

    acs_butterfly #(.INIT_PM(5'd31)) u_acs4 (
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
endmodule

`default_nettype wire
