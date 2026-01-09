// 2-Flop Synchronizer
`timescale 1ns / 1ps


module Synchronizer #(parameter PTRSIZE = 4)(input dst_clk,
                    input dst_reset_n,
                    input [PTRSIZE -1:0] ptr,
                    output reg [PTRSIZE-1:0] out_ptr                                                 
    );
    
    reg [PTRSIZE-1:0] q1;
    always@(posedge dst_clk or negedge dst_reset_n ) begin  
        if(!dst_reset_n) begin
            q1<=0;
            out_ptr<=0;
        end
        else begin 
            q1<=ptr;
            out_ptr<=q1;
        end
    end    
endmodule
