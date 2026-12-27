`timescale 1ns/1ps
`default_nettype none

module acs (
    input  wire       clk,
    input  wire       rstn,
    input  wire       transaction_init,
    input  wire       acs_en,
    input  wire       pmu_en,
    input  wire       commit_pm,
    input  wire [1:0] acs_state,
    input  wire [1:0] h_a,
    input  wire [1:0] h_b,
    output reg  [4:0] pm0,
    output reg  [4:0] pm1,
    output reg  [4:0] pm2,
    output reg  [4:0] pm3,
    output wire       d_out
);
    localparam [4:0] INF = 5'd31;

    reg [4:0] next_pm0, next_pm1, next_pm2;
    reg [4:0] suma, sumb;

    wire [4:0] sum_h_ina = acs_state[0] ? pm2 : pm0;
    wire [4:0] sum_h_inb = acs_state[0] ? pm3 : pm1;

    wire [5:0] cand_a = {1'b0, sum_h_ina} + {4'b0, h_a};
    wire [5:0] cand_b = {1'b0, sum_h_inb} + {4'b0, h_b};

    assign d_out = (suma > sumb);
    wire [4:0] win_pm = d_out ? sumb : suma;

    always @(posedge clk or negedge rstn) begin
        if (!rstn) begin
            suma     <= 5'd0;
            sumb     <= 5'd0;
            pm0      <= 5'd0;
            pm1      <= INF;
            pm2      <= INF;
            pm3      <= INF;
            next_pm0 <= 5'd0;
            next_pm1 <= INF;
            next_pm2 <= INF;
        end else begin
            if (acs_en) begin
                suma <= (sum_h_ina == INF) ? INF : ((cand_a > 6'd31) ? INF : cand_a[4:0]);
                sumb <= (sum_h_inb == INF) ? INF : ((cand_b > 6'd31) ? INF : cand_b[4:0]);
            end

            if (transaction_init) begin
                pm0 <= 5'd0;
                pm1 <= INF;
                pm2 <= INF;
                pm3 <= INF;
            end else if (pmu_en) begin
                case (acs_state)
                    2'd0: next_pm0 <= win_pm;
                    2'd1: next_pm1 <= win_pm;
                    2'd2: next_pm2 <= win_pm;
                    2'd3: begin
                        if (commit_pm) begin
                            pm0 <= next_pm0;
                            pm1 <= next_pm1;
                            pm2 <= next_pm2;
                            pm3 <= win_pm;
                        end
                    end
                endcase
            end
        end
    end
endmodule

`default_nettype wire
