`timescale 1ns/1ps
`default_nettype none

module bmu (
    input  wire       clk,
    input  wire       rstn,
    input  wire       bmu_en,
    input  wire [1:0] in_data,
    input  wire [1:0] acs_state,
    output reg  [1:0] h_a,
    output reg  [1:0] h_b
);
    reg [1:0] ref_a, ref_b;

    always @* begin
        case (acs_state)
            2'd0: begin ref_a = 2'b00; ref_b = 2'b11; end
            2'd1: begin ref_a = 2'b10; ref_b = 2'b01; end
            2'd2: begin ref_a = 2'b11; ref_b = 2'b00; end
            2'd3: begin ref_a = 2'b01; ref_b = 2'b10; end
        endcase
    end

    wire [1:0] diff_a = in_data ^ ref_a;
    wire [1:0] diff_b = in_data ^ ref_b;

    always @(posedge clk or negedge rstn) begin
        if (!rstn) begin
            h_a <= 2'd0;
            h_b <= 2'd0;
        end else if (bmu_en) begin
            h_a <= {1'b0, diff_a[0]} + {1'b0, diff_a[1]};
            h_b <= {1'b0, diff_b[0]} + {1'b0, diff_b[1]};
        end
    end
endmodule

`default_nettype wire
