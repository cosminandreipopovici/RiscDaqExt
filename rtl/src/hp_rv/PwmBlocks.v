`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 01/24/2023 11:11:18 AM
// Design Name: 
// Module Name: PwmBlocks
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


module PwmBlocks(
    input         clk,
    input         res,
    input  [ 4:0] adr,
    input         sync,
    input  [31:0] limup_datain,
    input         limup_pl,
    input  [31:0] limtotal_datain,
    input         limtotal_pl,
    input  [31:0] in_latch,
    input  [31:0] in_neg,
    output [31:0] out_pwms,
    output [31:0] limup_dataout,
    output [31:0] limtotal_dataout
    );
    
    wire   [31:0] limits_total_regs [0:31];
    wire   [31:0] limits_up_regs    [0:31];
    
    genvar i;
    
    generate
        for(i=0;i<32;i=i+1) begin
            PwmBlock #(.address(i)) PWM_BLOCK(
                .clk(clk),
                .res(res),
                .adr(adr),
                .sync(sync),
                .limup_pl(limup_pl),
                .limup_datain(limup_datain),
                .limtotal_pl(limtotal_pl),
                .limtotal_datain(limtotal_datain),
                .in_latch(in_latch[i]),
                .in_neg(in_neg[i]),
                .out_pwm(out_pwms[i]),
                .limup_dataout_read(limits_up_regs[i]),
                .limtotal_dataout_read(limits_total_regs[i])
            );
        end
    endgenerate
    assign limtotal_dataout = limits_total_regs[adr];
    assign limup_dataout    = limits_up_regs[adr];
endmodule
