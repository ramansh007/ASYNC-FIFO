// Top Module
`timescale 1ns / 1ps

module FIFO_TOP #(parameter ADDRSIZE = 4 ,
                  parameter DATASIZE = 8)(input write_clk,
                input write_reset_n,
                input write_inc,
                input [DATASIZE - 1:0] write_data,
                input read_clk ,
                input read_reset_n,
                input read_inc,
                output write_full,
                output read_empty,
                output [DATASIZE-1:0] read_data
    );
    
    wire [ADDRSIZE-1:0] write_addr , read_addr;
    wire [ADDRSIZE : 0] write_ptr , read_ptr;
    wire [ADDRSIZE : 0] wq2_read_ptr , rq2_write_ptr;
    
    FIFO_Memory #(DATASIZE , ADDRSIZE) fifo_mem(
                  .write_clk(write_clk),
                  .write_inc(write_inc),
                  .write_full(write_full),
                  .write_addr(write_addr),
                  .write_data(write_data),
                  .read_addr(read_addr),
                  .read_data(read_data)
                  );
                                
   // read to write Sync 
    Synchronizer #(ADDRSIZE +1) read_to_write_ff(
                   .dst_clk(write_clk),
                   .dst_reset_n(write_reset_n),
                   .ptr(read_ptr),
                   .out_ptr(wq2_read_ptr));
                   
    // write to read synchronizer
    Synchronizer #(ADDRSIZE +1) write_to_read_ff(
                   .dst_clk(read_clk),
                   .dst_reset_n(read_reset_n),
                   .ptr(write_ptr),
                   .out_ptr(rq2_write_ptr));         
                                                      
    Read_Pointer_Handler #(ADDRSIZE) read_handler(
                           .read_clk(read_clk),
                           .read_reset_n(read_reset_n),
                           .read_inc(read_inc),
                           .rq2_write_ptr(rq2_write_ptr),
                           .read_empty(read_empty),
                           .read_addr(read_addr),
                           .read_ptr(read_ptr)
                           );
                           
    Write_Pointer_Handler #(ADDRSIZE) write_handler(
                       .write_clk(write_clk),
                       .write_reset_n(write_reset_n),
                       .write_inc(write_inc),
                       .wq2_read_ptr(wq2_read_ptr),
                       .write_full(write_full),
                       .write_addr(write_addr),
                       .write_ptr(write_ptr)
                       );                                                                
endmodule
