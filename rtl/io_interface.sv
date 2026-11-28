// Keyboard and screen registers for the LC3 computer.
// 11/18/2026
// Gabriel West
// gwest9@illinois.edu

module io_interface #(
    parameter int unsigned BUS_WIDTH = 16
)(
    input logic sys_clk,
    input logic rst_n,

    input logic[BUS_WIDTH-1:0] addr,
    input logic[BUS_WIDTH-1:0] mdr_val,
    input logic[BUS_WIDTH-1:0] MEM_OUT,
    input logic control_mio,
    input logic control_w_nr,

    output logic[BUS_WIDTH-1:0] MEM_MUX_OUT,
    output logic mem_en
);


localparam logic [1:0] MUX_KBSR = 2'b00;
localparam logic [1:0] MUX_KBDR = 2'b01;
localparam logic [1:0] MUX_DSR = 2'b10;
localparam logic [1:0] MUX_MEM = 2'b11;

logic [BUS_WIDTH-1:0] KBDR;
logic [BUS_WIDTH-1:0] KBSR;
logic [BUS_WIDTH-1:0] DDR;
logic [BUS_WIDTH-1:0] DSR;

logic load_kbsr;
logic load_dsr;
logic load_ddr;
logic[1:0] in_mux_s;
logic read_kbdr;

mem_map mmio (
    .addr        (addr),
    .control_mio (control_mio),
    .control_w_nr(control_w_nr),
    .load_kbsr   (load_kbsr),
    .load_dsr    (load_dsr),
    .load_ddr    (load_ddr),
    .mem_en      (mem_en),
    .in_mux_s    (in_mux_s),
    .read_kbdr (read_kbdr)
);

//TODO uart implementation
logic disp_done;  // input
logic disp_valid; // output 

logic kb_valid;       //input
logic[6:0] kb_key_in; // input

assign disp_done = 0;



always_comb begin
    unique case (in_mux_s)
        MUX_KBSR: MEM_MUX_OUT = KBSR;
        MUX_KBDR: MEM_MUX_OUT = KBDR;
        MUX_DSR: MEM_MUX_OUT = DSR;
        MUX_MEM: MEM_MUX_OUT = MEM_OUT;
    endcase

    // hide warning
    assert (DDR == DDR);
    assert (disp_valid == disp_valid); 
    assert (disp_done == disp_done);
end

always_ff @(posedge sys_clk or negedge rst_n) begin
    if(!rst_n) begin
        KBDR <= 0;
        KBSR <= 0;
        DDR <= 0;
        DSR <= 16'h8000;
        disp_valid <= 1'b0;
    end else begin
        disp_valid <= 1'b0;

        // only interrupt bits writable
        if(load_kbsr)
             KBSR[14] <= mdr_val[14];
        if(load_dsr)
            DSR[14] <= mdr_val[14]; 


        // read or accept new key
        if(kb_valid) begin
            KBDR <= {9'b0, kb_key_in}; // accept ascii value
            KBSR[15] <= 1;    
        end else if(read_kbdr) begin
            KBSR[15] <= 0;
        end


        if(load_ddr && DSR[15])begin
            DDR <= mdr_val;
            DSR[15] <= 0;
            disp_valid <= 1;
        end

        if (disp_done)
            DSR[15] <= 1;
    
    end
end


endmodule
