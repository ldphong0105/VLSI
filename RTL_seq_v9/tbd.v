`timescale 1ns/1ps
`default_nettype none

module tbd (
    input  wire       clk,
    input  wire       rstn,
    input  wire       tbd_init,
    input  wire       tbd_en,
    input  wire [1:0] sub_state,
    input  wire [4:0] pm_in,
    output reg  [1:0] best_state
);
    reg [4:0] best_pm;

    always @(posedge clk or negedge rstn) begin
        if (!rstn) begin
            best_pm    <= 5'd0;
            best_state <= 2'd0;
        end else if (tbd_init) begin
            best_pm    <= pm_in;
            best_state <= 2'd0;
        end else if (tbd_en) begin
            if (pm_in < best_pm) begin
                best_pm    <= pm_in;
                best_state <= sub_state;
            end
        end
    end
endmodule

`default_nettype wire
