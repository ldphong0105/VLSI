`timescale 1ns/1ps
`default_nettype none

module tbd (
    input  wire       clk,
    input  wire       rstn,
    input  wire       tbd_init,
    input  wire       tbd_en,
    input  wire [1:0] tbd_state,
    input  wire [4:0] sta0,
    input  wire [4:0] sta1,
    input  wire [4:0] sta2,
    input  wire [4:0] sta3,
    output reg  [1:0] best_state
);
    reg [4:0] best_pm;
    reg [4:0] cand_pm;

    always @* begin
        case (tbd_state)
            2'd1:    cand_pm = sta1;
            2'd2:    cand_pm = sta2;
            default: cand_pm = sta3;
        endcase
    end

    always @(posedge clk or negedge rstn) begin
        if (!rstn) begin
            best_pm    <= 5'd0;
            best_state <= 2'd0;
        end else if (tbd_init) begin
            best_pm    <= sta0;
            best_state <= 2'd0;
        end else if (tbd_en) begin
            if (cand_pm < best_pm) begin
                best_pm    <= cand_pm;
                best_state <= tbd_state;
            end
        end
    end
endmodule

`default_nettype wire
