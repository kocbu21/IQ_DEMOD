module method_cfft #(
    parameter N_POINTS = 512,
    parameter LOG2_N   = 9
)(
    i_clk             ,
    i_rst_n           ,
    i_fft_m_tvalid    ,
    i_fft_m_tdata     ,
    i_fft_m_tuser     ,
    i_fft_m_tlast     ,
    o_inv_a_tdata     ,
    o_inv_a_tvalid    ,
    o_inv_a_tlast     ,
    o_inv_b_tdata     ,
    o_inv_b_tvalid    ,
    o_inv_b_tlast     ,
    i_inv_a_m_tvalid  ,
    i_inv_a_m_tdata   ,
    i_inv_b_m_tvalid  ,
    i_inv_b_m_tdata   ,
    o_reg_I_from_cfft ,
    o_reg_Q_from_cfft
);

/*********************************************************************/
/*************************** INPUTS **********************************/

input                     i_clk             ;
input                     i_rst_n           ;
input                     i_fft_m_tvalid    ;
input        [31:0]       i_fft_m_tdata     ;
input        [LOG2_N-1:0] i_fft_m_tuser     ;
input                     i_fft_m_tlast     ;
input                     i_inv_a_m_tvalid  ;
input        [31:0]       i_inv_a_m_tdata   ;
input                     i_inv_b_m_tvalid  ;
input        [31:0]       i_inv_b_m_tdata   ;

/*********************************************************************/
/*************************** OUTPUTS *********************************/

output    [31:0]         o_inv_a_tdata     ;
output                   o_inv_a_tvalid    ;
output                   o_inv_a_tlast     ;
output    [31:0]         o_inv_b_tdata     ;
output                   o_inv_b_tvalid    ;
output                   o_inv_b_tlast     ;
output reg signed [15:0] o_reg_I_from_cfft ;
output reg signed [15:0] o_reg_Q_from_cfft ;

/*********************************************************************/
/*************************** SIGNALS *********************************/

reg  signed [15:0]      r_spec_re [0:N_POINTS-1];
reg  signed [15:0]      r_spec_im [0:N_POINTS-1];
reg                     r_spec_ready          ;

reg                     r_recon_run           ;
reg  [LOG2_N-1:0]       r_recon_cnt           ;
wire [LOG2_N-1:0]       w_k_idx               ;
wire [LOG2_N-1:0]       w_k_mirror            ;

reg  signed [15:0]      v_re_k , v_im_k       ;
reg  signed [15:0]      v_re_mk, v_im_mk      ;

reg  signed [15:0]      r_fwd_re , r_fwd_im   ;
reg                     r_fwd_tvalid          ;
reg                     r_fwd_tlast           ;

reg  signed [15:0]      r_rev_re , r_rev_im   ;
reg                     r_rev_tvalid          ;
reg                     r_rev_tlast           ;

integer i;

/*********************************************************************/
/*************************** ASSIGNMENTS *****************************/

assign w_k_idx       = r_recon_cnt;
assign w_k_mirror    = (w_k_idx == {LOG2_N{1'b0}}) ?
                       {LOG2_N{1'b0}} :
                       (N_POINTS[LOG2_N-1:0] - w_k_idx);

assign o_inv_a_tdata  = {r_fwd_im, r_fwd_re};
assign o_inv_a_tvalid = r_fwd_tvalid;
assign o_inv_a_tlast  = r_fwd_tlast;

assign o_inv_b_tdata  = {r_rev_im, r_rev_re};
assign o_inv_b_tvalid = r_rev_tvalid;
assign o_inv_b_tlast  = r_rev_tlast;

/*********************************************************************/
/*************************** MODULES *********************************/

/*********************************************************************/
/*********************************************************************/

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
        r_recon_run  <= 1'b0;
        r_recon_cnt  <= {LOG2_N{1'b0}};

        r_fwd_re     <= 16'sd0;
        r_fwd_im     <= 16'sd0;
        r_fwd_tvalid <= 1'b0;
        r_fwd_tlast  <= 1'b0;

        r_rev_re     <= 16'sd0;
        r_rev_im     <= 16'sd0;
        r_rev_tvalid <= 1'b0;
        r_rev_tlast  <= 1'b0;

        v_re_k       <= 16'sd0;
        v_im_k       <= 16'sd0;
        v_re_mk      <= 16'sd0;
        v_im_mk      <= 16'sd0;
    end
    else begin
        r_fwd_tvalid <= 1'b0;
        r_rev_tvalid <= 1'b0;
        r_fwd_tlast  <= 1'b0;
        r_rev_tlast  <= 1'b0;

        if (r_spec_ready && !r_recon_run) begin
            r_recon_run <= 1'b1;
            r_recon_cnt <= {LOG2_N{1'b0}};
        end

        if (r_recon_run) begin
            v_re_k  = r_spec_re[w_k_idx];
            v_im_k  = r_spec_im[w_k_idx];
            v_re_mk = r_spec_re[w_k_mirror];
            v_im_mk = r_spec_im[w_k_mirror];

            if (w_k_idx == {LOG2_N{1'b0}} || w_k_idx == (N_POINTS/2)) begin
                r_fwd_re <= 16'sd0;
                r_fwd_im <= 16'sd0;
            end
            else if (w_k_idx < (N_POINTS/2)) begin
                r_fwd_re <= v_re_k >>> 1;
                r_fwd_im <= v_im_k >>> 1;
            end
            else begin
                r_fwd_re <=  v_re_mk;
                r_fwd_im <= -v_im_mk;
            end

            if (w_k_idx == {LOG2_N{1'b0}} || w_k_idx == (N_POINTS/2)) begin
                r_rev_re <= 16'sd0;
                r_rev_im <= 16'sd0;
            end
            else if (w_k_idx < (N_POINTS/2)) begin
                r_rev_re <= v_im_mk >>> 1;
                r_rev_im <= v_re_mk >>> 1;
            end
            else begin
                r_rev_re <=  v_im_k >>> 1;
                r_rev_im <= -v_re_k >>> 1;
            end

            r_fwd_tvalid <= 1'b1;
            r_rev_tvalid <= 1'b1;

            if (w_k_idx == (N_POINTS-1)) begin
                r_fwd_tlast <= 1'b1;
                r_rev_tlast <= 1'b1;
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
        o_reg_I_from_cfft <= 16'sd0;
        o_reg_Q_from_cfft <= 16'sd0;
    end
    else begin
        if (i_inv_a_m_tvalid) o_reg_I_from_cfft <= $signed(i_inv_a_m_tdata[15:0]);
        if (i_inv_b_m_tvalid) o_reg_Q_from_cfft <= $signed(i_inv_b_m_tdata[15:0]);
    end
end

endmodule
