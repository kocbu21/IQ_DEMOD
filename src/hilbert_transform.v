module hilbert_transform (
    i_clk       ,
    i_rst_n     ,
    i_raw_signal,
    o_shifted 
);

/*********************************************************************/
/*************************** INPUTS **********************************/

input               i_clk       ;
input               i_rst_n     ;
input signed [15:0] i_raw_signal;

/*********************************************************************/
/*************************** OUTPUTS *********************************/

output signed [15:0] o_shifted  ;

/*********************************************************************/
/*************************** SIGNALS *********************************/

reg signed [527:0] coefficients;
reg signed [527:0] shift_reg;
reg signed [31:0]  pipeline_0 [16:0];
reg signed [32:0]  pipeline_1 [8:0];
reg signed [33:0]  pipeline_2 [4:0];
reg signed [34:0]  pipeline_3 [2:0];
reg signed [35:0]  pipeline_4 [1:0];
reg signed [36:0]  pipeline_5      ;

/*********************************************************************/
/*************************** ASSIGNMENTS *****************************/

assign o_shifted = pipeline_5[29:14];

/*********************************************************************/
/*************************** MODULES *********************************/

/*********************************************************************/
/*********************************************************************/

always @(posedge i_clk, negedge i_rst_n) begin
    if(~i_rst_n)begin
        shift_reg                <= 'b0;
        coefficients [15 : 0]    <= -'d1496;
        coefficients [31 : 16]   <= -'d268;
        coefficients [47 : 32]   <= -'d296;
        coefficients [63 : 48]   <= -'d368;
        coefficients [79 : 64]   <= -'d304;
        coefficients [95 : 80]   <= -'d532;
        coefficients [111 : 96]  <= -'d294;
        coefficients [127 : 112] <= -'d783;
        coefficients [143 : 128] <= -'d262;
        coefficients [159 : 144] <= -'d1174;
        coefficients [175 : 160] <= -'d213;
        coefficients [191 : 176] <= -'d1848;
        coefficients [207 : 192] <= -'d150;
        coefficients [223 : 208] <= -'d3329;
        coefficients [239 : 224] <= -'d78;
        coefficients [255 : 240] <= -'d10380;
        coefficients [271 : 256] <=  'd0;
        coefficients [287 : 272] <=  'd10380;
        coefficients [303 : 288] <=  'd78;
        coefficients [319 : 304] <=  'd3329;
        coefficients [335 : 320] <=  'd150;
        coefficients [351 : 336] <=  'd1848;
        coefficients [367 : 352] <=  'd213;
        coefficients [383 : 368] <=  'd1174;
        coefficients [399 : 384] <=  'd262;
        coefficients [415 : 400] <=  'd783;
        coefficients [431 : 416] <=  'd294;
        coefficients [447 : 432] <=  'd532;
        coefficients [463 : 448] <=  'd304;
        coefficients [479 : 464] <=  'd368;
        coefficients [495 : 480] <=  'd296;
        coefficients [511 : 496] <=  'd268;
        coefficients [527 : 512] <=  'd1496;
        
        shift_reg [15:0]      <= 'b0;
        shift_reg [31 : 16]   <= 'b0;
        shift_reg [47 : 32]   <= 'b0;
        shift_reg [63 : 48]   <= 'b0;
        shift_reg [79 : 64]   <= 'b0;
        shift_reg [95 : 80]   <= 'b0;
        shift_reg [111 : 96]  <= 'b0;
        shift_reg [127 : 112] <= 'b0;
        shift_reg [143 : 128] <= 'b0;
        shift_reg [159 : 144] <= 'b0;
        shift_reg [175 : 160] <= 'b0;
        shift_reg [191 : 176] <= 'b0;
        shift_reg [207 : 192] <= 'b0;
        shift_reg [223 : 208] <= 'b0;
        shift_reg [239 : 224] <= 'b0;
        shift_reg [255 : 240] <= 'b0;
        shift_reg [271 : 256] <= 'b0;
        shift_reg [287 : 272] <= 'b0;
        shift_reg [303 : 288] <= 'b0;
        shift_reg [319 : 304] <= 'b0;
        shift_reg [335 : 320] <= 'b0;
        shift_reg [351 : 336] <= 'b0;
        shift_reg [367 : 352] <= 'b0;
        shift_reg [383 : 368] <= 'b0;
        shift_reg [399 : 384] <= 'b0;
        shift_reg [415 : 400] <= 'b0;
        shift_reg [431 : 416] <= 'b0;
        shift_reg [447 : 432] <= 'b0;
        shift_reg [463 : 448] <= 'b0;
        shift_reg [479 : 464] <= 'b0;
        shift_reg [495 : 480] <= 'b0;
        shift_reg [511 : 496] <= 'b0;
        shift_reg [527 : 512] <= 'b0;
        pipeline_0[0]  <= 'b0;
        pipeline_0[1]  <= 'b0;
        pipeline_0[2]  <= 'b0;
        pipeline_0[3]  <= 'b0;
        pipeline_0[4]  <= 'b0;
        pipeline_0[5]  <= 'b0;
        pipeline_0[6]  <= 'b0;
        pipeline_0[7]  <= 'b0;
        pipeline_0[8]  <= 'b0;
        pipeline_0[9]  <= 'b0;
        pipeline_0[10] <= 'b0;
        pipeline_0[11] <= 'b0;
        pipeline_0[12] <= 'b0;
        pipeline_0[13] <= 'b0;
        pipeline_0[14] <= 'b0;
        pipeline_0[15] <= 'b0;
        pipeline_0[16] <= 'b0;
        pipeline_1[0]  <= 'b0;
        pipeline_1[1]  <= 'b0;
        pipeline_1[2]  <= 'b0;
        pipeline_1[3]  <= 'b0;
        pipeline_1[4]  <= 'b0;
        pipeline_1[5]  <= 'b0;
        pipeline_1[6]  <= 'b0;
        pipeline_1[7]  <= 'b0;
        pipeline_1[8]  <= 'b0;
        pipeline_2[0]  <= 'b0;
        pipeline_2[1]  <= 'b0;
        pipeline_2[2]  <= 'b0;
        pipeline_2[3]  <= 'b0;
        pipeline_2[4]  <= 'b0;
        pipeline_3[0]  <= 'b0;
        pipeline_3[1]  <= 'b0;
        pipeline_3[2]  <= 'b0;
        pipeline_4[0]  <= 'b0;
        pipeline_4[1]  <= 'b0;
        pipeline_5     <= 'b0;
    end
    else begin
        shift_reg [15:0]      <= i_raw_signal;
        shift_reg [31 : 16]   <= shift_reg [15 : 0]   ;
        shift_reg [47 : 32]   <= shift_reg [31 : 16]  ;
        shift_reg [63 : 48]   <= shift_reg [47 : 32]  ;
        shift_reg [79 : 64]   <= shift_reg [63 : 48]  ;
        shift_reg [95 : 80]   <= shift_reg [79 : 64]  ;
        shift_reg [111 : 96]  <= shift_reg [95 : 80]  ;
        shift_reg [127 : 112] <= shift_reg [111 : 96] ;
        shift_reg [143 : 128] <= shift_reg [127 : 112];
        shift_reg [159 : 144] <= shift_reg [143 : 128];
        shift_reg [175 : 160] <= shift_reg [159 : 144];
        shift_reg [191 : 176] <= shift_reg [175 : 160];
        shift_reg [207 : 192] <= shift_reg [191 : 176];
        shift_reg [223 : 208] <= shift_reg [207 : 192];
        shift_reg [239 : 224] <= shift_reg [223 : 208];
        shift_reg [255 : 240] <= shift_reg [239 : 224];
        shift_reg [271 : 256] <= shift_reg [255 : 240];
        shift_reg [287 : 272] <= shift_reg [271 : 256];
        shift_reg [303 : 288] <= shift_reg [287 : 272];
        shift_reg [319 : 304] <= shift_reg [303 : 288];
        shift_reg [335 : 320] <= shift_reg [319 : 304];
        shift_reg [351 : 336] <= shift_reg [335 : 320];
        shift_reg [367 : 352] <= shift_reg [351 : 336];
        shift_reg [383 : 368] <= shift_reg [367 : 352];
        shift_reg [399 : 384] <= shift_reg [383 : 368];
        shift_reg [415 : 400] <= shift_reg [399 : 384];
        shift_reg [431 : 416] <= shift_reg [415 : 400];
        shift_reg [447 : 432] <= shift_reg [431 : 416];
        shift_reg [463 : 448] <= shift_reg [447 : 432];
        shift_reg [479 : 464] <= shift_reg [463 : 448];
        shift_reg [495 : 480] <= shift_reg [479 : 464];
        shift_reg [511 : 496] <= shift_reg [495 : 480];
        shift_reg [527 : 512] <= shift_reg [511 : 496];

        pipeline_0[0]  <= $signed(shift_reg[15:0])     * $signed(coefficients[15:0])     + $signed(shift_reg[31:16])    * $signed(coefficients[31:16]);
        pipeline_0[1]  <= $signed(shift_reg[47:32])    * $signed(coefficients[47:32])    + $signed(shift_reg[63:48])    * $signed(coefficients[63:48]);
        pipeline_0[2]  <= $signed(shift_reg[79:64])    * $signed(coefficients[79:64])    + $signed(shift_reg[95:80])    * $signed(coefficients[95:80]);
        pipeline_0[3]  <= $signed(shift_reg[111:96])   * $signed(coefficients[111:96])   + $signed(shift_reg[127:112])  * $signed(coefficients[127:112]);
        pipeline_0[4]  <= $signed(shift_reg[143:128])  * $signed(coefficients[143:128])  + $signed(shift_reg[159:144])  * $signed(coefficients[159:144]);
        pipeline_0[5]  <= $signed(shift_reg[175:160])  * $signed(coefficients[175:160])  + $signed(shift_reg[191:176])  * $signed(coefficients[191:176]);
        pipeline_0[6]  <= $signed(shift_reg[207:192])  * $signed(coefficients[207:192])  + $signed(shift_reg[223:208])  * $signed(coefficients[223:208]);
        pipeline_0[7]  <= $signed(shift_reg[239:224])  * $signed(coefficients[239:224])  + $signed(shift_reg[255:240])  * $signed(coefficients[255:240]);
        pipeline_0[8]  <= $signed(shift_reg[271:256])  * $signed(coefficients[271:256])  + $signed(shift_reg[287:272])  * $signed(coefficients[287:272]);
        pipeline_0[9]  <= $signed(shift_reg[303:288])  * $signed(coefficients[303:288])  + $signed(shift_reg[319:304])  * $signed(coefficients[319:304]);
        pipeline_0[10] <= $signed(shift_reg[335:320])  * $signed(coefficients[335:320])  + $signed(shift_reg[351:336])  * $signed(coefficients[351:336]);
        pipeline_0[11] <= $signed(shift_reg[367:352])  * $signed(coefficients[367:352])  + $signed(shift_reg[383:368])  * $signed(coefficients[383:368]);
        pipeline_0[12] <= $signed(shift_reg[399:384])  * $signed(coefficients[399:384])  + $signed(shift_reg[415:400])  * $signed(coefficients[415:400]);
        pipeline_0[13] <= $signed(shift_reg[431:416])  * $signed(coefficients[431:416])  + $signed(shift_reg[447:432])  * $signed(coefficients[447:432]);
        pipeline_0[14] <= $signed(shift_reg[463:448])  * $signed(coefficients[463:448])  + $signed(shift_reg[479:464])  * $signed(coefficients[479:464]);
        pipeline_0[15] <= $signed(shift_reg[495:480])  * $signed(coefficients[495:480])  + $signed(shift_reg[511:496])  * $signed(coefficients[511:496]);
        pipeline_0[16] <= $signed(shift_reg[527:512])  * $signed(coefficients[527:512]);

        pipeline_1[0] <= pipeline_0[0]  + pipeline_0[1];
        pipeline_1[1] <= pipeline_0[2]  + pipeline_0[3];
        pipeline_1[2] <= pipeline_0[4]  + pipeline_0[5];
        pipeline_1[3] <= pipeline_0[6]  + pipeline_0[7];
        pipeline_1[4] <= pipeline_0[8]  + pipeline_0[9];
        pipeline_1[5] <= pipeline_0[10] + pipeline_0[11];
        pipeline_1[6] <= pipeline_0[12] + pipeline_0[13];
        pipeline_1[7] <= pipeline_0[14] + pipeline_0[15];
        pipeline_1[8] <= pipeline_0[16];

        pipeline_2[0] <= pipeline_1[0] + pipeline_1[1];
        pipeline_2[1] <= pipeline_1[2] + pipeline_1[3];
        pipeline_2[2] <= pipeline_1[4] + pipeline_1[5];
        pipeline_2[3] <= pipeline_1[6] + pipeline_1[7];
        pipeline_2[4] <= pipeline_1[8];

        pipeline_3[0] <= pipeline_2[0] + pipeline_2[1];
        pipeline_3[1] <= pipeline_2[2] + pipeline_2[3];
        pipeline_3[2] <= pipeline_2[4];

        pipeline_4[0] <= pipeline_3[0] + pipeline_3[1];
        pipeline_4[1] <= pipeline_3[2];

        pipeline_5 <= pipeline_4[0] + pipeline_4[1]; 
    end
end

endmodule