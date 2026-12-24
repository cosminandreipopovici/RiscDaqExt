`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 01/20/2023 08:04:11 PM
// Design Name: 
// Module Name: Reg1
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


module Reg1(
    input      clk,
    input      res,
    input      in,
    input      en,
    input      neg,
    output     out
    );
    
    reg val;
    
    always @(posedge clk) begin
        if(res==1)
            val<=0;
        else if(en==1)
            val<=in;
        else
            val<=0;
    end
    
    assign out=(neg==1'b0)?val:(~val);
    
endmodule

