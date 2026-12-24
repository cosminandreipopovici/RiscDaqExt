`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 05/01/2023 06:24:52 PM
// Design Name: 
// Module Name: CanDataReader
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


module CanDataReader(
        input clk,
        input reset,
        
        input                  pwm_cmd_wr_en,
        input           [11:0] pwm_cmd_wr_addr,
        input           [31:0] pwm_cmd_wr_data,
        
        output reg             cmd_commit,
        output reg      [ 4:0] cmd_adr,
        output reg      [31:0] cmd_limtotal_data,
        output reg             cmd_limtotal_pl,
        output reg      [31:0] cmd_limup_data,
        output reg             cmd_limup_pl,
        output reg      [31:0] cmd_latches,
        output reg      [31:0] cmd_negs,
        output reg             cmd_sync
    );
    
    localparam CMD_CAN_ID_LIMTT_LIMUP_LATCHES_NEGS = 29'h1FFFFFFF;
    localparam CMD_CAN_ID_LATCHES                  = 29'h1FFFFFFE;
    localparam CMD_CAN_ID_NEGS                     = 29'h1FFFFFFD;
    localparam CMD_CAN_ID_SYNC                     = 29'h1FFFFFFC;
    localparam CMD_CAN_ID_LATCHES_SYNC             = 29'h1FFFFFFB;
    localparam CMD_CAN_ID_LATCHES_NEGS             = 29'h1FFFFFFA;
    
    localparam POS_MSG_CANID  = 4'd1;
    localparam POS_MSG_ADDDR  = 4'd4;
    localparam POS_MSG_LIMTT  = 4'd5;
    localparam POS_MSG_LIMUP  = 4'd6;
    localparam POS_MSG_LATCH  = 4'd7;
    localparam POS_MSG_NEGGS  = 4'd8;
    
    localparam POS_DAT_CANID  = 3'd0;
    localparam POS_DAT_ADDDR  = 3'd1;
    localparam POS_DAT_LIMTT  = 3'd2;
    localparam POS_DAT_LIMUP  = 3'd3;
    localparam POS_DAT_LATCH  = 3'd4;
    localparam POS_DAT_NEGGS  = 3'd5;
    
    integer i;
    
    reg        clear;
    reg        commit;
    reg [31:0] can_data [0:5];
    
    always @(posedge clk) begin
        if(reset==1'b1) begin
            cmd_commit        <=  1'd0;
            cmd_adr           <=  5'd0;
            cmd_limtotal_data <= 32'h00000000;
            cmd_limtotal_pl   <=  1'd0;
            cmd_limup_data    <= 32'h00000000;
            cmd_limup_pl      <=  1'd0;
            cmd_latches       <= 32'h00000000;
            cmd_negs          <= 32'h00000000;
            cmd_sync          <=  1'd0;
            commit            <=  1'd0;
            clear             <=  1'd0;
            for(i=0;i<5;i=i+1) begin can_data[i] <= 32'd0; end
        end
        else if(clear==1'b1) begin
            cmd_commit        <=  1'd0;
            cmd_adr           <=  5'd0;
            cmd_limtotal_data <= 32'h00000000;
            cmd_limtotal_pl   <=  1'd0;
            cmd_limup_data    <= 32'h00000000;
            cmd_limup_pl      <=  1'd0;
            cmd_latches       <= 32'h00000000;
            cmd_negs          <= 32'h00000000;
            cmd_sync          <=  1'd0;
            commit            <=  1'd0;
            clear             <=  1'd0;
            for(i=0;i<5;i=i+1) begin can_data[i] <= 32'd0; end
        end
        else if(pwm_cmd_wr_en==1'b1 && pwm_cmd_wr_addr <= 12'd8 && pwm_cmd_wr_addr[4:0]==POS_MSG_CANID) begin
            //can_data[POS_DAT_CANID] <= {pwm_cmd_wr_data[7:0],pwm_cmd_wr_data[15:8],pwm_cmd_wr_data[23:16],pwm_cmd_wr_data[31:24]};
            can_data[POS_DAT_CANID] <= pwm_cmd_wr_data;
        end
        else if(pwm_cmd_wr_en==1'b1 && pwm_cmd_wr_addr <= 12'd8 && pwm_cmd_wr_addr[4:0]==POS_MSG_ADDDR) begin
            can_data[POS_DAT_ADDDR] <= {pwm_cmd_wr_data[7:0],pwm_cmd_wr_data[15:8],pwm_cmd_wr_data[23:16],pwm_cmd_wr_data[31:24]};
        end
        else if(pwm_cmd_wr_en==1'b1 && pwm_cmd_wr_addr <= 12'd8 && pwm_cmd_wr_addr[4:0]==POS_MSG_LIMTT) begin
            can_data[POS_DAT_LIMTT] <= {pwm_cmd_wr_data[7:0],pwm_cmd_wr_data[15:8],pwm_cmd_wr_data[23:16],pwm_cmd_wr_data[31:24]};
        end
        else if(pwm_cmd_wr_en==1'b1 && pwm_cmd_wr_addr <= 12'd8 && pwm_cmd_wr_addr[4:0]==POS_MSG_LIMUP) begin
            can_data[POS_DAT_LIMUP] <= {pwm_cmd_wr_data[7:0],pwm_cmd_wr_data[15:8],pwm_cmd_wr_data[23:16],pwm_cmd_wr_data[31:24]};
        end
        else if(pwm_cmd_wr_en==1'b1 && pwm_cmd_wr_addr <= 12'd8 && pwm_cmd_wr_addr[4:0]==POS_MSG_LATCH) begin
            can_data[POS_DAT_LATCH] <= {pwm_cmd_wr_data[7:0],pwm_cmd_wr_data[15:8],pwm_cmd_wr_data[23:16],pwm_cmd_wr_data[31:24]};
        end
        else if(pwm_cmd_wr_en==1'b1 && pwm_cmd_wr_addr <= 12'd8 && pwm_cmd_wr_addr[4:0]==POS_MSG_NEGGS) begin
            can_data[POS_DAT_NEGGS] <= {pwm_cmd_wr_data[7:0],pwm_cmd_wr_data[15:8],pwm_cmd_wr_data[23:16],pwm_cmd_wr_data[31:24]};
            commit                  <= 1'b1;
        end
        else if(commit==1'b1 && can_data[POS_DAT_CANID]==CMD_CAN_ID_LIMTT_LIMUP_LATCHES_NEGS) begin
            cmd_commit        <=  1'b1;
            cmd_adr           <= can_data[POS_DAT_ADDDR];
            cmd_limtotal_data <= can_data[POS_DAT_LIMTT];
            cmd_limtotal_pl   <=  1'b1;
            cmd_limup_data    <= can_data[POS_DAT_LIMUP];
            cmd_limup_pl      <=  1'b1;
            cmd_latches       <= can_data[POS_DAT_LATCH];
            cmd_negs          <= can_data[POS_DAT_NEGGS];
            clear             <=  1'b1;          
        end
        else if(commit==1'b1 && can_data[POS_DAT_CANID]==CMD_CAN_ID_LATCHES) begin
            cmd_commit        <=  1'b1;
            cmd_latches       <= can_data[POS_DAT_LATCH];
            clear             <=  1'b1;          
        end
        else if(commit==1'b1 && can_data[POS_DAT_CANID]==CMD_CAN_ID_NEGS) begin
            cmd_commit        <=  1'b1;
            cmd_negs          <= can_data[POS_DAT_NEGGS];
            clear             <=  1'b1;          
        end
        else if(commit==1'b1 && can_data[POS_DAT_CANID]==CMD_CAN_ID_SYNC) begin
            cmd_commit        <=  1'b1;
            cmd_sync          <=  1'b1;
            clear             <=  1'b1;          
        end
        else if(commit==1'b1 && can_data[POS_DAT_CANID]==CMD_CAN_ID_LATCHES_SYNC) begin
            cmd_commit        <=  1'b1;
            cmd_latches       <= can_data[POS_DAT_LATCH];
            cmd_sync          <=  1'b1;
            clear             <=  1'b1;          
        end
        else if(commit==1'b1 && can_data[POS_DAT_CANID]==CMD_CAN_ID_LATCHES_NEGS) begin
            cmd_commit        <=  1'b1;
            cmd_latches       <= can_data[POS_DAT_LATCH];
            cmd_negs          <= can_data[POS_DAT_NEGGS];
            clear             <=  1'b1;          
        end
    end
    
    
endmodule