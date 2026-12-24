`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 01/23/2023 12:47:20 PM
// Design Name: 
// Module Name: Comp_LimitsZero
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


module Comp_LimitsZero(
    input [31:0] in_limup,
    input [31:0] in_limtotal,
    output out_btzero,
    output out_en
    );
    assign out_btzero=(((in_limup>1)&&(in_limtotal>2))?1:0);
    assign out_en    =(((in_limup>1)&&(in_limtotal>2))?1:0);
endmodule
