`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 01/20/2023 09:28:55 PM
// Design Name: 
// Module Name: PwmBlock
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


module PwmBlock
   #(address=5'b00000)
    (
        input         clk,
        input         res,
        input  [ 4:0] adr,
        input         sync,
        input  [31:0] limup_datain,
        input         limup_pl,
        input  [31:0] limtotal_datain,
        input         limtotal_pl,
        input         in_latch,
        input         in_neg,
        output        out_pwm,
        output [31:0] limup_dataout_read,
        output [31:0] limtotal_dataout_read
    );
    
    wire [31:0] limtotal_dataout;
    wire [31:0] limup_dataout;
    wire        lim_total_pl;
    wire        lim_up_pl;
    wire [31:0] cnt_dataout;
    wire        out_rescnt;
    wire        out_inccnt;
    wire        out_on;  
    wire        cnt_reset;
    wire        out_reg_reset;
    wire        out_en;
    wire        out_enable;
    
    Reg32 RegCnt(
        .clk(clk),
        .res(cnt_reset),
        .pl(1'b0),
        .inc(out_inccnt),
        .dec(1'b0),
        .in(1'b0),
        .out(cnt_dataout)
    );
    
    AddressChecker Address_Checker(
        .addr_in(adr),
        .addr_mod(address),
        .limtotal_pl_in(limtotal_pl),
        .limup_pl_in(limup_pl),
        .limtotal_pl_out(lim_total_pl),
        .limup_pl_out(lim_up_pl)
    );
    
    Reg32 RegLimTotal(
        .clk(clk),
        .res(res),
        .pl(lim_total_pl),
        .inc(1'b0),
        .dec(1'b0),
        .in(limtotal_datain),
        .out(limtotal_dataout)
    );
    
    Reg32 RegLimUp(
        .clk(clk),
        .res(res),
        .pl(lim_up_pl),
        .inc(0),
        .dec(0),
        .in(limup_datain),
        .out(limup_dataout)
    );
    
    
    CounterControl CntCtrl(
        .in_cnt(cnt_dataout),
        .in_limup(limup_dataout),
        .in_limtotal(limtotal_dataout),
        .out_rescnt(out_rescnt),
        .out_inccnt(out_inccnt),
        .out_on(out_on),
        .out_en(out_en)
    );
    
    Reg1 OutReg(
        .clk(clk),
        .res(out_reg_reset),
        .in(out_on),
        .en(out_enable),
        .neg(in_neg),
        .out(out_pwm)
    );
    
    assign out_enable=(out_en&in_latch);
    assign cnt_reset=(res|out_rescnt|lim_total_pl|lim_up_pl|sync);
    assign out_reg_reset=(res|sync);
    assign limtotal_dataout_read=((lim_total_pl==1)?32'h00000000:limtotal_dataout);
    assign limup_dataout_read=((lim_up_pl==1)?32'h00000000:limup_dataout);
endmodule
