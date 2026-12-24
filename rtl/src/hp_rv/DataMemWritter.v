`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 05/01/2023 04:02:42 PM
// Design Name: 
// Module Name: DataMemWritter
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

module DataMemWritter(
        input             clk,
        input             reset,
        
        //input      [ 4:0] pwm_adr,
        
        input             pwm_datamem_wr_en,
        input      [ 1:0] pwm_datamem_wr_adroff,
        
        input      [31:0] pwm_limup_dataout,
        input      [31:0] pwm_limtotal_dataout,
        input      [31:0] pwm_latches_dataout,
        input      [31:0] pwm_negs_dataout,
        
        output reg        pwm_write_en,
        output reg [11:0] pwm_write_address,
        output reg [31:0] pwm_write_data
    );
    
    localparam OFFSET_LATCH = 2'd0;
    localparam OFFSET_LIMTT = 2'd1;
    localparam OFFSET_LIMUP = 2'd2;
    localparam OFFSET_NEGGS = 2'd3;
    
    localparam PWM_ADDR_DATA_BASE = 12'h60;
    
    reg clear;
    
    always @(posedge clk) begin
        if(reset==1'b1) begin
            pwm_write_en      <=  1'd0;
            pwm_write_address <= 12'd0;
            pwm_write_data    <= 32'd0;
            clear             <=  1'd0;
        end
        else if(clear==1'b1) begin
            pwm_write_en      <=  1'd0;
            pwm_write_address <= 12'd0;
            pwm_write_data    <= 32'd0;
            clear             <=  1'd0;
        end
        else if(pwm_datamem_wr_en==1'b1 && pwm_datamem_wr_adroff==OFFSET_LATCH) begin
            pwm_write_en      <=  1'b1;
            pwm_write_address <= PWM_ADDR_DATA_BASE + OFFSET_LATCH;
            pwm_write_data    <= pwm_latches_dataout;
            clear             <=  1'b1;
        end
        else if(pwm_datamem_wr_en==1'b1 && pwm_datamem_wr_adroff==OFFSET_LIMTT) begin
            pwm_write_en      <=  1'b1;
            pwm_write_address <= PWM_ADDR_DATA_BASE + OFFSET_LIMTT;
            pwm_write_data    <= pwm_limtotal_dataout;
            clear             <=  1'b1;
        end
        else if(pwm_datamem_wr_en==1'b1 && pwm_datamem_wr_adroff==OFFSET_LIMUP) begin
            pwm_write_en      <=  1'b1;
            pwm_write_address <= PWM_ADDR_DATA_BASE + OFFSET_LIMUP;
            pwm_write_data    <= pwm_limup_dataout;
            clear             <=  1'b1;
        end
        else if(pwm_datamem_wr_en==1'b1 && pwm_datamem_wr_adroff==OFFSET_NEGGS) begin
            pwm_write_en      <=  1'b1;
            pwm_write_address <= PWM_ADDR_DATA_BASE + OFFSET_NEGGS;
            pwm_write_data    <= pwm_negs_dataout;
            clear             <=  1'b1;
        end
    end
endmodule
