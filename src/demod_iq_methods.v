module demod_iq_methods #(
    parameter N_POINTS = 512,
    parameter LOG2_N   = 9
)(
    i_clk       ,
    i_rst_n     ,
    i_sw        ,
    i_raw_I     ,
    i_raw_Q     ,
    o_org_I     ,
    o_org_Q
);

/*********************************************************************/
/*************************** INPUTS **********************************/

input                   i_clk       ;
input                   i_rst_n     ;
input            [1:0]  i_sw        ;
input     signed [15:0] i_raw_I     ;
input     signed [15:0] i_raw_Q     ;

/*********************************************************************/
/*************************** OUTPUTS *********************************/

output signed [15:0] o_org_I        ;
output signed [15:0] o_org_Q        ;

/*********************************************************************/
/*************************** SIGNALS *********************************/

wire signed [15:0] w_shifted_I_from_pft     ;
wire signed [15:0] w_shifted_Q_from_pft     ;
wire signed [15:0] w_shifted_I_from_ewrt    ;
wire signed [15:0] w_shifted_Q_from_ewrt    ;
wire signed [15:0] w_shifted_I_from_cfft    ;
wire signed [15:0] w_shifted_Q_from_cfft    ;
wire signed [15:0] w_shifted_I_from_htm     ;
wire signed [15:0] w_shifted_Q_from_htm     ;

reg                    r_fwd_cfg_tvalid      ;
wire                   w_fwd_cfg_tready      ;
reg                    r_data_en             ;
reg  [LOG2_N-1:0]      r_input_cnt           ;
wire                   w_fwd_input_tlast     ;
wire                   w_fwd_data_tready     ;
wire                   w_fft_input_accept    ;

wire                   w_fft_m_tvalid        ;
wire [31:0]            w_fft_m_tdata         ;
wire [LOG2_N-1:0]      w_fft_m_tuser         ;
wire                   w_fft_m_tlast         ;

reg                    r_inv_a_cfg_tvalid    ;
wire                   w_inv_a_cfg_tready    ;
wire [31:0]            w_inv_a_in_tdata      ;
wire                   w_inv_a_in_tvalid     ;
wire                   w_inv_a_in_tlast      ;
wire                   w_inv_a_m_tvalid      ;
wire [31:0]            w_inv_a_m_tdata       ;
wire [LOG2_N-1:0]      w_inv_a_m_tuser       ;

reg                    r_inv_b_cfg_tvalid    ;
wire                   w_inv_b_cfg_tready    ;
wire [31:0]            w_inv_b_in_tdata      ;
wire                   w_inv_b_in_tvalid     ;
wire                   w_inv_b_in_tlast      ;
wire                   w_inv_b_m_tvalid      ;
wire [31:0]            w_inv_b_m_tdata       ;

wire [31:0]            w_cfft_inv_a_tdata    ;
wire                   w_cfft_inv_a_tvalid   ;
wire                   w_cfft_inv_a_tlast    ;
wire [31:0]            w_cfft_inv_b_tdata    ;
wire                   w_cfft_inv_b_tvalid   ;
wire                   w_cfft_inv_b_tlast    ;

wire [31:0]            w_htm_inv_a_tdata     ;
wire                   w_htm_inv_a_tvalid    ;
wire                   w_htm_inv_a_tlast     ;

wire                   w_htm_active          ;

/*********************************************************************/
/*************************** ASSIGNMENTS *****************************/

