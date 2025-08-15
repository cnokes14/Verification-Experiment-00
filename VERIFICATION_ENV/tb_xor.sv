// We have an ERROR_CHANCE_OUT_OF_10K / 10K chance to generate an error.
`define ERROR_CHANCE_OUT_OF_10K 50

// How many cycles are we running for?
`define NUM_CYCLES 500000

module tb_xor;

  import cv32e40s_pkg::*;

  // Inputs are standardized across both copies of the core.
  logic                          clk_i;
  logic                          rst_ni;
  logic                          scan_cg_en_i;
  logic [31:0]                   boot_addr_i;
  logic [31:0]                   dm_exception_addr_i;
  logic [31:0]                   dm_halt_addr_i;
  logic [31:0]                   mhartid_i;
  logic  [3:0]                   mimpid_patch_i;
  logic [31:0]                   mtvec_addr_i;
  logic                          instr_gnt_i, instr_rvalid_i, instr_err_i;
  logic [31:0]                   instr_rdata_i;
  logic                          instr_gntpar_i, instr_rvalidpar_i;
  logic [4:0]                    instr_rchk_i;
  logic                          data_gnt_i, data_rvalid_i, data_err_i;
  logic [31:0]                   data_rdata_i;
  logic                          data_gntpar_i, data_rvalidpar_i;
  logic [4:0]                    data_rchk_i;
  logic [31:0]                   irq_i;
  logic                          wu_wfe_i;
  logic                          clic_irq_i;
  logic [4:0]                    clic_irq_id_i;
  logic [7:0]                    clic_irq_level_i;
  logic [1:0]                    clic_irq_priv_i;
  logic                          clic_irq_shv_i;
  logic                          fencei_flush_ack_i;
  logic                          debug_req_i;
  logic                          fetch_enable_i;

  // Outputs for the core with NO errors
  logic                          instr_req_o_no_error, instr_dbg_o_no_error, instr_reqpar_o_no_error;
  logic [31:0]                   instr_addr_o_no_error;
  logic [1:0]                    instr_memtype_o_no_error;
  logic [2:0]                    instr_prot_o_no_error;
  logic [12:0]                   instr_achk_o_no_error;
  logic [63:0]                   mcycle_o_no_error;
  logic                          fencei_flush_req_o_no_error;
  logic                          alert_minor_o_no_error, alert_major_o_no_error;
  logic                          debug_havereset_o_no_error, debug_running_o_no_error, debug_halted_o_no_error, debug_pc_valid_o_no_error;
  logic [31:0]                   debug_pc_o_no_error;
  logic                          core_sleep_o_no_error;
  logic                          data_req_o_no_error, data_we_o_no_error, data_dbg_o_no_error, data_reqpar_o_no_error;
  logic [31:0]                   data_addr_o_no_error, data_wdata_o_no_error;
  logic [3:0]                    data_be_o_no_error;
  logic [1:0]                    data_memtype_o_no_error;
  logic [2:0]                    data_prot_o_no_error;
  logic [12:0]                   data_achk_o_no_error;

  // Outputs for the core WITH errors
  logic                          instr_req_o_with_error, instr_dbg_o_with_error, instr_reqpar_o_with_error;
  logic [31:0]                   instr_addr_o_with_error;
  logic [1:0]                    instr_memtype_o_with_error;
  logic [2:0]                    instr_prot_o_with_error;
  logic [12:0]                   instr_achk_o_with_error;
  logic [63:0]                   mcycle_o_with_error;
  logic                          fencei_flush_req_o_with_error;
  logic                          alert_minor_o_with_error, alert_major_o_with_error;
  logic                          debug_havereset_o_with_error, debug_running_o_with_error, debug_halted_o_with_error, debug_pc_valid_o_with_error;
  logic [31:0]                   debug_pc_o_with_error;
  logic                          core_sleep_o_with_error;
  logic                          data_req_o_with_error, data_we_o_with_error, data_dbg_o_with_error, data_reqpar_o_with_error;
  logic [31:0]                   data_addr_o_with_error, data_wdata_o_with_error;
  logic [3:0]                    data_be_o_with_error;
  logic [1:0]                    data_memtype_o_with_error;
  logic [2:0]                    data_prot_o_with_error;
  logic [12:0]                   data_achk_o_with_error;

  // XOR'd output
  logic                          instr_req_o_xor, instr_dbg_o_xor, instr_reqpar_o_xor;
  logic [31:0]                   instr_addr_o_xor;
  logic [1:0]                    instr_memtype_o_xor;
  logic [2:0]                    instr_prot_o_xor;
  logic [12:0]                   instr_achk_o_xor;
  logic [63:0]                   mcycle_o_xor;
  logic                          fencei_flush_req_o_xor;
  logic                          alert_minor_o_xor, alert_major_o_xor;
  logic                          debug_havereset_o_xor, debug_running_o_xor, debug_halted_o_xor, debug_pc_valid_o_xor;
  logic [31:0]                   debug_pc_o_xor;
  logic                          core_sleep_o_xor;
  logic                          data_req_o_xor, data_we_o_xor, data_dbg_o_xor, data_reqpar_o_xor;
  logic [31:0]                   data_addr_o_xor, data_wdata_o_xor;
  logic [3:0]                    data_be_o_xor;
  logic [1:0]                    data_memtype_o_xor;
  logic [2:0]                    data_prot_o_xor;
  logic [12:0]                   data_achk_o_xor;

  // ADDED FOR VERIFICATION EXPERIMENT
  logic [31:0]                   result_err_mask_i;
  logic [31:0]                   alu_o_no_error;
  logic [31:0]                   alu_o_with_error;
  logic [31:0]                   alu_o_xor;

  // FOR COMPARING CORE AND ALU OUTPUTS IN GOLDEN VS ACTUAL
  logic                          core_out_incorrect;
  logic                          alu_out_incorrect;

  // Find direct comparisons of values
  assign instr_req_o_xor = instr_req_o_no_error !== instr_req_o_with_error;
  assign instr_dbg_o_xor = instr_dbg_o_no_error !== instr_dbg_o_with_error;
  assign instr_reqpar_o_xor = instr_reqpar_o_no_error !== instr_reqpar_o_with_error;
  assign instr_addr_o_xor = instr_addr_o_no_error !== instr_addr_o_with_error;
  assign instr_memtype_o_xor = instr_memtype_o_no_error !== instr_memtype_o_with_error;
  assign instr_prot_o_xor = instr_prot_o_no_error !== instr_prot_o_with_error;
  assign instr_achk_o_xor = instr_achk_o_no_error !== instr_achk_o_with_error;
  assign mcycle_o_xor = mcycle_o_no_error !== mcycle_o_with_error;
  assign fencei_flush_req_o_xor = fencei_flush_req_o_no_error !== fencei_flush_req_o_with_error;
  assign alert_minor_o_xor = alert_minor_o_no_error !== alert_minor_o_with_error;
  assign alert_major_o_xor = alert_major_o_no_error !== alert_major_o_with_error;
  assign debug_havereset_o_xor = debug_havereset_o_no_error !== debug_havereset_o_with_error;
  assign debug_running_o_xor = debug_running_o_no_error !== debug_running_o_with_error;
  assign debug_halted_o_xor = debug_halted_o_no_error !== debug_halted_o_with_error;
  assign debug_pc_valid_o_xor = debug_pc_valid_o_no_error !== debug_pc_valid_o_with_error;
  assign debug_pc_o_xor = debug_pc_o_no_error !== debug_pc_o_with_error;
  assign core_sleep_o_xor = core_sleep_o_no_error !== core_sleep_o_with_error;
  assign data_req_o_xor = data_req_o_no_error !== data_req_o_with_error;
  assign data_we_o_xor = data_we_o_no_error !== data_we_o_with_error;
  assign data_dbg_o_xor = data_dbg_o_no_error !== data_dbg_o_with_error;
  assign data_reqpar_o_xor = data_reqpar_o_no_error !== data_reqpar_o_with_error;
  assign data_addr_o_xor = data_addr_o_no_error !== data_addr_o_with_error;
  assign data_wdata_o_xor = data_wdata_o_no_error !== data_wdata_o_with_error;
  assign data_be_o_xor = data_be_o_no_error !== data_be_o_with_error;
  assign data_memtype_o_xor = data_memtype_o_no_error !== data_memtype_o_with_error;
  assign data_prot_o_xor = data_prot_o_no_error !== data_prot_o_with_error;
  assign data_achk_o_xor = data_achk_o_no_error !== data_achk_o_with_error;

  // ADDED FOR VERIFICATION EXPERIMENT
  assign alu_o_xor = alu_o_no_error !== alu_o_with_error;

  // ADDED FOR CORE OUTPUT COMPARISON
  assign alu_out_incorrect = |alu_o_xor;
  assign core_out_incorrect = instr_req_o_xor || instr_req_o_xor || instr_reqpar_o_xor || |instr_addr_o_xor || |instr_memtype_o_xor || |instr_prot_o_xor ||
                |instr_achk_o_xor || mcycle_o_xor || fencei_flush_req_o_xor || alert_minor_o_xor || alert_major_o_xor || debug_havereset_o_xor || debug_running_o_xor ||
                debug_halted_o_xor || debug_pc_valid_o_xor || |debug_pc_o_xor || core_sleep_o_xor || data_req_o_xor || data_we_o_xor || data_dbg_o_xor ||
                data_reqpar_o_xor || |data_addr_o_xor || |data_wdata_o_xor || |data_be_o_xor || |data_memtype_o_xor || |data_prot_o_xor || |data_achk_o_xor;

  // DUT instantiation with NO injected errors
  cv32e40s_rtl_overtop no_error (
    .clk_i(clk_i),
    .rst_ni(rst_ni),
    .scan_cg_en_i(scan_cg_en_i),
    .boot_addr_i(boot_addr_i),
    .dm_exception_addr_i(dm_exception_addr_i),
    .dm_halt_addr_i(dm_halt_addr_i),
    .mhartid_i(mhartid_i),
    .mimpid_patch_i(mimpid_patch_i),
    .mtvec_addr_i(mtvec_addr_i),
    .instr_req_o(instr_req_o_no_error),
    .instr_gnt_i(instr_gnt_i),
    .instr_rvalid_i(instr_rvalid_i),
    .instr_addr_o(instr_addr_o_no_error),
    .instr_memtype_o(instr_memtype_o_no_error),
    .instr_prot_o(instr_prot_o_no_error),
    .instr_dbg_o(instr_dbg_o_no_error),
    .instr_rdata_i(instr_rdata_i),
    .instr_err_i(instr_err_i),
    .instr_reqpar_o(instr_reqpar_o_no_error),
    .instr_gntpar_i(instr_gntpar_i),
    .instr_rvalidpar_i(instr_rvalidpar_i),
    .instr_achk_o(instr_achk_o_no_error),
    .instr_rchk_i(instr_rchk_i),
    .data_req_o(data_req_o_no_error),
    .data_gnt_i(data_gnt_i),
    .data_rvalid_i(data_rvalid_i),
    .data_addr_o(data_addr_o_no_error),
    .data_be_o(data_be_o_no_error),
    .data_we_o(data_we_o_no_error),
    .data_wdata_o(data_wdata_o_no_error),
    .data_memtype_o(data_memtype_o_no_error),
    .data_prot_o(data_prot_o_no_error),
    .data_dbg_o(data_dbg_o_no_error),
    .data_rdata_i(data_rdata_i),
    .data_err_i(data_err_i),
    .data_reqpar_o(data_reqpar_o_no_error),
    .data_gntpar_i(data_gntpar_i),
    .data_rvalidpar_i(data_rvalidpar_i),
    .data_achk_o(data_achk_o_no_error),
    .data_rchk_i(data_rchk_i),
    .mcycle_o(mcycle_o_no_error),
    .irq_i(irq_i),
    .wu_wfe_i(wu_wfe_i),
    .clic_irq_i(clic_irq_i),
    .clic_irq_id_i(clic_irq_id_i),
    .clic_irq_level_i(clic_irq_level_i),
    .clic_irq_priv_i(clic_irq_priv_i),
    .clic_irq_shv_i(clic_irq_shv_i),
    .fencei_flush_req_o(fencei_flush_req_o_no_error),
    .fencei_flush_ack_i(fencei_flush_ack_i),
    .alert_minor_o(alert_minor_o_no_error),
    .alert_major_o(alert_major_o_no_error),
    .debug_req_i(debug_req_i),
    .debug_havereset_o(debug_havereset_o_no_error),
    .debug_running_o(debug_running_o_no_error),
    .debug_halted_o(debug_halted_o_no_error),
    .debug_pc_valid_o(debug_pc_valid_o_no_error),
    .debug_pc_o(debug_pc_o_no_error),
    .fetch_enable_i(fetch_enable_i),
    .core_sleep_o(core_sleep_o_no_error),
    .result_err_mask_i('b0),
    .alu_o(alu_o_no_error)
  );

  // DUT instantiation WITH injected errors
  cv32e40s_rtl_overtop with_error (
    .clk_i(clk_i),
    .rst_ni(rst_ni),
    .scan_cg_en_i(scan_cg_en_i),
    .boot_addr_i(boot_addr_i),
    .dm_exception_addr_i(dm_exception_addr_i),
    .dm_halt_addr_i(dm_halt_addr_i),
    .mhartid_i(mhartid_i),
    .mimpid_patch_i(mimpid_patch_i),
    .mtvec_addr_i(mtvec_addr_i),
    .instr_req_o(instr_req_o_with_error),
    .instr_gnt_i(instr_gnt_i),
    .instr_rvalid_i(instr_rvalid_i),
    .instr_addr_o(instr_addr_o_with_error),
    .instr_memtype_o(instr_memtype_o_with_error),
    .instr_prot_o(instr_prot_o_with_error),
    .instr_dbg_o(instr_dbg_o_with_error),
    .instr_rdata_i(instr_rdata_i),
    .instr_err_i(instr_err_i),
    .instr_reqpar_o(instr_reqpar_o_with_error),
    .instr_gntpar_i(instr_gntpar_i),
    .instr_rvalidpar_i(instr_rvalidpar_i),
    .instr_achk_o(instr_achk_o_with_error),
    .instr_rchk_i(instr_rchk_i),
    .data_req_o(data_req_o_with_error),
    .data_gnt_i(data_gnt_i),
    .data_rvalid_i(data_rvalid_i),
    .data_addr_o(data_addr_o_with_error),
    .data_be_o(data_be_o_with_error),
    .data_we_o(data_we_o_with_error),
    .data_wdata_o(data_wdata_o_with_error),
    .data_memtype_o(data_memtype_o_with_error),
    .data_prot_o(data_prot_o_with_error),
    .data_dbg_o(data_dbg_o_with_error),
    .data_rdata_i(data_rdata_i),
    .data_err_i(data_err_i),
    .data_reqpar_o(data_reqpar_o_with_error),
    .data_gntpar_i(data_gntpar_i),
    .data_rvalidpar_i(data_rvalidpar_i),
    .data_achk_o(data_achk_o_with_error),
    .data_rchk_i(data_rchk_i),
    .mcycle_o(mcycle_o_with_error),
    .irq_i(irq_i),
    .wu_wfe_i(wu_wfe_i),
    .clic_irq_i(clic_irq_i),
    .clic_irq_id_i(clic_irq_id_i),
    .clic_irq_level_i(clic_irq_level_i),
    .clic_irq_priv_i(clic_irq_priv_i),
    .clic_irq_shv_i(clic_irq_shv_i),
    .fencei_flush_req_o(fencei_flush_req_o_with_error),
    .fencei_flush_ack_i(fencei_flush_ack_i),
    .alert_minor_o(alert_minor_o_with_error),
    .alert_major_o(alert_major_o_with_error),
    .debug_req_i(debug_req_i),
    .debug_havereset_o(debug_havereset_o_with_error),
    .debug_running_o(debug_running_o_with_error),
    .debug_halted_o(debug_halted_o_with_error),
    .debug_pc_valid_o(debug_pc_valid_o_with_error),
    .debug_pc_o(debug_pc_o_with_error),
    .fetch_enable_i(fetch_enable_i),
    .core_sleep_o(core_sleep_o_with_error),
    .result_err_mask_i(result_err_mask_i),
    .alu_o(alu_o_with_error)
  );

  // HANDLE CLOCK
  initial begin
    #5ns clk_i = 1'b0;
    forever begin
        #5ns clk_i = ~clk_i;
    end
  end

  // HANDLE RESET
  initial begin
    #5ns rst_ni = 1'b0;
    #30ns rst_ni = 1'b1;
  end

  // HANDLE ERROR INJECTION
  initial begin
    result_err_mask_i = 'b0;
    @(posedge rst_ni);
    forever begin
        @(posedge clk_i);
        if ($urandom_range(1, 10000) <= `ERROR_CHANCE_OUT_OF_10K) begin
            std::randomize(result_err_mask_i) with { |result_err_mask_i == 1'b1; };
        end else begin
            result_err_mask_i = 'b0;
        end
    end
  end

  // RUN COMPARISON
  initial begin
    automatic int core_out_invalid_lst[$];
    automatic int alu_out_invalid_lst[$];
    
    // Open a log file.
    automatic string fname = $sformatf("VE_%0dCycles_%3.3fPercentError.txt", `NUM_CYCLES, `ERROR_CHANCE_OUT_OF_10K / 100.0);
    automatic int fout = $fopen(fname, "w");
    if(!fout) begin
        $display("File %s open failed with code %d! Giving up :(", fname, fout);
        $finish();
    end else begin
        $display("File %s opened with code %d.", fname, fout);
    end
    
    // Append all comparisons to a (massive) list.
    @(posedge rst_ni);
    for(int max_cycles = `NUM_CYCLES; max_cycles > 0; max_cycles--) begin
        core_out_invalid_lst.push_back(core_out_incorrect);
        alu_out_invalid_lst.push_back(alu_out_incorrect);
        @(posedge clk_i);
    end
    
    // Write the output errors from the CORE
    $fwrite(fout, "core_errors = [");
    foreach (core_out_invalid_lst[index]) begin
        if(index == 0) begin
            $fwrite(fout, "%0d", core_out_invalid_lst[index]);
        end else begin
            $fwrite(fout, ", %0d", core_out_invalid_lst[index]);
        end
    end
    $fwrite(fout, "]\n");
    
    // Write the output errors from the ALU
    $fwrite(fout, "alu_errors = [");
    foreach (alu_out_invalid_lst[index]) begin
        if(index == 0) begin
            $fwrite(fout, "%0d", alu_out_invalid_lst[index]);
        end else begin
            $fwrite(fout, ", %0d", alu_out_invalid_lst[index]);
        end
    end
    $fwrite(fout, "]\n");
    
    // Done; close the file and exit safely.
    $fclose(fout);
    $finish();
  end

  // RUN RANDOMIZATION on NORMAL INPUTS
  initial begin
    @(posedge rst_ni);
    forever begin
        @(negedge clk_i);
        std::randomize(instr_gnt_i);
        std::randomize(instr_rvalid_i);
        std::randomize(instr_err_i);
        std::randomize(instr_rdata_i);
        std::randomize(instr_gntpar_i);
        std::randomize(instr_rvalidpar_i);
        std::randomize(instr_rchk_i);
        std::randomize(data_gnt_i);
        std::randomize(data_rvalid_i);
        std::randomize(data_err_i);
        std::randomize(data_rdata_i);
        std::randomize(data_gntpar_i);
        std::randomize(data_rvalidpar_i);
        std::randomize(data_rchk_i);
        std::randomize(irq_i);
        std::randomize(wu_wfe_i);
        std::randomize(clic_irq_i);
        std::randomize(clic_irq_id_i);
        std::randomize(clic_irq_level_i);
        std::randomize(clic_irq_priv_i);
        std::randomize(clic_irq_shv_i);
        std::randomize(fencei_flush_ack_i);
        @(posedge clk_i);
    end
  end

  // GIVE INITIAL VALUES TO EVERYTHING
  initial begin
    clk_i = 'b0;
    rst_ni = 'b0;
    scan_cg_en_i = 'b0;
    boot_addr_i = 'b0;
    dm_exception_addr_i = 'b0;
    dm_halt_addr_i = 'b0;
    mhartid_i = 'b0;
    mimpid_patch_i = 'b0;
    mtvec_addr_i = 'b0;
    instr_gnt_i = 'b0;
    instr_rvalid_i = 'b0;
    instr_err_i = 'b0;
    instr_rdata_i = 'b0;
    instr_gntpar_i = 'b0;
    instr_rvalidpar_i = 'b0;
    instr_rchk_i = 'b0;
    data_gnt_i = 'b0;
    data_rvalid_i = 'b0;
    data_err_i = 'b0;
    data_rdata_i = 'b0;
    data_gntpar_i = 'b0;
    data_rvalidpar_i = 'b0;
    data_rchk_i = 'b0;
    irq_i = 'b0;
    wu_wfe_i = 'b0;
    clic_irq_i = 'b0;
    clic_irq_id_i = 'b0;
    clic_irq_level_i = 'b0;
    clic_irq_priv_i = 'b0;
    clic_irq_shv_i = 'b0;
    fencei_flush_ack_i = 'b0;
    debug_req_i = 'b0;
    fetch_enable_i = 'b1;
  end

endmodule
