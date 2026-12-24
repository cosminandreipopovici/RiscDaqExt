`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 01/20/2023 08:35:53 PM
// Design Name: 
// Module Name: Comp_Cnt_LimTotal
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


module Comp_Cnt_LimTotal(
    input [31:0] in_cnt,
    input [31:0] in_limtotal,
    output       out_inccnt,
    output       out_rescnt
    );
    
    assign out_inccnt=((in_cnt<(in_limtotal-1))?1:0);
    assign out_rescnt=((in_cnt<(in_limtotal-1))?0:1);
        
endmodule
