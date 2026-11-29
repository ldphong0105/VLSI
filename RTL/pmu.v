`timescale 1ns/1ps
`default_nettype none
module pmu (
    input wire clk, input wire rstn, input wire pmu_en,
    input wire p0_in, p1_in, p2_in, p3_in,
    output reg [7:0] p0, p1, p2, p3
);
    always @(posedge clk or negedge rstn) begin
        if (!rstn) begin p0 <= 8'd0; p1 <= 8'd0; p2 <= 8'd0; p3 <= 8'd0; end
        else if (pmu_en) begin
            p0 <= {p0_in, p0[7:1]}; p1 <= {p1_in, p1[7:1]};
            p2 <= {p2_in, p2[7:1]}; p3 <= {p3_in, p3[7:1]};
        end
    end
endmodule
`default_nettype wire
