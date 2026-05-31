module method_htm #(
    parameter N_POINTS = 512,
    parameter LOG2_N   = 9
)(
    i_clk             ,
    i_rst_n           ,
    i_raw_I           ,
    i_raw_Q           ,
    i_fft_input_accept,
    i_fft_input_idx   ,
    i_fft_m_tvalid    ,
    i_fft_m_tdata     ,
    i_fft_m_tuser     ,
    i_fft_m_tlast     ,
    o_inv_a_tdata     ,
    o_inv_a_tvalid    ,
    o_inv_a_tlast     ,
    i_inv_a_m_tvalid  ,
    i_inv_a_m_tdata   ,
    i_inv_a_m_tuser   ,
    o_reg_I_from_htm  ,
    o_reg_Q_from_htm
);

/*********************************************************************/
/*************************** INPUTS **********************************/

input                     i_clk             ;
input                     i_rst_n           ;
input     signed [15:0]   i_raw_I           ;
input     signed [15:0]   i_raw_Q           ;
input                     i_fft_input_accept;
input        [LOG2_N-1:0] i_fft_input_idx   ;
input                     i_fft_m_tvalid    ;
input        [31:0]       i_fft_m_tdata     ;
input        [LOG2_N-1:0] i_fft_m_tuser     ;
input                     i_fft_m_tlast     ;
input                     i_inv_a_m_tvalid  ;
input        [31:0]       i_inv_a_m_tdata   ;
input        [LOG2_N-1:0] i_inv_a_m_tuser   ;

/*********************************************************************/
/*************************** OUTPUTS *********************************/

output    [31:0]         o_inv_a_tdata     ;
output                   o_inv_a_tvalid    ;
output                   o_inv_a_tlast     ;
output reg signed [15:0] o_reg_I_from_htm  ;
output reg signed [15:0] o_reg_Q_from_htm  ;

/*********************************************************************/
/*************************** SIGNALS *********************************/

reg  signed [15:0]      r_i_buf [0:N_POINTS-1];
reg  signed [15:0]      r_q_buf [0:N_POINTS-1];

reg  signed [15:0]      r_spec_re [0:N_POINTS-1];
reg  signed [15:0]      r_spec_im [0:N_POINTS-1];
reg                     r_spec_ready          ;

reg                     r_recon_run           ;
reg  [LOG2_N-1:0]       r_recon_cnt           ;
wire [LOG2_N-1:0]       w_k_idx               ;

reg  signed [15:0]      v_re_k, v_im_k        ;

reg  signed [15:0]      r_wh_re, r_wh_im      ;
reg                     r_wh_tvalid           ;
reg                     r_wh_tlast            ;

wire signed [15:0]      w_i_h                 ;
wire signed [15:0]      w_q_h                 ;
wire signed [15:0]      w_i_aligned           ;
wire signed [15:0]      w_q_aligned           ;

integer i;

/*********************************************************************/
/*************************** ASSIGNMENTS *****************************/

assign w_k_idx       = r_recon_cnt;

assign w_i_h         = $signed(i_inv_a_m_tdata[15:0]) ;
assign w_q_h         = $signed(i_inv_a_m_tdata[31:16]);

assign w_i_aligned   = r_i_buf[i_inv_a_m_tuser];
assign w_q_aligned   = r_q_buf[i_inv_a_m_tuser];

assign o_inv_a_tdata  = {r_wh_im, r_wh_re};
assign o_inv_a_tvalid = r_wh_tvalid;
assign o_inv_a_tlast  = r_wh_tlast;

/*********************************************************************/
/*************************** MODULES *********************************/

/*********************************************************************/
/*********************************************************************/

always @(posedge i_clk) begin
    if (i_fft_input_accept) begin
        r_i_buf[i_fft_input_idx] <= i_raw_I;
        r_q_buf[i_fft_input_idx] <= i_raw_Q;
    end
end

always @(posedge i_clk or negedge i_rst_n) begin
    if (~i_rst_n) begin
        r_spec_ready <= 1'b0;
    end
    else begin
        if (r_recon_run) r_spec_ready <= 1'b0;

        if (i_fft_m_tvalid && i_fft_m_tlast) r_spec_ready <= 1'b1;
    end
end

always @(posedge i_clk) begin
    if (i_fft_m_tvalid) begin
        r_spec_re[i_fft_m_tuser] <= $signed(i_fft_m_tdata[15:0]);
        r_spec_im[i_fft_m_tuser] <= $signed(i_fft_m_tdata[31:16]);
    end
end

always @(posedge i_clk or negedge i_rst_n) begin
    if (~i_rst_n) begin
        r_recon_run <= 1'b0;
        r_recon_cnt <= {LOG2_N{1'b0}};

        r_wh_re     <= 16'sd0;
        r_wh_im     <= 16'sd0;
        r_wh_tvalid <= 1'b0;
        r_wh_tlast  <= 1'b0;

        v_re_k      <= 16'sd0;
        v_im_k      <= 16'sd0;
    end
    else begin
        r_wh_tvalid <= 1'b0;
        r_wh_tlast  <= 1'b0;

        if (r_spec_ready && !r_recon_run) begin
            r_recon_run <= 1'b1;
            r_recon_cnt <= {LOG2_N{1'b0}};
        end

        if (r_recon_run) begin
            v_re_k = r_spec_re[w_k_idx];
            v_im_k = r_spec_im[w_k_idx];

            if (w_k_idx == {LOG2_N{1'b0}} || w_k_idx == (N_POINTS/2)) begin
                r_wh_re <= 16'sd0;
                r_wh_im <= 16'sd0;
            end
            else if (w_k_idx < (N_POINTS/2)) begin
                r_wh_re <=  v_im_k;
                r_wh_im <= -v_re_k;
            end
            else begin
                r_wh_re <= -v_im_k;
                r_wh_im <=  v_re_k;
            end

            r_wh_tvalid <= 1'b1;

            if (w_k_idx == (N_POINTS-1)) begin
                r_wh_tlast  <= 1'b1;
                r_recon_cnt <= {LOG2_N{1'b0}};
            end
            else begin
                r_recon_cnt <= r_recon_cnt + 1'b1;
            end
        end
    end
end

always @(posedge i_clk or negedge i_rst_n) begin
    if (~i_rst_n) begin
        o_reg_I_from_htm <= 16'sd0;
        o_reg_Q_from_htm <= 16'sd0;
    end
    else if (i_inv_a_m_tvalid) begin
        o_reg_I_from_htm <= w_i_h + w_q_aligned;
        o_reg_Q_from_htm <= w_i_aligned + w_q_h;
    end
end

endmodule
