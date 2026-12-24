`timescale 1ns / 1ps

module mux32x3_onehot (
    input  wire [31:0] a,
    input  wire [31:0] b,
    input  wire [31:0] c,
    input  wire [31:0] sel_a,  // sel_a[i] = 1 -> y[i] = a[i]
    input  wire [31:0] sel_b,  // sel_b[i] = 1 -> y[i] = b[i]
    input  wire [31:0] sel_c,  // sel_c[i] = 1 -> y[i] = c[i]
    output wire [31:0] y
);

    genvar i;
    generate
        for (i = 0; i < 32; i = i + 1) begin : gen_mux
            assign y[i] = 
        end
    endgenerate

endmodule

module mux32x3_onehot (
    input wire [31:0] dios_outputs,
    input wire [31:0] sigwavy_pwm,
    input wire [31:0]  