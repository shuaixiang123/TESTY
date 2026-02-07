//-----------------------------------------------------------------------------
//Date               : 20200828
//Version            : v1.1
//development board  : PG2L100RD01_A0
//Purpose            : ADC_temp DEMO
//-----------------------------------------------------------------------------
module adc_ctrl_demo(
input                  clk,
input                  rst_n,

inout                  sda,
output                 scl,
output      [15:0]     pdata,
output reg             over_temp_r,
output reg             logic_done_a_r,
output reg             logic_done_b_r,
output reg             adc_clk_out_r,
output reg             dmodified_r,
output reg  [5:0]     alarm_r,
output reg  [11:0]      tem_data_r,
//output reg             data_valid_r 
output wire debug_sig
);

reg [7:0]  cnt;
reg        sel;

reg             pulse;

wire            over_temp;
wire            logic_done_a;
wire            logic_done_b;
wire            adc_clk_out;
wire            dmodified;
wire [5:0]     alarm;
wire [7:0]      tem_data_d1;
wire            data_valid_d1;


reg             over_temp_r;
reg             logic_done_a_r;
reg             logic_done_b_r;
reg             adc_clk_out_r;
reg             dmodified_r;
reg  [5:0]      alarm_r;
reg  [11:0]      tem_data_r/*synthesis PAP_MARK_DEBUG=“1”*/;
reg             data_valid_r ;
reg             data_valid_r ;
wire  [15:0]     pdata/*synthesis PAP_MARK_DEBUG=“1”*/;
wire prdata_keep;

always@ (posedge clk or negedge rst_n)
begin
    if(!rst_n)      cnt <= 8'd0;
    else            cnt <= cnt + 1'b1;

    if(!rst_n)      sel <= 1'b0;
    else if(&cnt)   sel <= 1'b1;
    else            sel <= 1'b0;
    
    if(!rst_n)      pulse <= 1'b0;
    else if(sel)    pulse <= 1'b1;
    else            pulse <= pulse;
end

always@ (posedge clk)
begin
    over_temp_r <= over_temp;
    logic_done_a_r <= logic_done_a;
    logic_done_b_r <= logic_done_b;
    adc_clk_out_r <= adc_clk_out;
    dmodified_r <= dmodified;
    alarm_r <= alarm;
    data_valid_r <= data_valid_d1;
    tem_data_r <= pdata[15:4];
    
end


ADC ADC_inst (
    .VAUX           (    ),         // input     auxiliary channel inputs
    .PCLK           ( clk   ),         // input     APB clock（1M~100M）
    .PADDR          ( 8'h40 ),         // input     status register address
    .PSEL           ( sel   ),         // input     operation enable
    .PENABLE        ( sel   ),         //
    .PWRITE         ( 1'b0  ),         // input     write enable
    .RST_N          ( rst_n ),         // 
    .CONVST         ( pulse ),         // input     active control
    .LOADSC_N       (   ),         // input     load flag
    .PREADY         (   ),         // output    JTAG operation flag
    .PDATA          ( pdata         ),         // inout     APB data
    .OVER_TEMP      ( over_temp     ),         // output    OT
    .LOGIC_DONE_A   ( logic_done_a  ),         // output    ADC status register refresh
    .LOGIC_DONE_B   ( logic_done_b  ),         // output    ADC status register refresh
    .ADC_CLK_OUT    ( adc_clk_out   ),         // output    ADC work clock to SRB
    .DMODIFIED      ( dmodified     ),         // output    control register modified flag
    .ALARM          ( alarm         ),          // output    alarm
    .prdata_keep    ( prdata_keep   )
);


assign debug_sig = prdata_keep | sel | (&tem_data_r) ;

endmodule
