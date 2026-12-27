`timescale 1ns/1ps
`default_nettype none

module fsm_control (
    input  wire        clk,
    input  wire        rstn,
    input  wire        viterbi_enable,
    input  wire [15:0] input_data,
    input  wire [1:0]  tb_reg,
    output wire        transaction_init,
    output wire        bmu_en,
    output wire        acs_en,
    output wire        pmu_en,
    output wire        commit_pm,
    output wire        tbd_init,
    output wire        tbd_en,
    output wire        tbu_load_state,
    output wire        tbu_en,
    output reg  [1:0]  acs_state,
    output reg  [1:0]  tbd_state,
    output reg  [1:0]  symbol,
    output reg  [2:0]  trace_ptr,
    output reg  [7:0]  output_data,
    output reg         output_done
);
    localparam [2:0] IDLE       = 3'd0,
                     LOAD_HD    = 3'd1,
                     ADD_HD     = 3'd2,
                     WRITE_PATH = 3'd3,
                     FIND_BEST  = 3'd4,
                     BEST_STATE = 3'd5,
                     TRACEBACK  = 3'd6,
                     OUTPUT     = 3'd7;

    reg [2:0]  state;
    reg [2:0]  cnt_symbol;
    reg [7:0]  decoded_word;
    reg [15:0] input_word;

    assign transaction_init = (state == IDLE) && viterbi_enable;
    assign bmu_en           = (state == LOAD_HD);
    assign acs_en           = (state == ADD_HD);
    assign pmu_en           = (state == WRITE_PATH);
    assign commit_pm        = (state == WRITE_PATH) && (acs_state == 2'd3);
    assign tbd_init         = (state == FIND_BEST)  && (tbd_state == 2'd0);
    assign tbd_en           = (state == FIND_BEST)  && (tbd_state != 2'd0);
    assign tbu_load_state   = (state == BEST_STATE);
    assign tbu_en           = (state == TRACEBACK);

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
        endcase
    end

    always @(posedge clk or negedge rstn) begin
        if (!rstn) begin
            state        <= IDLE;
            cnt_symbol   <= 3'd0;
            acs_state    <= 2'd0;
            tbd_state    <= 2'd0;
            trace_ptr    <= 3'd7;
            decoded_word <= 8'd0;
            input_word   <= 16'd0;
            output_data  <= 8'd0;
            output_done  <= 1'b0;
        end else begin
            output_done <= 1'b0;
            if (transaction_init)
                input_word <= input_data;

            case (state)
                IDLE: begin
                    if (viterbi_enable) begin
                        cnt_symbol   <= 3'd0;
                        acs_state    <= 2'd0;
                        tbd_state    <= 2'd0;
                        trace_ptr    <= 3'd7;
                        decoded_word <= 8'd0;
                        state        <= LOAD_HD;
                    end
                end
                LOAD_HD: state <= ADD_HD;
                ADD_HD:  state <= WRITE_PATH;
                WRITE_PATH: begin
                    if (acs_state != 2'd3) begin
                        acs_state <= acs_state + 2'd1;
                        state     <= LOAD_HD;
                    end else begin
                        acs_state <= 2'd0;
                        if (cnt_symbol == 3'd7) begin
                            tbd_state <= 2'd0;
                            state     <= FIND_BEST;
                        end else begin
                            cnt_symbol <= cnt_symbol + 3'd1;
                            state      <= LOAD_HD;
                        end
                    end
                end
                FIND_BEST: begin
                    if (tbd_state == 2'd3)
                        state <= BEST_STATE;
                    else
                        tbd_state <= tbd_state + 2'd1;
                end
                BEST_STATE: begin
                    trace_ptr <= 3'd7;
                    state     <= TRACEBACK;
                end
                TRACEBACK: begin
                    decoded_word[3'd7 - trace_ptr] <= tb_reg[1];
                    if (trace_ptr == 3'd0)
                        state <= OUTPUT;
                    else
                        trace_ptr <= trace_ptr - 3'd1;
                end
                OUTPUT: begin
                    output_data <= decoded_word;
                    output_done <= 1'b1;
                    state       <= IDLE;
                end
                default: state <= IDLE;
            endcase
        end
    end
endmodule

`default_nettype wire
