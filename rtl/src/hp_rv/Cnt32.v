`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 01/09/2023 11:00:38 PM
// Design Name: 
// Module Name: Cnt32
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


module Reg32(
    input             clk,
    input             res,
    input             pl,
    input             inc,
    input             dec,
    input      [31:0] in,
    output reg [31:0] out
    );
    
    always @(posedge clk) begin
        if(res==1)
            out<=0;
        else if(pl==1)
            out<=in;
        else if(inc==1)
            out<=out+1;
        else if(dec==1)
            out<=out-1;
    end
    
endmodule
