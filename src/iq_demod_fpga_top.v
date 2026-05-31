module iq_demod_fpga_top (
    i_sysclk     ,
    i_rst_n_sw   ,
    i_method_sw  ,
    o_led
);

/*********************************************************************/
/*************************** INPUTS **********************************/

input        i_sysclk     ;
input        i_rst_n_sw   ;
input  [1:0] i_method_sw  ;

/*********************************************************************/
/*************************** OUTPUTS *********************************/

output [3:0] o_led        ;

/*********************************************************************/
/*************************** SIGNALS *********************************/

reg  [12:0]  r_div_cnt          ;
reg          r_clk_div          ;
reg          r_clk_div_d        ;
wire         w_clk_16k          ;
wire         w_cap_tick         ;

reg  [1:0]   r_rst_sync         ;
wire         w_rst_n            ;

wire signed [15:0] w_org_I      ;
wire signed [15:0] w_org_Q      ;
wire signed [15:0] w_raw_I      ;
wire signed [15:0] w_raw_Q      ;

reg  [15:0]  r_heartbeat        ;

/*********************************************************************/
/*************************** ASSIGNMENTS *****************************/

assign o_led = { i_method_sw[1] , i_method_sw[0] , r_heartbeat[15] , w_rst_n };

assign w_rst_n = r_rst_sync[1];

assign w_cap_tick = r_clk_div & ~r_clk_div_d;

/*********************************************************************/
/*************************** MODULES *********************************/

BUFG bufg_clk16k (
    .I (r_clk_div) ,
    .O (w_clk_16k)
);

iq_demod_top_module iq_demod_inst (
    .i_clk      (w_clk_16k)    ,
    .i_rst_n    (w_rst_n)      ,
    .i_sw       (i_method_sw)  ,
    .o_org_I    (w_org_I)      ,
    .o_org_Q    (w_org_Q)      ,
    .o_raw_I    (w_raw_I)      ,
    .o_raw_Q    (w_raw_Q)
);

ila_0 ila_inst (
    .clk     (i_sysclk)      ,
    .probe0  (w_raw_I)       ,
    .probe1  (w_raw_Q)       ,
    .probe2  (w_org_I)       ,
    .probe3  (w_org_Q)       ,
    .probe4  (i_method_sw)   ,
    .probe5  (w_cap_tick)
);

/*********************************************************************/
/*********************************************************************/

always @(posedge i_sysclk or negedge i_rst_n_sw) begin
    if (~i_rst_n_sw) begin
        r_div_cnt   <= 13'd0;
        r_clk_div   <= 1'b0;
        r_clk_div_d <= 1'b0;
    end
    else begin
        r_clk_div_d <= r_clk_div;
        if (r_div_cnt == 13'd3905) begin
            r_div_cnt <= 13'd0;
            r_clk_div <= ~r_clk_div;
        end
        else begin
            r_div_cnt <= r_div_cnt + 1'b1;
        end
    end
end

always @(posedge w_clk_16k or negedge i_rst_n_sw) begin
    if (~i_rst_n_sw) r_rst_sync <= 2'b00;
    else             r_rst_sync <= { r_rst_sync[0] , 1'b1 };
end

always @(posedge w_clk_16k or negedge w_rst_n) begin
    if (~w_rst_n) r_heartbeat <= 16'd0;
    else          r_heartbeat <= r_heartbeat + 1'b1;
end

endmodule
