`timescale 1ns / 1ps

module RiscDaqExt(
    input         clk,
    input         reset,
    
    input          daq_enb,
    input  [ 6:0]  daq_fct,
    input  [31:0]  daq_op1,
    input  [31:0]  daq_op2,

    output        MII_REF_CLK_25M,
    output        MII_RST_N,
    input         MII_COL,
    input         MII_CRS,
    input         MII_RX_CLK,
    input         MII_CRS_DV,
    input  [3:0]  MII_RXD,
    input         MII_RXERR, 
    input         MII_TX_CLK,
    output        MII_TXEN,
    output [3:0]  MII_TXD,
    output        MII_MDC,
    inout         MII_MDIO,
    
    inout [15:0]  ddr3_dq,
    inout [ 1:0]  ddr3_dqs_n,
    inout [ 1:0]  ddr3_dqs_p,
    output [13:0] ddr3_addr,
    output [ 2:0] ddr3_ba,
    output        ddr3_ras_n,
    output        ddr3_cas_n,
    output        ddr3_we_n,
    output        ddr3_reset_n,
    output [ 0:0] ddr3_ck_p,
    output [ 0:0] ddr3_ck_n,
    output [ 0:0] ddr3_cke,
    output [ 0:0] ddr3_cs_n,
    output [ 1:0] ddr3_dm,
    output [ 0:0] ddr3_odt,
    
    output        led,

    output        qspi_cs,              
    inout  [1:0]  qspi_dq, 
    
    inout  [31:0] dio,

    output [ 31:0] dio_inputs,     //
    output [ 31:0] dio_directions, //
    output [ 31:0] dio_outputs,    //
    output [ 31:0] dio_inputs_filter, //
    output [ 31:0] dio_neg_mask, //
    output [ 31:0] dio_and_mask, //
    output [ 31:0] dio_or_mask,  //
    output [ 31:0] dio_xor_mask, //  

    output [31:0] pwm_31,
    output [31:0] pwm_30,
    output [31:0] pwm_29,
    output [31:0] pwm_28,
    output [31:0] pwm_27,
    output [31:0] pwm_26,
    output [31:0] pwm_25,
    output [31:0] pwm_24,
    output [31:0] pwm_23,
    output [31:0] pwm_22,
    output [31:0] pwm_21,
    output [31:0] pwm_20,
    output [31:0] pwm_19,
    output [31:0] pwm_18,
    output [31:0] pwm_17,
    output [31:0] pwm_16,
    output [31:0] pwm_15,
    output [31:0] pwm_14,
    output [31:0] pwm_13,
    output [31:0] pwm_12,
    output [31:0] pwm_11,
    output [31:0] pwm_10,
    output [31:0] pwm_09,
    output [31:0] pwm_08,
    output [31:0] pwm_07,
    output [31:0] pwm_06,
    output [31:0] pwm_05,
    output [31:0] pwm_04,
    output [31:0] pwm_03,
    output [31:0] pwm_02,
    output [31:0] pwm_01,
    output [31:0] pwm_00,

    output reg [31:0] DAQ_US_TS,

    output     [31:0] pwms_outs_sel,
    input      [31:0] sigwavy_pwms,
    
    //,output       dbg_MII_TXEN
    ,output        dbg_dio_and
    //,output        dbg_dio_or
    //,output        dbg_dio_xor
    );

    //Clocks Wires
    wire          clk_out_100;
    wire          clk_out_200;

    //UDP Server Wires   
    wire          udp_connected; 
    wire          udp_outisempty;
    wire [7:0]    udp_tx_data;
    wire [7:0]    udp_rx_data;
    wire          udp_tx_valid;
    wire          udp_rx_valid;
    wire          udp_tx_ready;
    wire          udp_rx_ready; 
    wire          udp_tx_last;
    wire          udp_rx_last; 
    
    wire          REP_Busy;
    
    //Translated UDP Command Wires
    wire          cmd_Commit;
    wire [   7:0] cmd_Type;
    wire [  71:0] cmd_Data;
    
    //RegisterFile UDP Response Wires
    wire          rf_reply_commit;
    wire [   7:0] rf_reply_type;
    wire [  39:0] rf_reply_data;
    
    //DAQ Wires
    
       
    wire         DQ_REPLY_Commit;

    wire        DAQ_Enabled;
    wire        DAQ_Started;
    wire        DAQ_Stopped;

    wire        DAQ_ToPcRam_Enabled;
    wire        DAQ_ToPcRam_Started;
    wire        DAQ_ToPcRam_Stopped;
    
    wire [ 8:0] SamplingPeriod;
    wire [31:0] DAQ_US_TS;
    
    wire         Daq_Data_Comm;
    wire [ 63:0] Daq_Data_Value;
    
    wire         Daq_Data_Comm_ToPcRam;
    wire [ 63:0] Daq_Data_Value_ToPcRam;
    
    wire         mem_full;
    wire         mem_read_complete;
    
    
    wire [ 31:0] Daq_Current_Value;

    wire [ 27:0] wr_addr_out;
    wire [ 27:0] rd_addr_out;
    
    wire [ 15:0] DBG_SigOutsReal;
  
    wire         Daq_Suspend;
    
    wire         dbg_daq_8b_commit;
    wire         dbg_data_128b_commit;
    wire         dbg_val_rd_8_commit;

    wire         dbg_app_rd_data_valid;
    wire         dbg_raw_app_rdy;
    wire         dbg_raw_app_rd_data_valid;
    wire         dbg_raw_app_en;
    wire         dbg_ui_clk;
    wire         dbg_raw_app_wdf_rdy;

    wire          wr_cdc_8_src_snd;
    wire  [  7:0] wr_cdc_8_src_dat;
    wire          wr_cdc_8_src_fre;
           
    wire         rd_cdc_128_dst_vld;
    wire [127:0] rd_cdc_128_dst_dat;
    
    wire         dbg_ddr3_wr;
    wire         dbg_ddr3_rd;
    wire         dbg_ready_safe;
    
    wire         clr_mem_str;

    
    wire          dbg_Daq_Full;

          

    wire  [ 7:0] dio_and_adr;
    wire  [ 7:0] dio_or_adr;
    wire  [ 7:0] dio_xor_adr;
    

    

    wire w_MII_TXEN;

    wire reset_from_regs;

    clk_wiz_0 ClockManager(
        .clk_in1(clk),
        .reset(reset),
        .clk_out_100(clk_out_100),
        .clk_out_200(clk_out_200)
     );
    
    TimestampManager TimestampManager_inst(
        .ts_clk(clk_out_100),
        .ts_res(reset),

        .DAQ_Started(DAQ_Started),
        .DAQ_Stopped(DAQ_Stopped),
        
        .DAQ_ToPcRam_Started(DAQ_ToPcRam_Started),
        .DAQ_ToPcRam_Stopped(DAQ_ToPcRam_Stopped),
        
        .DAQ_US_TS(DAQ_US_TS)  
    );
    
    UdpEth UdpEth_inst(
        .Clk(clk_out_100),
        .Reset(reset),
        .IP_Addr(32'hA9FEF0F0), //169.254.240.240
        //.IP_Addr(32'hC0A86464), //192.168.100.100
        .MII_REF_CLK_25M(MII_REF_CLK_25M),
        .MII_RST_N(MII_RST_N),
        .MII_COL(MII_COL),
        .MII_CRS(MII_CRS),
        .MII_RX_CLK(MII_RX_CLK),
        .MII_CRS_DV(MII_CRS_DV),
        .MII_RXD(MII_RXD),
        .MII_RXERR(MII_RXERR),
        .MII_TX_CLK(MII_TX_CLK),
        //.MII_TXEN(w_MII_TXEN),
        .MII_TXEN(MII_TXEN),
        .MII_TXD(MII_TXD),
        
        .MII_MDC(MII_MDC),
        .MII_MDIO(MII_MDIO),
        
        .UDP0_Reset(reset),
        .UDP0_Service(16'h0112),
        .UDP0_ServerPort(16'hE001),
        .UDP0_Connected(udp_connected),
        .UDP0_OutIsEmpty(udp_outisempty),
        .UDP0_TxData(udp_tx_data),
        .UDP0_TxValid(udp_tx_valid),
        .UDP0_TxReady(udp_tx_ready),
        .UDP0_TxLast(udp_tx_last),
        .UDP0_RxData(udp_rx_data),
        .UDP0_RxValid(udp_rx_valid),
        .UDP0_RxReady(udp_rx_ready),
        .UDP0_RxLast(udp_rx_last),
        
        .qspi_cs(qspi_cs),
        .qspi_dq(qspi_dq)
    );
    
    //assign MII_TXEN     = w_MII_TXEN;
    //assign dbg_MII_TXEN = w_MII_TXEN;
    
    CommandTranslator CommandTranslator_inst(
        .clk(clk_out_100),
        .reset(reset),
        .UDP_RxData(udp_rx_data),
        .UDP_RxValid(udp_rx_valid),
        .UDP_RxReady(udp_rx_ready),
        .UDP_RxLast(udp_rx_last),
        .CMD_Commit(cmd_Commit),
        .CMD_Type(cmd_Type),
        .CMD_Data(cmd_Data)
    );
           
    RegisterFile RegisterFile_inst(
        .clk(clk_out_100),
        .reset(reset),
        
        .CMD_Commit(cmd_Commit),
        .CMD_Type(cmd_Type),
        .CMD_Data(cmd_Data[39:0]),
        
        .RF_REPLY_Commit(rf_reply_commit),
        .RF_REPLY_Type(rf_reply_type),
        .RF_REPLY_Data(rf_reply_data),
        .REP_Busy(REP_Busy),
        
        .DAQ_Enabled(DAQ_Enabled),
        .DAQ_Started(DAQ_Started),
        .DAQ_Stopped(DAQ_Stopped),
        
        .DAQ_ToPcRam_Enabled(DAQ_ToPcRam_Enabled),
        .DAQ_ToPcRam_Started(DAQ_ToPcRam_Started),
        .DAQ_ToPcRam_Stopped(DAQ_ToPcRam_Stopped),

        .reset_from_regs(reset_from_regs),
               
        .mem_full(mem_full),
        
        .clr_mem_str(clr_mem_str),
        
        .dio_directions(dio_directions),
        .dio_outputs(dio_outputs),
        
        .dio_inputs_filter(dio_inputs_filter),
        
        .dio_neg_mask(dio_neg_mask),
        
        .dio_and_mask(dio_and_mask),
        .dio_or_mask(dio_or_mask),
        .dio_xor_mask(dio_xor_mask),
               
        .dio_and_adr(dio_and_adr),
        .dio_or_adr(dio_or_adr),
        .dio_xor_adr(dio_xor_adr),
               
        .pwm_31(pwm_31),
        .pwm_30(pwm_30),
        .pwm_29(pwm_29),
        .pwm_28(pwm_28),
        .pwm_27(pwm_27),
        .pwm_26(pwm_26),
        .pwm_25(pwm_25),
        .pwm_24(pwm_24),
        .pwm_23(pwm_23),
        .pwm_22(pwm_22),
        .pwm_21(pwm_21),
        .pwm_20(pwm_20),
        .pwm_19(pwm_19),
        .pwm_18(pwm_18),
        .pwm_17(pwm_17),
        .pwm_16(pwm_16),
        .pwm_15(pwm_15),
        .pwm_14(pwm_14),
        .pwm_13(pwm_13),
        .pwm_12(pwm_12),
        .pwm_11(pwm_11),
        .pwm_10(pwm_10),
        .pwm_09(pwm_09),
        .pwm_08(pwm_08),
        .pwm_07(pwm_07),
        .pwm_06(pwm_06),
        .pwm_05(pwm_05),
        .pwm_04(pwm_04),
        .pwm_03(pwm_03),
        .pwm_02(pwm_02),
        .pwm_01(pwm_01),
        .pwm_00(pwm_00),
        
        .pwms_outs_sel(pwms_outs_sel),

        .dbg_00(dbg_00)
    );
    
    
    ResponseComposer ResponseComposer_inst(
        .clk(clk_out_100),
        .reset(reset),
        
        .udp_outisempty(udp_outisempty),

        .RF_REPLY_Commit(rf_reply_commit),
        .RF_REPLY_Type(rf_reply_type),
        .RF_REPLY_Data(rf_reply_data),
        
        .DQ_REPLY_Commit(DQ_REPLY_Commit),

        .wr_cdc_8_src_snd(wr_cdc_8_src_snd),
        .wr_cdc_8_src_dat(wr_cdc_8_src_dat),
        .wr_cdc_8_src_fre(wr_cdc_8_src_fre),
        
        .rd_cdc_128_dst_vld(rd_cdc_128_dst_vld),
        .rd_cdc_128_dst_dat(rd_cdc_128_dst_dat),
               
        .DAQ_Enabled(DAQ_Enabled),
        .DAQ_Started(DAQ_Started),
        .DAQ_Stopped(DAQ_Stopped),

        .DAQ_ToPcRam_Enabled(DAQ_ToPcRam_Enabled),

        //.DAQ_ToPcRam_Started(DAQ_ToPcRam_Started),
        //.DAQ_ToPcRam_Stopped(DAQ_ToPcRam_Stopped),

        .Daq_Data_Comm_ToPcRam(Daq_Data_Comm_ToPcRam),
        .Daq_Data_Value_ToPcRam(Daq_Data_Value_ToPcRam),

        .mem_full(mem_full),
        .mem_read_complete(mem_read_complete),
        
        .UDP_TxData(udp_tx_data),
        .UDP_TxValid(udp_tx_valid),
        .UDP_TxReady(udp_tx_ready),
        .UDP_TxLast(udp_tx_last),
        
        .REP_Busy(REP_Busy),
        
        .Daq_Hold_Value(Daq_Current_Value),
        
        .wr_addr_out(wr_addr_out),
        .rd_addr_out(rd_addr_out),
        
        .Daq_Suspend(Daq_Suspend),
        
        .dio_inputs(dio_inputs),
        
        .clr_mem_str(clr_mem_str)
    );
    
    
    Daq Daq_Inst
    (
        .clk_100(clk_out_100),
        .reset(reset),
        
        .CMD_Commit(cmd_Commit),
        .CMD_Type(cmd_Type),
        .CMD_Data(cmd_Data[7:0]),
        
        .DQ_REPLY_Commit(DQ_REPLY_Commit),
        .REP_Busy(REP_Busy),
        
        .DAQ_Enabled(DAQ_Enabled),
        
        .DAQ_ToPcRam_Enabled(DAQ_ToPcRam_Enabled),
        
        .DAQ_US_TS(DAQ_US_TS),
        
        .Daq_Data_Comm(Daq_Data_Comm),
        .Daq_Data_Value(Daq_Data_Value),
        
        .Daq_Data_Comm_ToPcRam(Daq_Data_Comm_ToPcRam),
        .Daq_Data_Value_ToPcRam(Daq_Data_Value_ToPcRam),
        
        .Daq_Suspend(Daq_Suspend),
        
        .dio(dio),
        .dio_directions(dio_directions),
        .dio_outputs(dio_outputs),
        .dio_inputs_outs(dio_inputs),
        
        .dio_inputs_filter(dio_inputs_filter),
        
        .dio_neg_mask(dio_neg_mask),
        
        .dio_and_mask(dio_and_mask),
        .dio_or_mask(dio_or_mask),
        .dio_xor_mask(dio_xor_mask),
        
        .dio_and_adr(dio_and_adr),
        .dio_or_adr(dio_or_adr),
        .dio_xor_adr(dio_xor_adr),

        .pwms_outs_sel(pwms_outs_sel),
        .sigwavy_pwms(sigwavy_pwms),
        
        .Daq_Current_Value(Daq_Current_Value)
        
        ,.dbg_dio_and(dbg_dio_and)
        //.dbg_dio_or(dbg_dio_or),
        //.dbg_dio_xor(dbg_dio_xor)
    );
    
    PwmMeas PwmMeas_inst(
        .clk_100(clk_out_100),
        .reset(reset),
        
        .dio_inputs(dio_inputs),
        
        .pwm_31(pwm_31),
        .pwm_30(pwm_30),
        .pwm_29(pwm_29),
        .pwm_28(pwm_28),
        .pwm_27(pwm_27),
        .pwm_26(pwm_26),
        .pwm_25(pwm_25),
        .pwm_24(pwm_24),
        .pwm_23(pwm_23),
        .pwm_22(pwm_22),
        .pwm_21(pwm_21),
        .pwm_20(pwm_20),
        .pwm_19(pwm_19),
        .pwm_18(pwm_18),
        .pwm_17(pwm_17),
        .pwm_16(pwm_16),
        .pwm_15(pwm_15),
        .pwm_14(pwm_14),
        .pwm_13(pwm_13),
        .pwm_12(pwm_12),
        .pwm_11(pwm_11),
        .pwm_10(pwm_10),
        .pwm_09(pwm_09),
        .pwm_08(pwm_08),
        .pwm_07(pwm_07),
        .pwm_06(pwm_06),
        .pwm_05(pwm_05),
        .pwm_04(pwm_04),
        .pwm_03(pwm_03),
        .pwm_02(pwm_02),
        .pwm_01(pwm_01),
        .pwm_00(pwm_00)
    );
       
    Memory Memory_inst(
        .clk_100(clk_out_100),
        .clk_200(clk_out_200),
        
        .reset(reset),
        
        .Daq_Data_Comm(Daq_Data_Comm),
        .Daq_Data_Value(Daq_Data_Value),
        
        .ddr3_dq(ddr3_dq),
        .ddr3_dqs_n(ddr3_dqs_n),
        .ddr3_dqs_p(ddr3_dqs_p),
        .ddr3_addr(ddr3_addr),
        .ddr3_ba(ddr3_ba),
        .ddr3_ras_n(ddr3_ras_n),
        .ddr3_cas_n(ddr3_cas_n),
        .ddr3_we_n(ddr3_we_n),
        .ddr3_reset_n(ddr3_reset_n),
        .ddr3_ck_p(ddr3_ck_p),
        .ddr3_ck_n(ddr3_ck_n),
        .ddr3_cke(ddr3_cke),
        .ddr3_cs_n(ddr3_cs_n),
        .ddr3_dm(ddr3_dm),
        .ddr3_odt(ddr3_odt),
        
        .mem_full(mem_full),
        .mem_read_complete(mem_read_complete),
        
        .wr_addr_out(wr_addr_out),
        .rd_addr_out(rd_addr_out),
        
        .wr_cdc_8_src_snd(wr_cdc_8_src_snd),
        .wr_cdc_8_src_dat(wr_cdc_8_src_dat),
        .wr_cdc_8_src_fre(wr_cdc_8_src_fre),
        
        .rd_cdc_128_dst_vld(rd_cdc_128_dst_vld),
        .rd_cdc_128_dst_dat(rd_cdc_128_dst_dat),
        
        .clr_mem_str(clr_mem_str),
        
        .dbg_daq_8b_commit(dbg_daq_8b_commit),
        .dbg_data_128b_commit(dbg_data_128b_commit),
        .dbg_val_rd_8_commit(dbg_val_rd_8_commit),
        .dbg_app_rd_data_valid(dbg_app_rd_data_valid),
        .dbg_raw_app_rdy(dbg_raw_app_rdy),
        .dbg_raw_app_rd_data_valid(dbg_raw_app_rd_data_valid),
        .dbg_raw_app_en(dbg_raw_app_en),
        .dbg_raw_app_wdf_rdy(dbg_raw_app_wdf_rdy),
        .dbg_ui_clk(dbg_ui_clk),
        .dbg_ddr3_wr(dbg_ddr3_wr),
        .dbg_ddr3_rd(dbg_ddr3_rd),
        .dbg_ready_safe(dbg_ready_safe)
    );
    
    LedBlinker LedBlinker_inst(
        .clk(clk_out_100),
        .reset(reset),
        .led(led)
    );
        
    assign DBG_SigOutsReal = {
        16'd0
    };
    
    
endmodule