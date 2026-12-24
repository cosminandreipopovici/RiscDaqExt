`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 04/30/2023 10:07:28 PM
// Design Name: 
// Module Name: SigWavy_E
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module SigWavy_E(
        input         clk,
        input         reset,
        
        input         pwm_enb,
        input  [ 6:0] pwm_fct,
        input  [31:0] pwm_op1,
        input  [31:0] pwm_op2,
        
        input        pwm_cmd_wr_en,
        input [11:0] pwm_cmd_wr_addr,
        input [31:0] pwm_cmd_wr_data,
              
        output        pwm_write_en,
        output [11:0] pwm_write_address,
        output [31:0] pwm_write_data,
        
        output [31:0] out_pwms
    );
    
    wire [ 4:0] pwm_adr;
    wire        pwm_sync;
    wire [31:0] pwm_limtotal_data;
    wire        pwm_limtotal_pl;
    wire [31:0] pwm_limup_data;
    wire        pwm_limup_pl;
    wire [31:0] pwm_in_latches;
    wire [31:0] pwm_in_neg;
    
    wire [31:0] limup_dataout;
    wire [31:0] limtotal_dataout;
    
    wire        pwm_datamem_wr_en;
    wire [ 1:0] pwm_datamem_wr_adroff;
    
    wire        cmd_commit;
    wire [ 4:0] cmd_adr;
    wire [31:0] cmd_limtotal_data;
    wire        cmd_limtotal_pl;
    wire [31:0] cmd_limup_data;
    wire        cmd_limup_pl;
    wire [31:0] cmd_latches;
    wire [31:0] cmd_negs;
    wire        cmd_sync;
    
    PwmController_E PwmControllerE
    (
        .clk(clk),
        .reset(reset),
        
        .pwm_enb(pwm_enb),
        .pwm_fct(pwm_fct),
        .pwm_op1(pwm_op1),
        .pwm_op2(pwm_op2),
        
        .cmd_commit(cmd_commit),
        .cmd_adr(cmd_adr),
        .cmd_limtotal_data(cmd_limtotal_data),
        .cmd_limtotal_pl(cmd_limtotal_pl),
        .cmd_limup_data(cmd_limup_data),
        .cmd_limup_pl(cmd_limup_pl),
        .cmd_latches(cmd_latches),
        .cmd_negs(cmd_negs),
        .cmd_sync(cmd_sync),
        
        .pwm_adr(pwm_adr),
        .pwm_sync(pwm_sync),
        .pwm_limtotal_data(pwm_limtotal_data),
        .pwm_limtotal_pl(pwm_limtotal_pl),
        .pwm_limup_data(pwm_limup_data),
        .pwm_limup_pl(pwm_limup_pl),
        .pwm_in_latches(pwm_in_latches),
        .pwm_in_neg(pwm_in_neg),
        
        .pwm_datamem_wr_en(pwm_datamem_wr_en),
        .pwm_datamem_wr_adroff(pwm_datamem_wr_adroff)
    );
    
    PwmBlocks PwmBlocksInsts
    (
        .clk(clk),
        .res(reset),
        
        .adr(pwm_adr),
        .sync(pwm_sync),
        .limtotal_datain(pwm_limtotal_data),
        .limtotal_pl(pwm_limtotal_pl),
        .limup_datain(pwm_limup_data),
        .limup_pl(pwm_limup_pl),
        .in_latch(pwm_in_latches),
        .in_neg(pwm_in_neg),
        
        .out_pwms(out_pwms),
        
        .limup_dataout(limup_dataout),
        .limtotal_dataout(limtotal_dataout)
    );
   
    CanDataReader CanDataReaderInst
    (
        .clk(clk),
        .reset(reset),
        
        .pwm_cmd_wr_en(pwm_cmd_wr_en),
        .pwm_cmd_wr_addr(pwm_cmd_wr_addr),
        .pwm_cmd_wr_data(pwm_cmd_wr_data),
        
        .cmd_commit(cmd_commit),
        .cmd_adr(cmd_adr),
        .cmd_limtotal_data(cmd_limtotal_data),
        .cmd_limtotal_pl(cmd_limtotal_pl),
        .cmd_limup_data(cmd_limup_data),
        .cmd_limup_pl(cmd_limup_pl),
        .cmd_latches(cmd_latches),
        .cmd_negs(cmd_negs),
        .cmd_sync(cmd_sync)  
    );
    
     
    DataMemWritter DataMemWritterInst
    (
        .clk(clk),
        .reset(reset),
        
        .pwm_datamem_wr_en(pwm_datamem_wr_en),
        .pwm_datamem_wr_adroff(pwm_datamem_wr_adroff),
        
        .pwm_limtotal_dataout(limtotal_dataout),
        .pwm_limup_dataout(limup_dataout),
        .pwm_latches_dataout(pwm_in_latches),
        .pwm_negs_dataout(pwm_in_neg),
        
        .pwm_write_en(pwm_write_en),
        .pwm_write_address(pwm_write_address),
        .pwm_write_data(pwm_write_data)
    );
    
endmodule
