//-----------------------------------------------------------------------------
//Date               : 20200828
//Version            : v1.1
//development board  : PG2L100RD01_A0
//Purpose            : ADC_temp DEMO
//-----------------------------------------------------------------------------
module ADC(
//    input        VA       ,        
    input [31:0] VAUX     ,         // auxiliary channel inputs
    input        PCLK     ,         // APB clock£¨1M~100M£©
    input [7:0]  PADDR    ,         // status register address
    input        PSEL     ,         // operation enable
    input        PENABLE  ,         // 
    input        PWRITE   ,         // write enable
    input        RST_N    ,         // 
    input        CONVST   ,         // active control
    input        LOADSC_N ,         // load flag
    output       PREADY   ,         // JTAG operation flag
	  // output[15:0] PDATA    ,
    inout [15:0] PDATA    ,         // APB data
    output       OVER_TEMP,         // OT
    output       LOGIC_DONE_A,      // ADC status register refresh
    output       LOGIC_DONE_B,      // ADC status register refresh
    output       ADC_CLK_OUT,       // ADC work clock to SRB
    output       DMODIFIED,         // control register modified flag
    output [4:0] ALARM,              // alarm
    output  wire prdata_keep
);

//wire [7:0]  PADDR;
//wire [15:0] PDATA;

wire [15:0] pwdata;
wire [15:0] prdata  /* synthesis syn_keep = 1 */;

parameter  CREG_00H =16'b1011_0000_0011_1111;       //PD=10 PCLK(NOT OSC_CLK) SEQ=1 RDATA=0 ALARM[4:0]='hF OT=1
parameter  CREG_01H =16'b1100_0000_0000_0000;       //CAL=00(not used) AVG=00(average=1) DIV=4£¨osc_clk=52M£©
parameter  CREG_02H =16'b0000_0000_0000_1001;       //VREF=0(on-chip BG) E_B_VPN=0 
parameter  CREG_31H =14'b0000_0000_0000_0000;
parameter  CREG_03H =16'b0100_0000_0111_1100;       //ADC_A VP/VN temp/voltage enable
parameter  CREG_04H =16'b0000_0000_0000_0000;
parameter  CREG_0AH =16'b0000_0000_0000_0000;
parameter  CREG_05H =16'b0100_0000_0000_0000;       //Vp/Vn [14]BIPOLAR
parameter  CREG_06H =16'b0000_0000_0000_0000;
parameter  CREG_0CH =16'b0000_0000_0000_0000;
parameter  CREG_07H =16'b0000_0000_0000_0000;   //average enable
parameter  CREG_08H =16'b0000_0000_0000_0000;
parameter  CREG_0EH =16'b0000_0000_0000_0000;
parameter  CREG_20H =12'b0000_0000_0000;           //TEMP_SENSOR_HIGH
parameter  CREG_21H =12'b0000_0000_0000;           //TEMP_SENSOR_LOW
parameter  CREG_22H =12'b0000_0000_0000;           //VCC_HIGH
parameter  CREG_23H =12'b0000_0000_0000;           //VCC_LOW
parameter  CREG_24H =12'b0000_0000_0000;           //VCCA_HIGH
parameter  CREG_25H =12'b0000_0000_0000;           //VCCA_LOW
parameter  CREG_26H =12'b0000_0000_0000;           //VCC_DRM_HIGH
parameter  CREG_27H =12'b0000_0000_0000;           //VCC_DRM_LOW
parameter  CREG_28H =12'b0000_0000_0000;           //VCC_CRAM_HIGH
parameter  CREG_29H =12'b0000_0000_0000;           //VCC_CRAM_LOW
parameter  CREG_2AH =12'b1100_1100_0010;           //OVER_TEMP_LIMIT 'hCC2;125
parameter  CREG_2BH =12'b1010_0101_1011;           //OVER_TEMP_RESET 'hA5B;50

assign PDATA  = PWRITE ? 16'hz : prdata    ;
assign pwdata = PWRITE ? PDATA : 16'hFFFF  ;

GTP_ADC_E2  #( 
                    .CREG_00H (CREG_00H), 
                    .CREG_01H (CREG_01H),
                    .CREG_02H (CREG_02H),
                    .CREG_31H (CREG_31H),
                    .CREG_03H (CREG_03H),
                    .CREG_04H (CREG_04H),
                    .CREG_0AH (CREG_0AH),
                    .CREG_05H (CREG_05H),
                    .CREG_06H (CREG_06H),
                    .CREG_0CH (CREG_0CH),
                    .CREG_07H (CREG_07H),
                    .CREG_08H (CREG_08H),
                    .CREG_0EH (CREG_0EH),
                    .CREG_20H (CREG_20H),
                    .CREG_21H (CREG_21H),
                    .CREG_22H (CREG_22H),
                    .CREG_23H (CREG_23H),
                    .CREG_24H (CREG_24H),
                    .CREG_25H (CREG_25H),
                    .CREG_26H (CREG_26H),
                    .CREG_27H (CREG_27H),
                    .CREG_28H (CREG_28H),
                    .CREG_29H (CREG_29H),
                    .CREG_2AH (CREG_2AH),
                    .CREG_2BH (CREG_2BH)
                  ) 
XADC     
(

 	    //--------------input---------------// 
//            .VA    (VA  ),        //VAADC_P
            .VAUX  (VAUX),        //VAAP,
            .RST_N (RST_N),
            .CONVST(CONVST),
            .LOADSC_N(1'b1),
//APB
            .DCLK  (PCLK), 
            .DADDR (PADDR), 
            .DEN   (PSEL),	 
            .SECEN (PENABLE),	 
            .DWE   (PWRITE),	 
            .DI    (pwdata),	 
        //-------------output ---------------//     
            .DO        (prdata),     
            .DRDY      (PREADY),
            .OVER_TEMP (OVER_TEMP)         ,
            .LOGIC_DONE_A (LOGIC_DONE_A)   ,
            .LOGIC_DONE_B (LOGIC_DONE_B)   ,
            .ADC_CLK_OUT  (ADC_CLK_OUT)    ,
            .DMODIFIED    (DMODIFIED)      , 
            .ALARM        (ALARM)


) /* synthesis syn_noprune = 1 */; 

assign prdata_keep = &prdata;

endmodule
