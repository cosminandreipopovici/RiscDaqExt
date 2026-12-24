`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 01/20/2023 09:17:14 PM
// Design Name: 
// Module Name: CounterControl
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


module CounterControl(
    input [31:0] in_cnt,
    input [31:0] in_limup,
    input [31:0] in_limtotal,
    output       out_rescnt,
    output       out_inccnt,
    output       out_on,
    output       out_en
    );
    
    wire inc_cnt_1,inc_cnt_2;
    //wire out_en;
    
    Comp_Cnt_LimTotal CmpCntLimTotal(
        .in_cnt(in_cnt),
        .in_limtotal(in_limtotal),
        .out_inccnt(inc_cnt_1),
        .out_rescnt(out_rescnt)
    );
    
    Comp_Cnt_LimUp CmpCntLimUp(
        .in_cnt(in_cnt),
        .in_limup(in_limup),
        .out_cmp(out_on)
    );
    
    Comp_LimitsZero CompLimitsZero(
        .in_limup(in_limup),
        .in_limtotal(in_limtotal),
        .out_btzero(inc_cnt_2),
        .out_en(out_en)
    );
    
    assign out_inccnt=(inc_cnt_1&inc_cnt_2);
endmodule
