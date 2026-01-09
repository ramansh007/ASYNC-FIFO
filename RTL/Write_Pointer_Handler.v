// Write Pointer Handler
`timescale 1ns / 1ps


module Write_Pointer_Handler #(parameter ADDRSIZE = 4)(input write_clk,
                               input write_reset_n,
                               input write_inc,
                               input [ADDRSIZE:0] wq2_read_ptr,
                               output reg write_full,
                               output [ADDRSIZE-1:0] write_addr,
                               output reg [ADDRSIZE:0] write_ptr                             
    );
    reg [ADDRSIZE:0] b_ptr;
    reg [ADDRSIZE:0] next_gray_ptr , next_b_ptr;
    wire write_full_val;
    
    assign write_addr = b_ptr[ADDRSIZE-1:0];  // Write Address

    always@( posedge write_clk or negedge write_reset_n) begin
        if(!write_reset_n)begin
            write_full<=1'b0;
            b_ptr  <= 0;
            write_ptr <= 0;
        end
        
        else begin 
            write_full <= write_full_val;
            b_ptr <= next_b_ptr;
            write_ptr <= next_gray_ptr;
        end
    end
     
    always@(*) begin                          // Generating next Binary and Gray Counts
        next_b_ptr    = b_ptr;
        next_gray_ptr = write_ptr;
        
        if(write_inc && !write_full) begin
            next_b_ptr = b_ptr + 1;
            next_gray_ptr = (next_b_ptr >> 1) ^ next_b_ptr;
        end              
    end
    
    // Full condition 
    assign write_full_val = (next_gray_ptr=={~wq2_read_ptr[ADDRSIZE:ADDRSIZE-1], wq2_read_ptr[ADDRSIZE-2:0]});
endmodule
