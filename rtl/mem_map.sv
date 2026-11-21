// Memory map for the LC3 computer.
// 11/18/2026
// Gabriel West
// gwest9@illinois.edu

module mem_map 
    import lc3_pkg::*;
#(
    parameter int unsigned ADDRESS_SIZE = 16    
)(
    input logic[ADDRESS_SIZE-1:0] addr,
    input logic control_mio,
    input logic control_w_nr,

    output logic load_kbsr,
    output logic load_dsr,
    output logic load_ddr,
    output logic mem_en,

    output logic[1:0] in_mux_s
);

    localparam logic [1:0] MUX_KBSR = 2'b00;
    localparam logic [1:0] MUX_KBDR = 2'b01;
    localparam logic [1:0] MUX_DSR = 2'b10;
    localparam logic [1:0] MUX_MEM = 2'b11;


    // Select between 
    always_comb begin
        if(!control_mio) begin
            load_kbsr = '0;
            load_dsr = '0;
            load_ddr = '0;
            mem_en = '0;
            in_mux_s = '0;
        end else begin
            if(addr == ADDRESS_SIZE'('hfe00)) begin
                load_kbsr = control_w_nr;
                load_dsr  = '0;
                load_ddr  = '0;
                mem_en    = '0;

                in_mux_s = MUX_KBSR;
            end else if(addr == ADDRESS_SIZE'('hfe02)) begin
                load_kbsr = '0;
                load_dsr  = '0;
                load_ddr  = '0;
                mem_en    = '0;
                
                in_mux_s = MUX_KBDR;
            end else if(addr == ADDRESS_SIZE'('hfe04)) begin
                load_kbsr = '0;
                load_dsr  = control_w_nr;
                load_ddr  = '0;
                mem_en    = '0;
                
                in_mux_s = MUX_DSR;
            end else if(addr == ADDRESS_SIZE'('hfe06)) begin
                load_kbsr = '0;
                load_dsr  = '0;
                load_ddr  = control_w_nr;
                mem_en    = '0;

                // dont care
                in_mux_s = '0;
            end else begin
                load_kbsr = '0;
                load_dsr  = '0;
                load_ddr  = '0;
                mem_en    = '1;
                
                in_mux_s = MUX_MEM;
            end
                
        end
    end


endmodule : mem_map
