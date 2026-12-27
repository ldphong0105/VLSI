module counter (
    input wire clk,
    input wire reset_n,
    output reg [3:0] cnt
);

    wire [3:0] cnt_next;

    assign cnt_next = cnt + 1;

    always @(posedge clk, negedge reset_n) begin
        if(!reset_n)
            cnt <= 0;
        else
            cnt <= cnt_next;
    end
endmodule
    