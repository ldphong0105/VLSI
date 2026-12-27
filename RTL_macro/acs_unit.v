`timescale 1ns/1ps
`default_nettype none
module acs_unit (
    input wire clk,
    input wire rstn,
    input wire transaction_init,
    input wire acs_en,
    input wire pmu_en,
    input wire [1:0] h1, h2, h3, h4, h5, h6, h7, h8,
    output reg [4:0] pm0, pm1, pm2, pm3,
    output wire d0, d1, d2, d3
);
    wire [4:0] next_pm0, next_pm1, next_pm2, next_pm3;

    always @(posedge clk or negedge rstn) begin
        if (!rstn) begin
            pm0 <= 5'd0; pm1 <= 5'd31; pm2 <= 5'd31; pm3 <= 5'd31;
        end else if (transaction_init) begin
            pm0 <= 5'd0; pm1 <= 5'd31; pm2 <= 5'd31; pm3 <= 5'd31;
        end else if (pmu_en) begin
            pm0 <= next_pm0; pm1 <= next_pm1; pm2 <= next_pm2; pm3 <= next_pm3;
        end
    end

    acs u_acs1 (.clk(clk), .rstn(rstn), .acs_en(acs_en), .sum_h_ina(pm0), .sum_h_inb(pm1), .h_a(h1), .h_b(h2), .sum_h_out(next_pm0), .sur_h_out(d0));
    acs u_acs2 (.clk(clk), .rstn(rstn), .acs_en(acs_en), .sum_h_ina(pm2), .sum_h_inb(pm3), .h_a(h5), .h_b(h6), .sum_h_out(next_pm1), .sur_h_out(d1));
    acs u_acs3 (.clk(clk), .rstn(rstn), .acs_en(acs_en), .sum_h_ina(pm0), .sum_h_inb(pm1), .h_a(h3), .h_b(h4), .sum_h_out(next_pm2), .sur_h_out(d2));
    acs u_acs4 (.clk(clk), .rstn(rstn), .acs_en(acs_en), .sum_h_ina(pm2), .sum_h_inb(pm3), .h_a(h7), .h_b(h8), .sum_h_out(next_pm3), .sur_h_out(d3));
endmodule
`default_nettype wire
