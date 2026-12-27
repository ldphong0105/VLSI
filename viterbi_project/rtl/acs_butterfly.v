`timescale 1ns/1ps
`default_nettype none

module acs_butterfly #(
    parameter [4:0] INIT_PM = 5'd0
) (
    input  wire       clk,
    input  wire       rstn,
    input  wire       transaction_init,
    input  wire       acs_en,
    input  wire       pmu_en,
    input  wire [4:0] sum_h_ina,
    input  wire [4:0] sum_h_inb,
    input  wire [1:0] h_a,
    input  wire [1:0] h_b,
    output reg  [4:0] pm_out,
    output wire       sur_h_out
);
    localparam [4:0] INF = 5'd31;

    reg [4:0] suma, sumb;

    wire [5:0] cand_a = {1'b0, sum_h_ina} + {4'b0, h_a};
    wire [5:0] cand_b = {1'b0, sum_h_inb} + {4'b0, h_b};

    always @(posedge clk or negedge rstn) begin
        if (!rstn) begin
            suma   <= 5'd0;
            sumb   <= 5'd0;
            pm_out <= INIT_PM;
        end else begin
            if (acs_en) begin
                suma <= (sum_h_ina == INF) ? INF : ((cand_a > 6'd31) ? INF : cand_a[4:0]);
                sumb <= (sum_h_inb == INF) ? INF : ((cand_b > 6'd31) ? INF : cand_b[4:0]);
            end
            if (transaction_init) begin
                pm_out <= INIT_PM;
            end else if (pmu_en) begin
                pm_out <= sur_h_out ? sumb : suma;
            end
        end
    end

    assign sur_h_out = (suma > sumb);
endmodule

`default_nettype wire