assign w_htm_active  = (i_sw == 2'b11);

assign o_org_I = (i_sw == 2'b00) ? w_shifted_I_from_pft  :
                 (i_sw == 2'b01) ? w_shifted_I_from_ewrt :
                 (i_sw == 2'b10) ? w_shifted_I_from_cfft :
                                   w_shifted_I_from_htm  ;

assign o_org_Q = (i_sw == 2'b00) ? w_shifted_Q_from_pft  :
                 (i_sw == 2'b01) ? w_shifted_Q_from_ewrt :
                 (i_sw == 2'b10) ? w_shifted_Q_from_cfft :
                                   w_shifted_Q_from_htm  ;

assign w_fwd_input_tlast  = (r_input_cnt == (N_POINTS-1));
assign w_fft_input_accept = r_data_en && w_fwd_data_tready;

assign w_inv_a_in_tdata  = w_htm_active ? w_htm_inv_a_tdata  : w_cfft_inv_a_tdata ;
assign w_inv_a_in_tvalid = w_htm_active ? w_htm_inv_a_tvalid : w_cfft_inv_a_tvalid;
assign w_inv_a_in_tlast  = w_htm_active ? w_htm_inv_a_tlast  : w_cfft_inv_a_tlast ;

assign w_inv_b_in_tdata  = w_cfft_inv_b_tdata ;
assign w_inv_b_in_tvalid = w_cfft_inv_b_tvalid;
assign w_inv_b_in_tlast  = w_cfft_inv_b_tlast ;

/*********************************************************************/
/*************************** MODULES *********************************/

method_pft method_pft_inst (
    .i_clk            (i_clk)                ,
    .i_rst_n          (i_rst_n)              ,
    .i_raw_I          (i_raw_I)              ,
    .i_raw_Q          (i_raw_Q)              ,
    .o_reg_I_from_pft (w_shifted_I_from_pft) ,
    .o_reg_Q_from_pft (w_shifted_Q_from_pft)
);

method_ewrt method_ewrt_inst (
    .i_clk             (i_clk)                ,
    .i_rst_n           (i_rst_n)              ,
    .i_raw_I           (i_raw_I)              ,
    .i_raw_Q           (i_raw_Q)              ,
    .o_reg_I_from_ewrt (w_shifted_I_from_ewrt),
    .o_reg_Q_from_ewrt (w_shifted_Q_from_ewrt)
);

method_cfft #(
    .N_POINTS (N_POINTS),
    .LOG2_N   (LOG2_N)
) method_cfft_inst (
    .i_clk             (i_clk)                ,
    .i_rst_n           (i_rst_n)              ,
    .i_fft_m_tvalid    (w_fft_m_tvalid)       ,
    .i_fft_m_tdata     (w_fft_m_tdata)        ,
    .i_fft_m_tuser     (w_fft_m_tuser)        ,
    .i_fft_m_tlast     (w_fft_m_tlast)        ,
    .o_inv_a_tdata     (w_cfft_inv_a_tdata)   ,
    .o_inv_a_tvalid    (w_cfft_inv_a_tvalid)  ,
    .o_inv_a_tlast     (w_cfft_inv_a_tlast)   ,
    .o_inv_b_tdata     (w_cfft_inv_b_tdata)   ,
    .o_inv_b_tvalid    (w_cfft_inv_b_tvalid)  ,
    .o_inv_b_tlast     (w_cfft_inv_b_tlast)   ,
    .i_inv_a_m_tvalid  (w_inv_a_m_tvalid)     ,
    .i_inv_a_m_tdata   (w_inv_a_m_tdata)      ,
    .i_inv_b_m_tvalid  (w_inv_b_m_tvalid)     ,
    .i_inv_b_m_tdata   (w_inv_b_m_tdata)      ,
    .o_reg_I_from_cfft (w_shifted_I_from_cfft),
    .o_reg_Q_from_cfft (w_shifted_Q_from_cfft)
);

method_htm #(
    .N_POINTS (N_POINTS),
    .LOG2_N   (LOG2_N)
) method_htm_inst (
    .i_clk              (i_clk)                ,
    .i_rst_n            (i_rst_n)              ,
    .i_raw_I            (i_raw_I)              ,
    .i_raw_Q            (i_raw_Q)              ,
    .i_fft_input_accept (w_fft_input_accept)   ,
    .i_fft_input_idx    (r_input_cnt)          ,
    .i_fft_m_tvalid     (w_fft_m_tvalid)       ,
    .i_fft_m_tdata      (w_fft_m_tdata)        ,
    .i_fft_m_tuser      (w_fft_m_tuser)        ,
    .i_fft_m_tlast      (w_fft_m_tlast)        ,
    .o_inv_a_tdata      (w_htm_inv_a_tdata)    ,
    .o_inv_a_tvalid     (w_htm_inv_a_tvalid)   ,
    .o_inv_a_tlast      (w_htm_inv_a_tlast)    ,
    .i_inv_a_m_tvalid   (w_inv_a_m_tvalid)     ,
    .i_inv_a_m_tdata    (w_inv_a_m_tdata)      ,
    .i_inv_a_m_tuser    (w_inv_a_m_tuser)      ,
    .o_reg_I_from_htm   (w_shifted_I_from_htm) ,
    .o_reg_Q_from_htm   (w_shifted_Q_from_htm)
);

xfft_3 fft_forward_inst (
    .aclk                 (i_clk)                       ,
    .s_axis_config_tdata  (16'h0355)                    ,
    .s_axis_config_tvalid (r_fwd_cfg_tvalid)            ,
    .s_axis_config_tready (w_fwd_cfg_tready)            ,
    .s_axis_data_tdata    ({i_raw_Q, i_raw_I})          ,
    .s_axis_data_tvalid   (r_data_en)                   ,
    .s_axis_data_tready   (w_fwd_data_tready)           ,
    .s_axis_data_tlast    (w_fwd_input_tlast)           ,
    .m_axis_data_tdata    (w_fft_m_tdata)               ,
    .m_axis_data_tuser    (w_fft_m_tuser)               ,
    .m_axis_data_tvalid   (w_fft_m_tvalid)              ,
    .m_axis_data_tlast    (w_fft_m_tlast)               ,
    .m_axis_data_tready   (1'b1)
);

xfft_3 ifft_a_inst (
    .aclk                 (i_clk)                       ,
    .s_axis_config_tdata  (16'h0000)                    ,
    .s_axis_config_tvalid (r_inv_a_cfg_tvalid)          ,
    .s_axis_config_tready (w_inv_a_cfg_tready)          ,
    .s_axis_data_tdata    (w_inv_a_in_tdata)            ,
    .s_axis_data_tvalid   (w_inv_a_in_tvalid)           ,
    .s_axis_data_tlast    (w_inv_a_in_tlast)            ,
    .m_axis_data_tdata    (w_inv_a_m_tdata)             ,
    .m_axis_data_tuser    (w_inv_a_m_tuser)             ,
    .m_axis_data_tvalid   (w_inv_a_m_tvalid)            ,
    .m_axis_data_tready   (1'b1)
);

xfft_3 ifft_b_inst (
    .aclk                 (i_clk)                       ,
    .s_axis_config_tdata  (16'h0000)                    ,
    .s_axis_config_tvalid (r_inv_b_cfg_tvalid)          ,
    .s_axis_config_tready (w_inv_b_cfg_tready)          ,
    .s_axis_data_tdata    (w_inv_b_in_tdata)            ,
    .s_axis_data_tvalid   (w_inv_b_in_tvalid)           ,
    .s_axis_data_tlast    (w_inv_b_in_tlast)            ,
    .m_axis_data_tdata    (w_inv_b_m_tdata)             ,
    .m_axis_data_tvalid   (w_inv_b_m_tvalid)            ,
    .m_axis_data_tready   (1'b1)
);

/*********************************************************************/
/*********************************************************************/

always @(posedge i_clk or negedge i_rst_n) begin
    if (~i_rst_n) begin
        r_fwd_cfg_tvalid   <= 1'b1;
        r_inv_a_cfg_tvalid <= 1'b1;
        r_inv_b_cfg_tvalid <= 1'b1;
        r_data_en          <= 1'b0;
        r_input_cnt        <= {LOG2_N{1'b0}};
    end
    else begin
        if (w_fwd_cfg_tready)   r_fwd_cfg_tvalid   <= 1'b0;
        if (w_inv_a_cfg_tready) r_inv_a_cfg_tvalid <= 1'b0;
        if (w_inv_b_cfg_tready) r_inv_b_cfg_tvalid <= 1'b0;

        if (w_fwd_cfg_tready) r_data_en <= 1'b1;

        if (w_fft_input_accept) begin
            r_input_cnt <= w_fwd_input_tlast ? {LOG2_N{1'b0}} :
                                               (r_input_cnt + 1'b1);
        end
    end
end

endmodule
