`timescale 1ns/1ps
`default_nettype none

module pmu (
    input  wire       clk,
    input  wire       rstn,
    input  wire       pmu_en,
    input  wire [1:0] sub_state,
    input  wire       d_in,
    output reg  [7:0] p0,
    output reg  [7:0] p1,
    output reg  [7:0] p2,
    output reg  [7:0] p3
);
    always @(posedge clk or negedge rstn) begin
        if (!rstn) begin
            p0 <= 8'd0;
            p1 <= 8'd0;
            p2 <= 8'd0;
            p3 <= 8'd0;
        end else if (pmu_en) begin
            case (sub_state)
                2'd0: p0 <= {d_in, p0[7:1]};
                2'd1: p1 <= {d_in, p1[7:1]};
                2'd2: p2 <= {d_in, p2[7:1]};
                2'd3: p3 <= {d_in, p3[7:1]};
            endcase
        end
    end
endmodule

`default_nettype wire
