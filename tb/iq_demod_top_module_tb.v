`timescale 1ns / 1ps

module iq_demod_top_module_tb ();

reg          i_clk    ;
reg          i_rst_n  ;
reg  [1:0]   i_sw     ;
wire signed [15:0] o_org_I  ;
wire signed [15:0] o_org_Q  ;

iq_demod_top_module dut (
    .i_clk      (i_clk)       ,
    .i_rst_n    (i_rst_n)     ,
    .i_sw       (i_sw)        ,
    .o_org_I    (o_org_I)     ,
    .o_org_Q    (o_org_Q)
);

always #31250 i_clk = ~i_clk;

integer fp;
integer sample_idx;

initial begin
    i_clk      = 1'b0;
    i_rst_n    = 1'b0;
    i_sw       = 2'b00;
    sample_idx = 0;

    fp = $fopen("sim_dump.txt", "w");
    $fdisplay(fp, "# idx  sw  iI  iQ  oI  oQ");

    #62500       i_rst_n = 1'b1;
    #200_000_000 i_sw    = 2'b01;
    #200_000_000 i_sw    = 2'b10;
    #200_000_000 i_sw    = 2'b11;
    #200_000_000;

    $fclose(fp);
    $finish;
end

always @(posedge i_clk) begin
    if (i_rst_n) begin
        $fdisplay(fp, "%0d %0d %0d %0d %0d %0d",
                  sample_idx,
                  i_sw,
                  $signed(dut.demod_signal_mem_inst.o_raw_I),
                  $signed(dut.demod_signal_mem_inst.o_raw_Q),
                  $signed(o_org_I),
                  $signed(o_org_Q));
        sample_idx = sample_idx + 1;
    end
end

endmodule
