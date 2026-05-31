module lpf_fir (
    i_clk      ,
    i_rst_n    ,
    i_signal   ,
    o_filtered
);

/*********************************************************************/
/*************************** INPUTS **********************************/

input               i_clk    ;
input               i_rst_n  ;
input signed [15:0] i_signal ;

/*********************************************************************/
/*************************** OUTPUTS *********************************/

output signed [15:0] o_filtered ;

/*********************************************************************/
/*************************** SIGNALS *********************************/

reg  signed [15:0] shift_reg [0:64] ;
wire signed [15:0] coeff     [0:64] ;

reg signed [31:0] pipe0 [0:32] ;
reg signed [32:0] pipe1 [0:16] ;
reg signed [33:0] pipe2 [0:8]  ;
reg signed [34:0] pipe3 [0:4]  ;
reg signed [35:0] pipe4 [0:2]  ;
reg signed [36:0] pipe5 [0:1]  ;
reg signed [37:0] pipe6        ;

integer i;

/*********************************************************************/
/*************************** ASSIGNMENTS *****************************/

assign o_filtered = pipe6[30:15];

assign coeff[0]  =  16'sd0   ;     assign coeff[1]  = -16'sd14  ;
assign coeff[2]  =  16'sd0   ;     assign coeff[3]  =  16'sd18  ;
assign coeff[4]  =  16'sd0   ;     assign coeff[5]  = -16'sd26  ;
assign coeff[6]  =  16'sd0   ;     assign coeff[7]  =  16'sd39  ;
assign coeff[8]  =  16'sd0   ;     assign coeff[9]  = -16'sd56  ;
assign coeff[10] =  16'sd0   ;     assign coeff[11] =  16'sd80  ;
assign coeff[12] =  16'sd0   ;     assign coeff[13] = -16'sd112 ;
assign coeff[14] =  16'sd0   ;     assign coeff[15] =  16'sd152 ;
assign coeff[16] =  16'sd0   ;     assign coeff[17] = -16'sd204 ;
assign coeff[18] =  16'sd0   ;     assign coeff[19] =  16'sd270 ;
assign coeff[20] =  16'sd0   ;     assign coeff[21] = -16'sd359 ;
assign coeff[22] =  16'sd0   ;     assign coeff[23] =  16'sd482 ;
assign coeff[24] =  16'sd0   ;     assign coeff[25] = -16'sd668 ;
assign coeff[26] =  16'sd0   ;     assign coeff[27] =  16'sd987 ;
assign coeff[28] =  16'sd0   ;     assign coeff[29] = -16'sd1705;
assign coeff[30] =  16'sd0   ;     assign coeff[31] =  16'sd5208;
assign coeff[32] =  16'sd8198;
assign coeff[33] =  16'sd5208;     assign coeff[34] =  16'sd0   ;
assign coeff[35] = -16'sd1705;     assign coeff[36] =  16'sd0   ;
assign coeff[37] =  16'sd987 ;     assign coeff[38] =  16'sd0   ;
assign coeff[39] = -16'sd668 ;     assign coeff[40] =  16'sd0   ;
assign coeff[41] =  16'sd482 ;     assign coeff[42] =  16'sd0   ;
assign coeff[43] = -16'sd359 ;     assign coeff[44] =  16'sd0   ;
assign coeff[45] =  16'sd270 ;     assign coeff[46] =  16'sd0   ;
assign coeff[47] = -16'sd204 ;     assign coeff[48] =  16'sd0   ;
assign coeff[49] =  16'sd152 ;     assign coeff[50] =  16'sd0   ;
assign coeff[51] = -16'sd112 ;     assign coeff[52] =  16'sd0   ;
assign coeff[53] =  16'sd80  ;     assign coeff[54] =  16'sd0   ;
assign coeff[55] = -16'sd56  ;     assign coeff[56] =  16'sd0   ;
assign coeff[57] =  16'sd39  ;     assign coeff[58] =  16'sd0   ;
assign coeff[59] = -16'sd26  ;     assign coeff[60] =  16'sd0   ;
assign coeff[61] =  16'sd18  ;     assign coeff[62] =  16'sd0   ;
assign coeff[63] = -16'sd14  ;     assign coeff[64] =  16'sd0   ;

/*********************************************************************/
/*************************** MODULES *********************************/

/*********************************************************************/
/*********************************************************************/

always @(posedge i_clk or negedge i_rst_n) begin
    if (~i_rst_n) begin
        for (i = 0; i < 65; i = i + 1) shift_reg[i] <= 16'sd0;
        for (i = 0; i < 33; i = i + 1) pipe0[i] <= 32'sd0;
        for (i = 0; i < 17; i = i + 1) pipe1[i] <= 33'sd0;
        for (i = 0; i < 9;  i = i + 1) pipe2[i] <= 34'sd0;
        for (i = 0; i < 5;  i = i + 1) pipe3[i] <= 35'sd0;
        for (i = 0; i < 3;  i = i + 1) pipe4[i] <= 36'sd0;
        for (i = 0; i < 2;  i = i + 1) pipe5[i] <= 37'sd0;
        pipe6 <= 38'sd0;
    end
    else begin
        shift_reg[0] <= i_signal;
        for (i = 1; i < 65; i = i + 1) begin
            shift_reg[i] <= shift_reg[i-1];
        end

        for (i = 0; i < 32; i = i + 1) begin
            pipe0[i] <= $signed(shift_reg[2*i])   * $signed(coeff[2*i]) +
                        $signed(shift_reg[2*i+1]) * $signed(coeff[2*i+1]);
        end
        pipe0[32] <= $signed(shift_reg[64]) * $signed(coeff[64]);

        for (i = 0; i < 16; i = i + 1) begin
            pipe1[i] <= pipe0[2*i] + pipe0[2*i+1];
        end
        pipe1[16] <= pipe0[32];

        for (i = 0; i < 8; i = i + 1) begin
            pipe2[i] <= pipe1[2*i] + pipe1[2*i+1];
        end
        pipe2[8] <= pipe1[16];

        for (i = 0; i < 4; i = i + 1) begin
            pipe3[i] <= pipe2[2*i] + pipe2[2*i+1];
        end
        pipe3[4] <= pipe2[8];

        for (i = 0; i < 2; i = i + 1) begin
            pipe4[i] <= pipe3[2*i] + pipe3[2*i+1];
        end
        pipe4[2] <= pipe3[4];

        pipe5[0] <= pipe4[0] + pipe4[1];
        pipe5[1] <= pipe4[2];

        pipe6 <= pipe5[0] + pipe5[1];
    end
end

endmodule
