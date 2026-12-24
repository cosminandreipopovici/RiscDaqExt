`timescale 1ns / 1ps

module OutputsComposer(
    input      [31:0] dio_outputs,

    input      [ 7:0] dio_and_adr,
    input      [ 7:0] dio_or_adr,
    input      [ 7:0] dio_xor_adr,

    input             dio_and,
    input             dio_or,
    input             dio_xor,

    input      [31:0] pwms_outs_sel,
    input      [31:0] sigwavy_pwms,

    output reg [31:0] dio_outputs_result
);

    wire ops_enabled;

    integer i;
    
    assign ops_enabled = ((dio_and_adr != dio_or_adr) && (dio_and_adr != dio_xor_adr) && (dio_or_adr != dio_xor_adr));

    genvar i;
    generate
        for (i = 0; i < 32; i = i + 1) begin : gen_mux
            localparam [7:0] ch = i;
            assign dio_outputs_result[i] = pwms_outs_sel[i] == 1'b1                     ? sigwavy_pwms[i] : 
                                           ((ops_enabled==1'b1) && (dio_and_adr == ch)) ? dio_and         :
                                           ((ops_enabled==1'b1) && (dio_or_adr  == ch)) ? dio_or          :
                                           ((ops_enabled==1'b1) && (dio_xor_adr == ch)) ? dio_xor         : dio_outputs[i];
        end
    endgenerate



endmodule