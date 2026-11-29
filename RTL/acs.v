`timescale 1ns/1ps
`default_nettype none
module acs (
    input wire clk, input wire rstn, input wire acs_en,
    input wire [4:0] sum_h_ina, sum_h_inb,
    input wire [1:0] h_a, h_b,
    output wire [4:0] sum_h_out,
    output wire sur_h_out
);
    localparam [4:0] INF = 5'd31;
    reg [4:0] suma, sumb;
    // PM/BM inputs are restricted to the reachable eight-symbol domain.
    // INF is absorbing. No undocumented saturation is added for invalid inputs.
    function [4:0] add_metric;
        input [4:0] path_metric;
        input [1:0] branch_metric;
        begin
            if (path_metric == INF) add_metric = INF;
            else add_metric = path_metric + {3'b000, branch_metric};
        end
    endfunction
    always @(posedge clk or negedge rstn) begin
        if (!rstn) begin suma <= INF; sumb <= INF; end
        else if (acs_en) begin
            suma <= add_metric(sum_h_ina, h_a);
            sumb <= add_metric(sum_h_inb, h_b);
        end
    end
    // Compare/select after the registered candidate sums; A wins a tie.
    assign sur_h_out = (suma > sumb);
    assign sum_h_out = sur_h_out ? sumb : suma;
endmodule
`default_nettype wire
