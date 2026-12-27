`timescale 1ns/1ps
`default_nettype none
module tbd (
    input wire [4:0] sta0, sta1, sta2, sta3,
    output reg [1:0] best_state
);
    reg [4:0] min_01, min_23;
    reg [1:0] state_01, state_23;
    always @* begin
        if (sta0 <= sta1) begin min_01 = sta0; state_01 = 2'd0; end
        else begin min_01 = sta1; state_01 = 2'd1; end
        if (sta2 <= sta3) begin min_23 = sta2; state_23 = 2'd2; end
        else begin min_23 = sta3; state_23 = 2'd3; end
        // Every index in pair 01 is lower than every index in pair 23.
        if (min_01 <= min_23) best_state = state_01;
        else best_state = state_23;
    end
endmodule
`default_nettype wire
