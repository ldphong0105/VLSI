`timescale 1ns/1ps
`default_nettype none
module tbu (
    input wire clk, input wire rstn,
    input wire tbu_load_state, input wire tbu_en,
    input wire [1:0] best_state,
    input wire [2:0] trace_ptr,
    input wire [7:0] p0, p1, p2, p3,
    output reg [1:0] tb_reg
);
    wire [3:0] p_slice = {p3[trace_ptr], p2[trace_ptr], p1[trace_ptr], p0[trace_ptr]};
    wire survivor_bit = p_slice[tb_reg];

    always @(posedge clk or negedge rstn) begin
        if (!rstn) tb_reg <= 2'b00;
        else if (tbu_load_state) tb_reg <= best_state; // load has priority
        else if (tbu_en) tb_reg <= {tb_reg[0], survivor_bit};
    end
    
endmodule
`default_nettype wire
