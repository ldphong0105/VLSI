`timescale 1ns/1ps
`default_nettype none
module bmu (
    input wire clk, input wire rstn, input wire bmu_en,
    input wire [1:0] in_data,
    output reg [1:0] h1, h2, h3, h4, h5, h6, h7, h8
);
    function [1:0] hamming;
        input [1:0] received, expected;
        reg [1:0] difference;
        begin
            difference = received ^ expected;
            hamming = {1'b0, difference[1]} + {1'b0, difference[0]};
        end
    endfunction
    always @(posedge clk or negedge rstn) begin
        if (!rstn) begin
            h1 <= 2'd0; h2 <= 2'd0; h3 <= 2'd0; h4 <= 2'd0;
            h5 <= 2'd0; h6 <= 2'd0; h7 <= 2'd0; h8 <= 2'd0;
        end else if (bmu_en) begin
            h1 <= hamming(in_data, 2'b00);
            h2 <= hamming(in_data, 2'b11);
            h3 <= hamming(in_data, 2'b11);
            h4 <= hamming(in_data, 2'b00);
            h5 <= hamming(in_data, 2'b10);
            h6 <= hamming(in_data, 2'b01);
            h7 <= hamming(in_data, 2'b01);
            h8 <= hamming(in_data, 2'b10);
        end
    end
endmodule
`default_nettype wire
