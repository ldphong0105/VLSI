`timescale 1ns/1ps
`default_nettype none

module bmu (
    input  wire       clk,
    input  wire       rstn,
    input  wire       bmu_en,
    input  wire [1:0] in_data,
    input  wire [1:0] sub_state,
    output reg  [1:0] h_a
);
    reg [1:0] ref_a;

    // Butterfly scan order: 0 -> 2 -> 1 -> 3
    always @* begin
        case (sub_state)
            2'd0: ref_a = 2'b00;
            2'd1: ref_a = 2'b11;
            2'd2: ref_a = 2'b10;
            2'd3: ref_a = 2'b01;
        endcase
    end

    wire [1:0] diff_a = in_data ^ ref_a;

    always @(posedge clk or negedge rstn) begin
        if (!rstn) begin
            h_a <= 2'd0;
        end else if (bmu_en) begin
            h_a <= {1'b0, diff_a[0]} + {1'b0, diff_a[1]};
        end
    end
endmodule

`default_nettype wire
