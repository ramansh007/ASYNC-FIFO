`timescale 1ns / 1ps

module tb_simple_write;

    parameter DATASIZE = 8;
    parameter ADDRSIZE = 4;

    reg write_clk;
    reg write_reset_n;
    reg write_inc;
    reg [DATASIZE-1:0] write_data;
    
    reg read_clk;
    reg read_reset_n;
    reg read_inc;

    wire write_full;
    wire read_empty;
    wire [DATASIZE-1:0] read_data;

    FIFO_TOP #(
        .DATASIZE(DATASIZE),
        .ADDRSIZE(ADDRSIZE)
    ) uut (
        .write_clk(write_clk), 
        .write_reset_n(write_reset_n), 
        .write_inc(write_inc), 
        .write_data(write_data), 
        .read_clk(read_clk), 
        .read_reset_n(read_reset_n), 
        .read_inc(read_inc), 
        .write_full(write_full), 
        .read_empty(read_empty), 
        .read_data(read_data)
    );

    initial write_clk = 0;
    always #5 write_clk = ~write_clk; 

    initial read_clk = 0;
    always #10 read_clk = ~read_clk;

    // 6. Main Test
    integer i;
    
    initial begin
        write_reset_n = 0;
        read_reset_n = 0;
        write_inc = 0; 
        read_inc = 0;
        write_data = 0;

        $display("--- SIMULATION START ---");

        #50;
        write_reset_n = 1; read_reset_n = 1;
        #50;

        // ---------------------------------------------------------
        // PART 1: FILL THE FIFO
        // ---------------------------------------------------------
        $display("[%0t] PART 1: Starting WRITE Loop...", $time);

        for (i = 0; i < 20; i = i + 1) begin
            @(negedge write_clk);
            if (!write_full) begin
                write_inc = 1;
                write_data = i * 5;
                $display("Time: %0t | Write: %0d", $time, write_data);
            end else begin
                write_inc = 1;
                $display("Time: %0t | FIFO FULL! (Data ignored)", $time);
            end
        end
        
        // Stop Writing
        @(negedge write_clk);
        write_inc = 0;
        
        // Wait for synchronization
        $display("[%0t] Waiting for synchronization...", $time);
        #200; 

        // ---------------------------------------------------------
        // PART 2: EMPTY THE FIFO
        // ---------------------------------------------------------
        $display("[%0t] PART 2: Starting READ Loop...", $time);

        for (i = 0; i < 20; i = i + 1) begin
            @(negedge read_clk); 
            if (!read_empty) begin
                read_inc = 1;
            end else begin
                read_inc = 0; 
                $display("Time: %0t | FIFO EMPTY! Stopped reading.", $time);
            end
            
            @(negedge read_clk); 
            read_inc = 0; 
        end

        #200;
        
        // ---------------------------------------------------------
        // PART 3: CONCURRENT READ AND WRITE
        // ---------------------------------------------------------
        $display("---------------------------------------");
        $display("[%0t] PART 3: Starting CONCURRENT Test...", $time);
        $display("---------------------------------------");

        // Step A: Reset the FIFO to clean state
        write_reset_n = 0; read_reset_n = 0;
        #50;
        write_reset_n = 1; read_reset_n = 1;
        #50;

        // Step B: Run Write and Read in Parallel
        fork
            // --- PROCESS 1: WRITER (Writes 10 items) ---
            begin
                repeat(10) begin
                    @(negedge write_clk);
                    if (!write_full) begin
                        write_inc = 1;
                        write_data = write_data + 1; // 1, 2, 3...
                        $display("Time: %0t | [CONCURRENT] Write: %0d", $time, write_data);
                    end
                    @(negedge write_clk);
                    write_inc = 0; 
                    #20; // Small delay between writes
                end
            end

            // --- PROCESS 2: READER (Reads 10 items) ---
            begin
                // Wait a tiny bit so FIFO has at least 1 item
                #60; 
                repeat(10) begin
                    @(negedge read_clk);
                    if (!read_empty) begin
                        read_inc = 1;
                    end
                    @(negedge read_clk);
                    read_inc = 0;
                    #20; 
                end
            end
        join

        #200;
        $display("--- SIMULATION END ---");
        $finish;
    end
    
    // ---------------------------------------------------------
    // MONITOR: Prints data exactly when it comes out of valid memory
    // ---------------------------------------------------------
    always @(posedge read_clk) begin
        if (read_inc && !read_empty) begin
            $display("Time: %0t | [CONCURRENT] Read Data OUT: %0d", $time, read_data);
        end
    end

endmodule