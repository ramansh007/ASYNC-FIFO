// FIFO MEMORY
`timescale 1ns / 1ps


module FIFO_Memory #(parameter DATASIZE=8,
                     parameter ADDRSIZE=4)
                     (input write_clk ,
                      input write_inc,
                      input write_full,
                      input [ADDRSIZE-1:0] write_addr,
                      input [DATASIZE-1:0] write_data,
                      input [ADDRSIZE-1:0] read_addr,
                      output [DATASIZE-1:0] read_data                                          
    );
    
    reg [DATASIZE-1:0] MEM [(1<<ADDRSIZE)-1 : 0];
    
    //write logic
    always @(posedge write_clk) begin
        if(write_inc && !write_full)begin
            MEM[write_addr] <= write_data;
        end   
    end
       
    // Read Logic
    assign read_data = MEM[read_addr];
    
endmodule
