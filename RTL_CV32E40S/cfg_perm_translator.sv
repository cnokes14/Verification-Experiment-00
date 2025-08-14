// https://riscv.org/wp-content/uploads/2017/05/riscv-privileged-v1.10.pdf
// https://github.com/riscvarchive/riscv-tee/blob/main/Smepmp/Proposal.adoc
module cfg_perm_translator(
        input logic i_lock,
        input logic i_exec,
        input logic i_read,
        input logic i_write,
        input logic i_mml,
        
        // Vectors by permission level.
        // 00 - PRIV_LVL_U
        // 01 - PRIV_LVL_S
        // 10 - PRIV_LVL_H
        // 11 - PRIV_LVL_M
        output logic[3:0] o_exec,
        output logic[3:0] o_read,
        output logic[3:0] o_write
    );
    // internal signals
    logic[3:0] l_exec;
    logic[3:0] l_read;
    logic[3:0] l_write;
    
    assign o_exec = l_exec;
    assign o_read = l_read;
    assign o_write = l_write;
    
    always @(*) begin
        // assume no permissions
        l_exec = 'b0;
        l_read = 'b0;
        l_write = 'b0;
        if(~i_mml) begin
            l_exec = 4'hF * i_exec;
            l_read = 4'hF * i_read;
            l_write = 4'hF * i_write;
            // when unlocked, M-mode transactions don't need to adhere to these rules
            if(~i_lock) begin
                l_exec[2'b11]   = 1'b1;
                l_read[2'b11]   = 1'b1;
                l_write[2'b11]  = 1'b1;
            end
        end else begin
            case({i_lock, i_read, i_write, i_exec})
                4'b0000 : begin
                    // empty case -- inaccessible region
                end
                4'b0001 : begin
                    l_exec[2'b00]   = 1'b1;
                    l_exec[2'b01]   = 1'b1;
                    l_exec[2'b10]   = 1'b1; // TODO : What do we do with H-level accesses?
                end
                4'b0010 : begin
                    l_read[2'b00]   = 1'b1;
                    l_read[2'b01]   = 1'b1;
                    l_read[2'b10]   = 1'b1; // TODO : What do we do with H-level accesses?
                    l_read[2'b11]   = 1'b1;
                    l_write[2'b11]  = 1'b1;
                end
                4'b0011 : begin
                    l_read[2'b00]   = 1'b1;
                    l_write[2'b00]  = 1'b1;
                    l_read[2'b01]   = 1'b1;
                    l_write[2'b01]  = 1'b1;
                    l_read[2'b10]   = 1'b1; // TODO : What do we do with H-level accesses?
                    l_write[2'b10]   = 1'b1; // TODO : What do we do with H-level accesses?
                    l_read[2'b11]   = 1'b1;
                    l_write[2'b11]  = 1'b1;
                end
                4'b0100 : begin
                    l_read[2'b00]   = 1'b1;
                    l_read[2'b01]   = 1'b1;
                    l_read[2'b10]   = 1'b1; // TODO : What do we do with H-level accesses?
                end
                4'b0101 : begin
                    l_read[2'b00]   = 1'b1;
                    l_read[2'b01]   = 1'b1;
                    l_read[2'b10]   = 1'b1; // TODO : What do we do with H-level accesses?
                    l_exec[2'b00]   = 1'b1;
                    l_exec[2'b01]   = 1'b1;
                    l_exec[2'b10]   = 1'b1; // TODO : What do we do with H-level accesses?
                end
                4'b0110 : begin
                    l_read[2'b00]   = 1'b1;
                    l_read[2'b01]   = 1'b1;
                    l_read[2'b10]   = 1'b1; // TODO : What do we do with H-level accesses?
                    l_write[2'b00]  = 1'b1;
                    l_write[2'b01]  = 1'b1;
                    l_write[2'b10]   = 1'b1; // TODO : What do we do with H-level accesses?
                end
                4'b0111 : begin
                    l_read[2'b00]   = 1'b1;
                    l_read[2'b01]   = 1'b1;
                    l_read[2'b10]   = 1'b1; // TODO : What do we do with H-level accesses?
                    l_write[2'b00]  = 1'b1;
                    l_write[2'b01]  = 1'b1;
                    l_write[2'b10]   = 1'b1; // TODO : What do we do with H-level accesses?
                    l_exec[2'b00]   = 1'b1;
                    l_exec[2'b01]   = 1'b1;
                    l_exec[2'b10]   = 1'b1; // TODO : What do we do with H-level accesses?
                end
                4'b1000 : begin
                    // empty case -- inaccessible region
                end
                4'b1001 : begin
                    l_exec[2'b11]   = 1'b1;
                end
                4'b1010 : begin
                    l_exec[2'b00]   = 1'b1;
                    l_exec[2'b01]   = 1'b1;
                    l_exec[2'b10]   = 1'b1; // TODO : What do we do with H-level accesses?
                    l_exec[2'b11]   = 1'b1;
                end
                4'b1011 : begin
                    l_exec[2'b00]   = 1'b1;
                    l_exec[2'b01]   = 1'b1;
                    l_exec[2'b10]   = 1'b1; // TODO : What do we do with H-level accesses?
                    l_read[2'b11]   = 1'b1;
                    l_exec[2'b11]   = 1'b1;
                end
                4'b1100 : begin
                    l_read[2'b11]   = 1'b1;
                end
                4'b1101 : begin
                    l_read[2'b11]   = 1'b1;
                    l_exec[2'b11]   = 1'b1;
                end
                4'b1110 : begin
                    l_read[2'b11]   = 1'b1;
                    l_write[2'b11]  = 1'b1;
                end
                4'b1111 : begin
                    l_read[2'b00]   = 1'b1;
                    l_read[2'b01]   = 1'b1;
                    l_read[2'b10]   = 1'b1; // TODO : What do we do with H-level accesses?
                    l_read[2'b11]   = 1'b1;
                end
            endcase
        end
    end
endmodule
