module method_pft (
    i_clk           ,
    i_rst_n         ,
    i_raw_I         ,
    i_raw_Q         ,
    o_reg_I_from_pft,
    o_reg_Q_from_pft    
);

/*********************************************************************/
/*************************** INPUTS **********************************/

input                   i_clk       ;
input                   i_rst_n     ;
input     signed [15:0] i_raw_I     ;
input     signed [15:0] i_raw_Q     ;

/*********************************************************************/
/*************************** OUTPUTS *********************************/

output reg signed [15:0] o_reg_I_from_pft     ;
output reg signed [15:0] o_reg_Q_from_pft     ;

/*********************************************************************/
/*************************** SIGNALS *********************************/

reg  signed [15:0] reg_I_from_pft      ;
reg  signed [15:0] reg_Q_from_pft      ;
reg  signed [15:0] shift_reg [22:0]    ;
wire signed [15:0] w_shifted_I         ;

/*********************************************************************/
/*************************** ASSIGNMENTS *****************************/

/*********************************************************************/
/*************************** MODULES *********************************/

hilbert_transform hilbert_transform_inst
(
    .i_clk               (i_clk)        ,
    .i_rst_n             (i_rst_n)      ,
    .i_raw_signal        (i_raw_I)      ,
    .o_shifted           (w_shifted_I)
);

/*********************************************************************/
/*********************************************************************/ 

always @(posedge i_clk, negedge i_rst_n) begin
    if(~i_rst_n) begin
        reg_I_from_pft   <= 'b0;
        reg_Q_from_pft   <= 'b0;
        o_reg_I_from_pft <= 'b0;
        o_reg_Q_from_pft <= 'b0;

        shift_reg[0]     <= 'b0;
        shift_reg[1]     <= 'b0;
        shift_reg[2]     <= 'b0;
        shift_reg[3]     <= 'b0;
        shift_reg[4]     <= 'b0;
        shift_reg[5]     <= 'b0;
        shift_reg[6]     <= 'b0;
        shift_reg[7]     <= 'b0;
        shift_reg[8]     <= 'b0;
        shift_reg[9]     <= 'b0;
        shift_reg[10]    <= 'b0;
        shift_reg[11]    <= 'b0;
        shift_reg[12]    <= 'b0;
        shift_reg[13]    <= 'b0;
        shift_reg[14]    <= 'b0;
        shift_reg[15]    <= 'b0;
        shift_reg[16]    <= 'b0;
        shift_reg[17]    <= 'b0;
        shift_reg[18]    <= 'b0;
        shift_reg[19]    <= 'b0;
        shift_reg[20]    <= 'b0;
        shift_reg[21]    <= 'b0;
        shift_reg[22]    <= 'b0;
    end
    else begin
        reg_I_from_pft <= w_shifted_I;
        reg_Q_from_pft <= shift_reg[22];

        o_reg_I_from_pft <= reg_Q_from_pft - reg_I_from_pft;
        o_reg_Q_from_pft <= reg_Q_from_pft + reg_I_from_pft;

        shift_reg[0]  <= i_raw_Q       ;
        shift_reg[1]  <= shift_reg[0]  ;
        shift_reg[2]  <= shift_reg[1]  ;
        shift_reg[3]  <= shift_reg[2]  ;
        shift_reg[4]  <= shift_reg[3]  ;
        shift_reg[5]  <= shift_reg[4]  ;
        shift_reg[6]  <= shift_reg[5]  ;
        shift_reg[7]  <= shift_reg[6]  ;
        shift_reg[8]  <= shift_reg[7]  ;
        shift_reg[9]  <= shift_reg[8]  ;
        shift_reg[10] <= shift_reg[9]  ;
        shift_reg[11] <= shift_reg[10] ;
        shift_reg[12] <= shift_reg[11] ;
        shift_reg[13] <= shift_reg[12] ;
        shift_reg[14] <= shift_reg[13] ;
        shift_reg[15] <= shift_reg[14] ;
        shift_reg[16] <= shift_reg[15] ;
        shift_reg[17] <= shift_reg[16] ;
        shift_reg[18] <= shift_reg[17] ;
        shift_reg[19] <= shift_reg[18] ;
        shift_reg[20] <= shift_reg[19] ;
        shift_reg[21] <= shift_reg[20] ;
        shift_reg[22] <= shift_reg[21] ;

    end
end

endmodule