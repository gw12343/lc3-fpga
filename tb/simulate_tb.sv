

module simulate_tb;

    logic sys_clk;
    logic rst_n;


    lc3 DUT (
        .sys_clk(sys_clk),
        .rst_n(rst_n)
    );



    task automatic reset_cpu(input logic [15:0] start);
        rst_n = 0;
        #10;
        rst_n = 1;
        DUT.pc.PC_OUT = start;
    endtask

    task automatic run_until_halt();
        while (DUT.pc.PC_OUT != 'h9926) begin
            @(posedge sys_clk);
        end
    endtask



    initial begin
        $dumpfile("waves.vcd");
        $dumpvars(0, simulate_tb);
    end

    initial begin
        sys_clk = 0;
        rst_n = 0;
        forever #5 sys_clk = ~sys_clk;
    end

    task automatic type_key(logic[6:0] key);
        DUT.mio.io_int.kb_key_in = key;
        DUT.mio.io_int.kb_valid = 1;
        #10
        DUT.mio.io_int.kb_valid = 0;

    endtask
 

    initial begin

        DUT.mio.ram['h9925] = 'h0FFF; // trap x25 exit infinite loop

        
        $readmemh("mem/trap_vector_table.mem", DUT.mio.ram, '0);

        // Start address is part of program.mem file
        $readmemh("mem/program.mem", DUT.mio.ram);
        
        reset_cpu(16'h3000);


        #1200

        type_key(7'("A"));
        #5000
        type_key(7'("B"));
         #5000
        type_key(7'("B"));
         #5000
        type_key(7'("A"));
         #5000
        type_key(7'("\n"));

        run_until_halt();


        $finish();
    end


    initial begin
        #100000;
        $error("TIMEOUT: program did not finish");
        $finish();
    end
endmodule




