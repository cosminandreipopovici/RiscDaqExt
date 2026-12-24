`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 04/30/2023 10:25:33 PM
// Design Name: 
// Module Name: PwmController_E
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


module PwmController_E(
        input             clk,
        input             reset,
        
        input             pwm_enb,
        input  [ 6:0]     pwm_fct,
        input  [31:0]     pwm_op1,
        input  [31:0]     pwm_op2,
        
        input             cmd_commit,
        input      [ 4:0] cmd_adr,
        input      [31:0] cmd_limtotal_data,
        input             cmd_limtotal_pl,
        input      [31:0] cmd_limup_data,
        input             cmd_limup_pl,
        input      [31:0] cmd_latches,
        input      [31:0] cmd_negs,
        input             cmd_sync,
                
        output reg [ 4:0] pwm_adr,
        output reg        pwm_sync,
        output reg [31:0] pwm_limtotal_data,
        output reg        pwm_limtotal_pl,
        output reg [31:0] pwm_limup_data,
        output reg        pwm_limup_pl,
        output     [31:0] pwm_in_latches,
        output     [31:0] pwm_in_neg,
        
        output reg        pwm_datamem_wr_en,
        output reg [ 1:0] pwm_datamem_wr_adroff       
    );
    
    localparam FUNC_SET_LATCH = 7'b1000000;
    localparam FUNC_SET_LIMTT = 7'b1000001;
    localparam FUNC_SET_LIMUP = 7'b1000010;
    localparam FUNC_SET_NEGGS = 7'b1000011;
    localparam FUNC_SET_SYYNC = 7'b1000100;
    localparam FUNC_SET_LT_SY = 7'b1000101;
    localparam FUNC_SET_CANON = 7'b1000110;
    localparam FUNC_SET_CANOF = 7'b1000111;
    
    localparam FUNC_GET_LATCH = 7'b1100000;
    localparam FUNC_GET_LIMTT = 7'b1100001;
    localparam FUNC_GET_LIMUP = 7'b1100010;
    localparam FUNC_GET_NEGGS = 7'b1100011;
    
    reg [31:0] latches;
    reg [31:0] negs;
    reg        can_cmds_on;
    
    reg clear;
    
    always @(posedge clk) begin
        if(reset==1'b1) begin
            pwm_adr               <=  5'd0;
            pwm_sync              <=  1'd0;
            pwm_limtotal_data     <= 32'd0;
            pwm_limtotal_pl       <=  1'd0;
            pwm_limup_data        <= 32'd0;
            pwm_limup_pl          <=  1'd0;
            latches               <= 32'd0;
            negs                  <= 32'd0;
            can_cmds_on           <=  1'd0;
            pwm_datamem_wr_en     <=  1'd0;
            pwm_datamem_wr_adroff <=  2'd0;
            clear                 <=  1'd0;
        end
        /*else if(clear==1'b1) begin
            pwm_adr               <=  5'd0;
            pwm_sync              <=  1'd0;
            pwm_limtotal_data     <= 32'd0;
            pwm_limtotal_pl       <=  1'd0;
            pwm_limup_data        <= 32'd0;
            pwm_limup_pl          <=  1'd0;
            pwm_datamem_wr_en     <=  1'd0;
            pwm_datamem_wr_adroff <=  2'd0;
            clear                 <=  1'd0;
        end*/
        else if(pwm_enb==1'b1 && pwm_fct==FUNC_SET_LIMTT) begin
            pwm_adr               <= pwm_op1;
            pwm_limtotal_data     <= pwm_op2;
            pwm_limtotal_pl       <=  1'd1;        
            clear                 <=  1'b1;
        end
        else if(pwm_enb==1'b1 && pwm_fct==FUNC_SET_LIMUP) begin
            pwm_adr               <= pwm_op1;
            pwm_limup_data        <= pwm_op2;
            pwm_limup_pl          <=  1'd1;        
            clear                 <=  1'b1;
        end
        else if(pwm_enb==1'b1 && pwm_fct==FUNC_SET_LT_SY) begin
            latches               <= pwm_op1;
            pwm_sync              <=  1'b1;
            clear                 <=  1'b1;
        end
        else if(pwm_enb==1'b1 && pwm_fct==FUNC_SET_LATCH) begin
            latches               <= pwm_op1;
            //clear                 <= 1'b1;
        end
        else if(pwm_enb==1'b1 && pwm_fct==FUNC_SET_NEGGS) begin
            negs                  <= pwm_op1;
            //clear                 <=  1'b1;
        end
        else if(pwm_enb==1'b1 && pwm_fct==FUNC_SET_SYYNC) begin
            pwm_sync              <=  1'b1;
            clear                 <=  1'b1;
        end
        else if(pwm_enb==1'b1 && pwm_fct==FUNC_SET_CANON) begin
            can_cmds_on           <=  1'b1;
            //clear                 <=  1'b1;
        end
        else if(pwm_enb==1'b1 && pwm_fct==FUNC_SET_CANOF) begin
            can_cmds_on           <=  1'b0;
            //clear                 <=  1'b1;
        end
        else if(pwm_enb==1'b1 && 
            (pwm_fct==FUNC_GET_LATCH ||
             pwm_fct==FUNC_GET_LIMTT ||
             pwm_fct==FUNC_GET_LIMUP ||
             pwm_fct==FUNC_GET_NEGGS 
             )) begin
            pwm_adr               <= pwm_op1;
            pwm_datamem_wr_en     <=  1'b1;
            pwm_datamem_wr_adroff <=  pwm_fct[1:0];
            clear                 <=  1'b1;
        end
        else if(can_cmds_on==1'b1 && cmd_commit==1'b1) begin
            pwm_adr           <= cmd_adr;
            pwm_limtotal_data <= cmd_limtotal_data;
            pwm_limtotal_pl   <= cmd_limtotal_pl;
            pwm_limup_data    <= cmd_limup_data;
            pwm_limup_pl      <= cmd_limup_pl;
            latches           <= cmd_latches;
            negs              <= cmd_negs;
            pwm_sync          <= cmd_sync;
            clear             <=  1'b1;
        end
        else if(clear==1'b1) begin
            pwm_adr               <=  5'd0;
            pwm_sync              <=  1'd0;
            pwm_limtotal_data     <= 32'd0;
            pwm_limtotal_pl       <=  1'd0;
            pwm_limup_data        <= 32'd0;
            pwm_limup_pl          <=  1'd0;
            pwm_datamem_wr_en     <=  1'd0;
            pwm_datamem_wr_adroff <=  2'd0;
            clear                 <=  1'd0;
        end
        
    end

    assign pwm_in_latches=latches;
    assign pwm_in_neg=negs;
endmodule
