`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 01/24/2023 09:50:29 AM
// Design Name: 
// Module Name: AddressChecker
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


module AddressChecker(
    input [4:0] addr_in,
    input [4:0] addr_mod,
    input       limtotal_pl_in,
    input       limup_pl_in,
    output      limtotal_pl_out,
    output      limup_pl_out
    );
    
    assign limtotal_pl_out=((addr_in==addr_mod)?limtotal_pl_in:0);
    assign limup_pl_out   =((addr_in==addr_mod)?limup_pl_in   :0);

endmodule
