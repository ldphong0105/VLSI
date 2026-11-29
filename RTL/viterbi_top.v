`timescale 1ns/1ps
`default_nettype none
module viterbi_top (
    input wire clk,
    input wire rstn,
    input wire viterbi_enable,
    input wire [15:0] input_data,
    output wire [7:0] output_data,
    output wire output_done
);
    wire transaction_init, bmu_en, acs_en, pmu_en, tbu_load_state, tbu_en;
    wire [2:0] cnt_symbol, trace_ptr;
    reg [15:0] input_word;
    reg [1:0] symbol;
    reg [4:0] pm0, pm1, pm2, pm3;
    wire [1:0] h1,h2,h3,h4,h5,h6,h7,h8;
    wire [4:0] next_pm0,next_pm1,next_pm2,next_pm3;
    wire d0,d1,d2,d3;
    wire [7:0] p0,p1,p2,p3;
    wire [1:0] best_state,tb_reg;
    always @* begin
        case (cnt_symbol)
            3'd0: symbol = input_word[15:14];
            3'd1: symbol = input_word[13:12];
            3'd2: symbol = input_word[11:10];
            3'd3: symbol = input_word[9:8];
            3'd4: symbol = input_word[7:6];
            3'd5: symbol = input_word[5:4];
            3'd6: symbol = input_word[3:2];
            3'd7: symbol = input_word[1:0];
            default: symbol = 2'b00;
        endcase
    end
    always @(posedge clk or negedge rstn) begin
        if (!rstn) begin
            input_word <= 16'd0;
            pm0 <= 5'd0; pm1 <= 5'd31; pm2 <= 5'd31; pm3 <= 5'd31;
        end else if (transaction_init) begin
            input_word <= input_data;
            pm0 <= 5'd0; pm1 <= 5'd31; pm2 <= 5'd31; pm3 <= 5'd31;
        end else if (pmu_en) begin
            // Commit all four PMs and the four survivors at the same WRITE edge.
            pm0 <= next_pm0; pm1 <= next_pm1; pm2 <= next_pm2; pm3 <= next_pm3;
        end
    end
    fsm_control u_fsm_ctrl (
        .clk(clk),.rstn(rstn),.viterbi_enable(viterbi_enable),.tb_reg(tb_reg),
        .transaction_init(transaction_init),.bmu_en(bmu_en),.acs_en(acs_en),
        .pmu_en(pmu_en),.tbu_load_state(tbu_load_state),.tbu_en(tbu_en),
        .cnt_symbol(cnt_symbol),.trace_ptr(trace_ptr),
        .output_data(output_data),.output_done(output_done)
    );
    bmu bmu (.clk(clk),.rstn(rstn),.bmu_en(bmu_en),.in_data(symbol),
        .h1(h1),.h2(h2),.h3(h3),.h4(h4),.h5(h5),.h6(h6),.h7(h7),.h8(h8));
    acs u_acs1 (.clk(clk),.rstn(rstn),.acs_en(acs_en),.sum_h_ina(pm0),.sum_h_inb(pm1),
        .h_a(h1),.h_b(h2),.sum_h_out(next_pm0),.sur_h_out(d0));
    acs u_acs2 (.clk(clk),.rstn(rstn),.acs_en(acs_en),.sum_h_ina(pm2),.sum_h_inb(pm3),
        .h_a(h5),.h_b(h6),.sum_h_out(next_pm1),.sur_h_out(d1));
    acs u_acs3 (.clk(clk),.rstn(rstn),.acs_en(acs_en),.sum_h_ina(pm0),.sum_h_inb(pm1),
        .h_a(h3),.h_b(h4),.sum_h_out(next_pm2),.sur_h_out(d2));
    acs u_acs4 (.clk(clk),.rstn(rstn),.acs_en(acs_en),.sum_h_ina(pm2),.sum_h_inb(pm3),
        .h_a(h7),.h_b(h8),.sum_h_out(next_pm3),.sur_h_out(d3));
    pmu pmu (.clk(clk),.rstn(rstn),.pmu_en(pmu_en),
        .p0_in(d0),.p1_in(d1),.p2_in(d2),.p3_in(d3),.p0(p0),.p1(p1),.p2(p2),.p3(p3));
    tbd tbd (.sta0(pm0),.sta1(pm1),.sta2(pm2),.sta3(pm3),.best_state(best_state));
    tbu tbu (.clk(clk),.rstn(rstn),.tbu_load_state(tbu_load_state),.tbu_en(tbu_en),
        .best_state(best_state),.trace_ptr(trace_ptr),.p0(p0),.p1(p1),.p2(p2),.p3(p3),.tb_reg(tb_reg));
endmodule
`default_nettype wire
