// Read Pointer Handler
`timescale 1ns / 1ps


module Read_Pointer_Handler #(parameter ADDRSIZE = 4)(input read_clk,
                            input read_reset_n,
                            input read_inc,
                            input [ADDRSIZE:0] rq2_write_ptr,
                            output reg read_empty,
                            output [ADDRSIZE-1:0] read_addr,
                            output reg [ADDRSIZE:0] read_ptr                                                                                           
    );
    
    reg [ADDRSIZE:0] b_ptr;
    reg [ADDRSIZE:0] next_gray_ptr , next_b_ptr;
    wire read_empty_val;
    
    assign read_addr = b_ptr[ADDRSIZE-1:0];    // Read Address
    
    always@( posedge read_clk or negedge read_reset_n) begin
        if(!read_reset_n)begin
            read_empty<=1'b1;
            b_ptr  <= 0;
            read_ptr <= 0;
        end
        
        else begin 
            read_empty <= read_empty_val;
            b_ptr <= next_b_ptr;
            read_ptr <= next_gray_ptr;
        end
    end
    
    always@(*) begin                       // Generating Next Binary and Gray Countes 
        next_b_ptr    = b_ptr;
        next_gray_ptr = read_ptr;
        
        if(read_inc && !read_empty) begin
            next_b_ptr = b_ptr + 1;
            next_gray_ptr = (next_b_ptr >> 1) ^ next_b_ptr;
        end              
    end
    
    // check empty condition
    assign read_empty_val = (rq2_write_ptr == next_gray_ptr);  
endmodule
