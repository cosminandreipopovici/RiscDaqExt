`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 01/20/2023 09:10:20 PM
// Design Name: 
// Module Name: Comp_Cnt_LimUp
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


module Comp_Cnt_LimUp(
    input [31:0] in_cnt,
    input [31:0] in_limup,
    output       out_cmp
    );
    
    assign out_cmp=((in_cnt<(in_limup))?1:0);
    
endmodule
