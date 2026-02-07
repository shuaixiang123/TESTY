//////////////////////////////////////////////////////////////////////////////
//
// Copyright (c) 2016 PANGO MICROSYSTEMS, INC
// ALL RIGHTS RESERVED.
//
// THE SOURCE CODE CONTAINED HEREIN IS PROPRIETARY TO PANGO MICROSYSTEMS, INC.
// IT SHALL NOT BE REPRODUCED OR DISCLOSED IN WHOLE OR IN PART OR USED BY
// PARTIES WITHOUT WRITTEN AUTHORIZATION FROM THE OWNER.
//
//////////////////////////////////////////////////////////////////////////////
//
// Library: General technology primitive
// Filename: GTP_ADC_E2.v
//
// Functional description: ADC_E2
//
// Parameter description:
//
// Port description:
//
// Revision:
//
//////////////////////////////////////////////////////////////////////////////
`timescale 1 ns / 1 ps



module GTP_ADC_E2
#(
    parameter [15:0] CREG_00H = 16'h903F,
    parameter [15:0] CREG_01H = 16'hC83F,
    parameter [15:0] CREG_02H = 16'h0009,
    parameter [13:0] CREG_31H = 14'h0000,
    parameter [15:0] CREG_03H = 16'h0000,
    parameter [15:0] CREG_04H = 16'h0000,
    parameter [15:0] CREG_0AH = 16'h0000,
    parameter [15:0] CREG_05H = 16'h0000,
    parameter [15:0] CREG_06H = 16'h0000,
    parameter [15:0] CREG_0CH = 16'h0000,
    parameter [15:0] CREG_07H = 16'h0000,
    parameter [15:0] CREG_08H = 16'h0000,
    parameter [15:0] CREG_0EH = 16'h0000,
    parameter [11:0] CREG_20H = 12'h000,//TEMP_SENSOR_HIGH
    parameter [11:0] CREG_21H = 12'h000,//TEMP_SENSOR_LOW
    parameter [11:0] CREG_22H = 12'h000,//VCC_HIGH
    parameter [11:0] CREG_23H = 12'h000,//VCC_LOW
    parameter [11:0] CREG_24H = 12'h000,//VCCA_HIGH
    parameter [11:0] CREG_25H = 12'h000,//VCCA_LOW
    parameter [11:0] CREG_26H = 12'h000,//VCC_DRM_HIGH
    parameter [11:0] CREG_27H = 12'h000,//VCC_DRM_LOW
    parameter [11:0] CREG_28H = 12'h000,//VCC_CRAM_HIGH
    parameter [11:0] CREG_29H = 12'h000,//VCC_CRAM_LOW
    parameter [11:0] CREG_2AH = 12'hCC2,//OVER_TEMP_LIMIT
    parameter [11:0] CREG_2BH = 12'hA5B//OVER_TEMP_RESET
    //parameter        ADC_EN = "FALSE"
)(
    //Analog Input
    input [1:0]  VA, //VAADC_P
    input [31:0] VAUX, //VAAP,

    //APB
    input DCLK, //PCLK,
    input [7:0] DADDR, //PADDR,
    input DEN, //PSEL,
    input SECEN, //PENABLE
    input DWE, //PWRITE,
    input [15:0] DI, //PWDATA,
    output [15:0] DO, //PRDATA,
    output DRDY, //PREADY,

    //SRB
    input           CONVST, //EVENT_DRV,
    input           RST_N,
    input           LOADSC_N,//LOAD_SC_N,
    output          OVER_TEMP,
    output          LOGIC_DONE_A,
    output          LOGIC_DONE_B,
    output          ADC_CLK_OUT,
    output          DMODIFIED, //PMODIFIED,
    output [4:0]    ALARM   
);
//synthesis translate_off
    
    wire        VAADC_N;
    wire [15:0] VAAN;

    assign VAADC_N = ~VA;
    assign VAAN = ~VAUX;        
    
    //Analog Input
    reg I10U_BG     ;
    reg VREF_INT    ;
    reg POR_N_1P8V  ;
    reg VREFADC_P   ;
    reg VREFADC_N   ;
    //reg TSDP        ;
    //reg TSDN        ;
    //JTAG
    reg TCK      ;
    reg CLOCKDR  ;
    reg SHIFTDR  ;
    reg TDI      ;
    reg UPDATEDR ;
    reg FLG_JTAG ;
    reg CAPTUREDR;

    reg           GWEN          ;
    reg           GLOGEN        ;
    reg           POR_N         ;
    reg           CLK_OSC       ;
    reg           AD_TRIM_MODE  ;
    reg [11:0]    AD_TEMP_OFFSET;
    
    initial
    begin
    
    //Analog Input
        I10U_BG      = 1'b1;
        VREF_INT     = 1'b0;
        POR_N_1P8V   = 1'b0;
        VREFADC_P    = 1'b1;
        VREFADC_N    = 1'b0;
    //JTAG
        TCK       = 1'b0;
        CLOCKDR   = 1'b0;
        SHIFTDR   = 1'b0;
        TDI       = 1'b0;
        UPDATEDR  = 1'b0;
        FLG_JTAG  = 1'b0;
        CAPTUREDR = 1'b0;
        CLK_OSC   = 1'b0;

        GWEN           = 1'b0;
        GLOGEN         = 1'b0;
        POR_N          = 1'b0;
        AD_TRIM_MODE   = 1'b0;
        AD_TEMP_OFFSET = 0;
        #500
        POR_N          = 1'b1;
        POR_N_1P8V   = 1'b1;
        #22500
        GWEN           = 1'b1;
        GLOGEN         = 1'b1;
    end

    always #9.615 CLK_OSC = ~CLK_OSC;//2019/12/05,update
    
    wire [15:0] SC_CREG_00H;
    wire [15:0] SC_CREG_01H;
    wire [15:0] SC_CREG_02H;
    wire [13:0] SC_CREG_31H;
    wire [15:0] SC_SEQ_03H;
    wire [15:0] SC_SEQ_04H;
    wire [15:0] SC_SEQ_05H;
    wire [15:0] SC_SEQ_06H;
    wire [15:0] SC_SEQ_07H;
    wire [15:0] SC_SEQ_08H;
    wire [15:0] SC_SEQ_0AH;
    wire [15:0] SC_SEQ_0CH;
    wire [15:0] SC_SEQ_0EH;
    wire [11:0] SC_ALM_20H;
    wire [11:0] SC_ALM_21H;
    wire [11:0] SC_ALM_22H;
    wire [11:0] SC_ALM_23H;
    wire [11:0] SC_ALM_24H;
    wire [11:0] SC_ALM_25H;
    wire [11:0] SC_ALM_26H;
    wire [11:0] SC_ALM_27H;
    wire [11:0] SC_ALM_28H;
    wire [11:0] SC_ALM_29H;
    wire [11:0] SC_ALM_2AH;
    wire [11:0] SC_ALM_2BH;
    //wire        SC_ADC_EN;
    
    assign SC_CREG_00H = CREG_00H;
    assign SC_CREG_01H = CREG_01H;
    assign SC_CREG_02H = CREG_02H;
    assign SC_CREG_31H = CREG_31H;
    assign SC_SEQ_03H  = CREG_03H;
    assign SC_SEQ_04H  = CREG_04H;
    assign SC_SEQ_0AH  = CREG_0AH;
    assign SC_SEQ_05H  = CREG_05H;
    assign SC_SEQ_06H  = CREG_06H;
    assign SC_SEQ_0CH  = CREG_0CH;
    assign SC_SEQ_07H  = CREG_07H;
    assign SC_SEQ_08H  = CREG_08H;
    assign SC_SEQ_0EH  = CREG_0EH;
    assign SC_ALM_20H  = CREG_20H;
    assign SC_ALM_21H  = CREG_21H;
    assign SC_ALM_22H  = CREG_22H;
    assign SC_ALM_23H  = CREG_23H;
    assign SC_ALM_24H  = CREG_24H;
    assign SC_ALM_25H  = CREG_25H;
    assign SC_ALM_26H  = CREG_26H;
    assign SC_ALM_27H  = CREG_27H;
    assign SC_ALM_28H  = CREG_28H;
    assign SC_ALM_29H  = CREG_29H;
    assign SC_ALM_2AH  = CREG_2AH;
    assign SC_ALM_2BH  = CREG_2BH;
    //assign SC_ADC_EN   =(ADC_EN == "FALSE") ? 1'b0 : 1'b1; 

    /////signal begin/////
    wire           temps_clk_en           ; 
    wire           temps_rstn             ; 
    wire           adc_clk                ; 
    wire           adc_rstn_a             ; 
    wire           adc_rstn_b             ; 
    wire [1:0]     adc_pd                 ; 
    wire [13:0]    ibias_ctrl             ; 
    wire [1:0]     scale_ctrl             ; 
    wire [1:0]     vcm_ctrl               ; 
    wire           vref_type_sel          ; 
    wire           adc_bipolar_en_a       ; 
    wire           adc_clk_en_a           ; 
    wire [3:0]     vaa_chsel_a            ; 
    wire [3:0]     input_chsel_a          ; 
    wire [1:0]     input_res_vaach_ctrl_a ; 
    wire           adc_bipolar_en_b       ; 
    wire           adc_clk_en_b           ; 
    wire [3:0]     vaa_chsel_b            ; 
    wire [3:0]     input_chsel_b          ; 
    wire [1:0]     input_res_vaach_ctrl_b ; 
    wire           adca_sh_outp           ; 
    wire           adca_sh_outn           ; 
    wire  [11:0]   adca_data              ; 
    wire           adca_done              ; 
    wire           adcb_sh_outp           ; 
    wire           adcb_sh_outn           ; 
    wire  [11:0]   adcb_data              ; 
    wire           adcb_done              ; 



    ////instance/////
    adc_e2_logic_top   adc_logic_top
     (
///////////////////////////////////////////////////////////////////////
    .ad_temp_clk_en            (temps_clk_en            ) ,
    .ad_temp_rstn              (temps_rstn              ) ,
    .ad_clk                    (adc_clk                 ) ,
    .ad_rstn_a                 (adc_rstn_a                ) ,
    .ad_rstn_b                 (adc_rstn_b) ,
    .ad_bias_pd                (adc_pd                  ) ,
    .ad_ibias_ctrl             (ibias_ctrl              ) ,
    .ad_scale_ctrl             (scale_ctrl              ) ,
    .ad_vcm_in                 (vcm_ctrl                ) ,
    .ad_vref_sel               (vref_type_sel           ) ,
    .ad_bipolar_en_a           (adc_bipolar_en_a        ) ,
    .ad_clk_en_a               (adc_clk_en_a            ) ,
    .ad_vaa_chsel_a            (vaa_chsel_a             ) ,
    .ad_input_chsel_a          (input_chsel_a           ) ,
    .ad_input_res_vaach_ctrl_a (input_res_vaach_ctrl_a  ) ,
    .ad_bipolar_en_b           (adc_bipolar_en_b        ) ,
    .ad_clk_en_b               (adc_clk_en_b            ) ,
    .ad_vaa_chsel_b            (vaa_chsel_b             ) ,
    .ad_input_chsel_b          (input_chsel_b           ) ,
    .ad_input_res_vaach_ctrl_b (input_res_vaach_ctrl_b  ) ,

    .ad_dat_a                  (adca_data               ) ,
    .ad_done_a                 (adca_done               ) ,
    .ad_dat_b                  (adcb_data               ) ,
    .ad_done_b                 (adcb_done               ) ,
    .logic_done_a              (LOGIC_DONE_A            ) ,
    .logic_done_b              (LOGIC_DONE_B            ) ,

///////////////////////////////////////////////////////////////////////////
    .pclk               (DCLK             ) ,
    .psel               (DEN             ) ,
    .pwrite             (DWE              ) ,
    .paddr              (DADDR            ) ,
    .pwdata             (DI               ) ,
    .prdata             (DO               ) ,
    .penable            (SECEN              ) ,
    .pready             (DRDY             ) ,
    .pmodified          (DMODIFIED        ) ,

    .tck                (TCK              ) ,
    .flg_jtag           (FLG_JTAG         ) ,
    .tdi                (TDI              ) ,
    .tdo                (                 ) ,
    .clockdr            (CLOCKDR          ) ,
    .capturedr          (CAPTUREDR        ) ,
    .shiftdr            (SHIFTDR          ) ,
    .updatedr           (UPDATEDR         ) ,
    
    .sc_creg_00h        (SC_CREG_00H      ) ,
    .sc_creg_01h        (SC_CREG_01H      ) ,
    .sc_creg_02h        (SC_CREG_02H      ) ,
    .sc_creg_31h        (SC_CREG_31H      ) ,
    .sc_seq_03h         (SC_SEQ_03H       ) ,
    .sc_seq_04h         (SC_SEQ_04H       ) ,
    .sc_seq_05h         (SC_SEQ_05H       ) ,
    .sc_seq_06h         (SC_SEQ_06H       ) ,
    .sc_seq_07h         (SC_SEQ_07H       ) ,
    .sc_seq_08h         (SC_SEQ_08H       ) ,
    .sc_seq_0Ah         (SC_SEQ_0AH       ) ,
    .sc_seq_0Ch         (SC_SEQ_0CH       ) ,
    .sc_seq_0Eh         (SC_SEQ_0EH       ) ,
    .sc_alm_20h         (SC_ALM_20H       ) ,
    .sc_alm_21h         (SC_ALM_21H       ) ,
    .sc_alm_22h         (SC_ALM_22H       ) ,
    .sc_alm_23h         (SC_ALM_23H       ) ,
    .sc_alm_24h         (SC_ALM_24H       ) ,
    .sc_alm_25h         (SC_ALM_25H       ) ,
    .sc_alm_26h         (SC_ALM_26H       ) ,
    .sc_alm_27h         (SC_ALM_27H       ) ,
    .sc_alm_28h         (SC_ALM_28H       ) ,
    .sc_alm_29h         (SC_ALM_29H       ) ,
    .sc_alm_2Ah         (SC_ALM_2AH       ) ,
    .sc_alm_2Bh         (SC_ALM_2BH       ) ,
    .sc_adc_en          (1'b1             ) ,//SC_ADC_EN

    .event_drv          (CONVST           ) ,
    .load_sc_n          (LOADSC_N         ) ,
    .rst_n              (RST_N            ) ,
    .gwen               (GWEN             ) ,
    .ad_trim_mode       (AD_TRIM_MODE     ) ,
    .ad_temp_offset     (AD_TEMP_OFFSET   ) ,
    .alarm              (ALARM            ) ,
    .over_temp          (OVER_TEMP        ) ,
    .clk_out            (ADC_CLK_OUT      ) ,
    .glogen             (GLOGEN           ) ,
    .por_n              (POR_N            ) ,
    .over_temp_ccs      (                 ) ,
    .clk_osc            (CLK_OSC          ) ,
    .osc_turn_on        (                 ) ,
    .test_si_0          (1'b1   ) ,
    .test_si_1          (1'b1   ) ,
    .test_si_2          (1'b1   ) ,
    .test_si_3          (1'b1   ) ,
    .test_so_0          (       ) ,
    .test_so_1          (       ) ,
    .test_so_2          (       ) ,
    .test_so_3          (       ) ,
    .test_clk           (1'b1   ) ,
    .test_rst_n         (1'b1   ) ,
    .test_mode_n        (1'b1   ) ,
    .test_scan_en_n     (1'b1   )  
    );

/////instance/////
adc_e2_analog_top ADC_ANALOG_TOP
    (
    .VCCADC                  () ,
    .VCCAUX                  () ,
    .VSSADC                  () ,
    .VSSAUX                  () ,
    .VCC_SENSOR_P            () ,
    .VCC_SENSOR_N            () ,
    .VCCA_SENSOR_P           () ,
    .VCCA_SENSOR_N           () ,
    .VCC_CRAM_SENSOR_P       () ,
    .VCC_CRAM_SENSOR_N       () ,
    .VCC_DRM_SENSOR_P        () ,
    .VCC_DRM_SENSOR_N        () ,
    .I10U_BG                 (I10U_BG  ) ,
    .VREF_INT                (VREF_INT ) ,
    .VREFADC_P               (VREFADC_P   ) ,
    .VREFADC_N               (VREFADC_N   ) ,
    .VAADC_P                 (VA          ) ,
    .VAADC_N                 (VAADC_N       ) ,
    .VAAP                    (VAUX     ) ,
    .VAAN                    (VAAN     ) ,
    .TBD_P                   () ,
    .TBD_N                   () ,
    .TEMPS_CLK_EN            (temps_clk_en          ) ,
    .TEMPS_RSTN              (temps_rstn            ) ,
    .ADC_CLK                 (adc_clk               ) ,
    .ADC_RSTN_A              (adc_rstn_a            ) ,
    .ADC_RSTN_B              (adc_rstn_b            ) ,
    .ADC_PD                  (adc_pd                ) ,
    .IBIAS_CTRL              (ibias_ctrl            ) ,
    .SCALE_CTRL              (scale_ctrl            ) ,
    .VCM_CTRL                (vcm_ctrl              ) ,
    .VREF_TYPE_SEL           (vref_type_sel         ) ,
    .ADC_BIPOLAR_EN_A        (adc_bipolar_en_a      ) ,
    .ADC_CLK_EN_A            (adc_clk_en_a          ) ,
    .VAA_CHSEL_A             (vaa_chsel_a           ) ,
    .INPUT_CHSEL_A           (input_chsel_a         ) ,
    .INPUT_RES_VAACH_CTRL_A  (input_res_vaach_ctrl_a) ,
    .ADC_BIPOLAR_EN_B        (adc_bipolar_en_b      ) ,
    .ADC_CLK_EN_B            (adc_clk_en_b          ) ,
    .VAA_CHSEL_B             (vaa_chsel_b           ) ,
    .INPUT_CHSEL_B           (input_chsel_b         ) ,
    .INPUT_RES_VAACH_CTRL_B  (input_res_vaach_ctrl_b) ,
    .ADCA_DATA               (adca_data             ) ,
    .ADCA_DONE               (adca_done             ) ,
    .ADCB_DATA               (adcb_data             ) ,
    .ADCB_DONE               (adcb_done             ) ,
    .ADC_VREFP_CP            (                      ) ,
    .TSDP                    (                      ) ,
    .TSDN                    (                      )     
    );

//synthesis translate_on
endmodule

