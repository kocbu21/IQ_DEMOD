module method_ewrt (
    i_clk            ,
    i_rst_n          ,
    i_raw_I          ,
    i_raw_Q          ,
    o_reg_I_from_ewrt,  
    o_reg_Q_from_ewrt   
);

/*********************************************************************/
/*************************** INPUTS **********************************/

input                   i_clk       ;
input                   i_rst_n     ;
input     signed [15:0] i_raw_I     ;
input     signed [15:0] i_raw_Q     ;

/*********************************************************************/
/*************************** OUTPUTS *********************************/

output signed [15:0] o_reg_I_from_ewrt     ;
output signed [15:0] o_reg_Q_from_ewrt     ;

/*********************************************************************/
/*************************** SIGNALS *********************************/

reg [1:0] pilot_cnt;

reg signed [15:0] w_sum;
reg signed [15:0] w_diff;

wire signed [15:0] w_filtered_sum;
wire signed [15:0] w_filtered_diff;

reg signed [15:0] w_mix2_top;
reg signed [15:0] w_mix2_bot;

/*********************************************************************/
/*************************** ASSIGNMENTS *****************************/

always @(posedge i_clk or negedge i_rst_n) begin
    if (~i_rst_n) begin
        pilot_cnt <= 2'b00;
    end else begin
        pilot_cnt <= pilot_cnt + 1'b1;
    end
end

always @(posedge i_clk or negedge i_rst_n) begin
    if (~i_rst_n) begin
        w_sum  <= 16'd0;
        w_diff <= 16'd0;
    end else begin
        case (pilot_cnt)
            2'b00: begin 
                w_sum  <=  i_raw_Q;
                w_diff <= -i_raw_Q;
            end
            2'b01: begin 
                w_sum  <=  i_raw_I;
                w_diff <=  i_raw_I;
            end
            2'b10: begin 
                w_sum  <= -i_raw_Q;
                w_diff <=  i_raw_Q;
            end
            2'b11: begin 
                w_sum  <= -i_raw_I;
                w_diff <= -i_raw_I;
            end
        endcase
    end
end

always @(posedge i_clk or negedge i_rst_n) begin
    if (~i_rst_n) begin
        w_mix2_top <= 16'd0;
        w_mix2_bot <= 16'd0;
    end else begin
        case (pilot_cnt)
            2'b00: begin 
                w_mix2_top <= 16'd0;
                w_mix2_bot <= w_filtered_diff;
            end
            2'b01: begin 
                w_mix2_top <= w_filtered_sum;
                w_mix2_bot <= 16'd0;
            end
            2'b10: begin 
                w_mix2_top <= 16'd0;
                w_mix2_bot <= -w_filtered_diff;
            end
            2'b11: begin 
                w_mix2_top <= -w_filtered_sum;
                w_mix2_bot <= 16'd0;
            end
        endcase
    end
end

/*********************************************************************/
/*************************** MODULES *********************************/

lpf_fir lpf_stage1_sum_inst (
    .i_clk       (i_clk)         ,
    .i_rst_n     (i_rst_n)       ,
    .i_signal    (w_sum)         ,
    .o_filtered  (w_filtered_sum)
);

lpf_fir lpf_stage1_diff_inst (
    .i_clk       (i_clk)         ,
    .i_rst_n     (i_rst_n)       ,
    .i_signal    (w_diff)        ,
    .o_filtered  (w_filtered_diff)
);

lpf_fir lpf_stage2_top_inst (
    .i_clk       (i_clk)         ,
    .i_rst_n     (i_rst_n)       ,
    .i_signal    (w_mix2_top)    ,
    .o_filtered  (o_reg_I_from_ewrt)  
);

lpf_fir lpf_stage2_bot_inst (
    .i_clk       (i_clk)         ,
    .i_rst_n     (i_rst_n)       ,
    .i_signal    (w_mix2_bot)    ,
    .o_filtered  (o_reg_Q_from_ewrt)
);

/*********************************************************************/
/*********************************************************************/ 

endmodule