module cpu(input logic clk, input logic rst, input logic[17:0] io_in, output logic [31:0] io_out);
  logic[63:0] instruction_mem [2047:0];
  logic[63:0] instruction_EX;
  initial $readmemh("vliw_hexcode.txt", instruction_mem);

  logic[11:0] PC_FETCH;
  logic[11:0] PC_EX;
  logic [31:0] io_WB;
  logic [4:0] regdest_WB;
  logic [6:0] opcode;
  logic [4:0] rd, rs1, rs2;
  logic [2:0] funct3;
  logic [6:0] funct7;
  logic [11:0] csr, imm;
  logic [19:0] imm_u;
  logic [4:0] shamt;
  logic alusrc_EX;
  logic regwrite_EX;
  logic [1:0] regsel_EX;
  logic [1:0] regsel_WB;
  logic gpio_we;
  logic [3:0] aluop_EX;
  logic [31:0] writedata_EX;
  logic [31:0] writedata_WB;
  logic [4:0] writeaddr_WB;
  logic regwrite_WB;
  logic [31:0] rs1_data, rs2_data;
  logic [31:0] alu_output_EX;
  logic [31:0] alu_output_WB;
  logic [31:0] upper_imm_EX;
  logic [31:0] upper_imm_WB;
  logic [31:0] alu_srcdata_EX;
  logic [11:0] jal_addr_EX;
  logic [11:0] branch_addr_EX;
  logic [11:0] jalr_addr_EX;
  logic [1:0] pcsrc_EX;
  logic stall_FETCH;
  logic stall_EX;

  /*
  * SIGNALS FOR ODD NUMBERED INSTRUCTIONS
  */
  logic [4:0] rd_odd, rs1_odd, rs2_odd;
  logic [31:0] io_WB_odd;
  logic [4:0] regdest_WB_odd;
  logic [6:0] opcode_odd;
  logic [2:0] funct3_odd;
  logic [6:0] funct7_odd;
  logic [11:0] csr_odd, imm_odd;
  logic [19:0] imm_u_odd;
  logic [4:0] shamt_odd;
  logic alusrc_EX_odd;
  logic regwrite_EX_odd;
  logic [1:0] regsel_EX_odd;
  logic [1:0] regsel_WB_odd;
  logic gpio_we_odd;
  logic [3:0] aluop_EX_odd;
  logic [31:0] writedata_EX_odd;
  logic [31:0] writedata_WB_odd;
  logic [4:0] writeaddr_WB_odd;
  logic regwrite_WB_odd;
  logic [31:0] rs1_data_odd, rs2_data_odd;
  logic [31:0] alu_output_EX_odd;
  logic [31:0] alu_output_WB_odd;
  logic [31:0] upper_imm_EX_odd;
  logic [31:0] upper_imm_WB_odd;
  logic [31:0] alu_srcdata_EX_odd;
  logic [11:0] jal_addr_EX_odd;
  logic [11:0] branch_addr_EX_odd;
  logic [11:0] jalr_addr_EX_odd;
  logic stall_FETCH_odd;
  logic stall_EX_odd;
  logic [1:0] pcsrc_EX_odd;



  always_ff @(posedge clk) begin
    if(~rst) begin
      instruction_EX <= 64'b0;
      PC_FETCH <= 12'b0;
    end

    else begin
      instruction_EX <= instruction_mem[PC_FETCH[11:1]];
      // need to add logic to handle branch instructions
      case(pcsrc_EX)
        2'd0: PC_FETCH <= PC_FETCH + 12'd2;
        2'd1: PC_FETCH <= jal_addr_EX;
        2'd2: PC_FETCH <= branch_addr_EX;
        2'd3: PC_FETCH <= jalr_addr_EX;
      endcase

      PC_EX <= PC_FETCH;
    end
  end
  
  
  // instantiate decoder and control unit
  instr_decode decoder(
    .instruction(instruction_EX[63:32]),
    .opcode(opcode),
    .rd(rd),
    .rs1(rs1),
    .rs2(rs2),
    .funct3(funct3),
    .funct7(funct7),
    .csr(csr),
    .imm(imm),
    .imm_u(imm_u),
    .shamt(shamt)
  );

  // instantiate decoder and control unit
  instr_decode decoder2(
    .instruction(instruction_EX[31:0]),
    .opcode(opcode_odd),
    .rd(rd_odd),
    .rs1(rs1_odd),
    .rs2(rs2_odd),
    .funct3(funct3_odd),
    .funct7(funct7_odd),
    .csr(csr_odd),
    .imm(imm_odd),
    .imm_u(imm_u_odd),
    .shamt(shamt_odd)
  );


  assign upper_imm_EX = {imm_u, 12'b0};
  assign upper_imm_EX_odd = {imm_u_odd, 12'b0};

  control_unit control_unit(
    .instruction_EX(instruction_EX[63:32]),
    .opcode(opcode),
    .funct3(funct3),
    .funct7(funct7),
    .csr(csr),
    .PC_EX(PC_EX),
    .R_EX(alu_output_EX),
    .rs1_data(rs1_data),
    .alusrc(alusrc_EX),
    .stall_EX(stall_EX),
    .regwrite(regwrite_EX),
    .regsel(regsel_EX),
    .aluop(aluop_EX),
    .gpio_we(gpio_we),
    .stall_FETCH(stall_FETCH),
    .pcsrc_EX(pcsrc_EX),
    .jal_addr_EX(jal_addr_EX),
    .branch_addr_EX(branch_addr_EX),
    .jalr_addr_EX(jalr_addr_EX)
  );

  // programs should not have branch/jump instructions for odd numbered
  // instructions
  control_unit control_unit2(
    .instruction_EX(instruction_EX[31:0]),
    .opcode(opcode_odd),
    .funct3(funct3_odd),
    .funct7(funct7_odd),
    .csr(csr_odd),
    .PC_EX(PC_EX),
    .R_EX(alu_output_EX_odd),
    .rs1_data(rs1_data_odd),
    .alusrc(alusrc_EX_odd),
    .stall_EX(stall_EX_odd),
    .regwrite(regwrite_EX_odd),
    .regsel(regsel_EX_odd),
    .aluop(aluop_EX_odd),
    .gpio_we(gpio_we_odd),
    .stall_FETCH(stall_FETCH_odd),
    .pcsrc_EX(pcsrc_EX_odd),
    .jal_addr_EX(jal_addr_EX_odd),
    .branch_addr_EX(branch_addr_EX_odd),
    .jalr_addr_EX(jalr_addr_EX_odd)
  );




  // instantiate regfile and alu
  regfile regfile(
    .clk(clk),
    .we(regwrite_WB),
    .we2(regwrite_WB_odd),
    .readaddr1(rs1),
    .readaddr2(rs2),
    .readaddr3(rs1_odd),
    .readaddr4(rs2_odd),
    .writeaddr(writeaddr_WB),
    .writeaddr2(writeaddr_WB_odd),
    .writedata(writedata_WB),
    .writedata2(writedata_WB_odd),
    .readdata1(rs1_data),
    .readdata2(rs2_data),
    .readdata3(rs1_data_odd),
    .readdata4(rs2_data_odd),
  );

  logic zero;
  alu alu(
    .A(rs1_data),
    .B(alusrc_EX ? {{20{imm[11]}}, imm} : rs2_data),
    .op(aluop_EX),
    .R(alu_output_EX),
    .zero(zero)
  );

  logic zero_odd;
  alu alu2(
    .A(rs1_data_odd),
    .B(alusrc_EX_odd ? {{20{imm_odd[11]}}, imm_odd} : rs2_data_odd),
    .op(aluop_EX_odd),
    .R(alu_output_EX_odd),
    .zero(zero_odd)
  );


  always_comb begin
    if (regsel_WB == 2'b0) writedata_WB = io_WB;
    else if (regsel_WB == 2'b01) writedata_WB = upper_imm_WB;
    else if (regsel_WB == 2'b10) writedata_WB = alu_output_WB;
    else if (regsel_WB == 2'd3) writedata_WB = {20'b0, PC_EX};
    else writedata_WB = 32'b0;

    if (regsel_WB_odd == 2'b0) writedata_WB_odd = io_WB_odd;
    else if (regsel_WB_odd == 2'b01) writedata_WB_odd = upper_imm_WB_odd;
    else if (regsel_WB_odd == 2'b10) writedata_WB_odd = alu_output_WB_odd;
    else if (regsel_WB_odd == 2'd3) writedata_WB_odd = {20'b0, PC_EX};
    else writedata_WB_odd = 32'b0;

  end

  // pipeline registers
  always_ff @(posedge clk) begin
    // register write address and write enable
    writeaddr_WB <= rd;
    regwrite_WB <= regwrite_EX;
    writeaddr_WB_odd <= rd_odd;
    regwrite_WB_odd <= regwrite_EX_odd;


    // ALU result, write to register
    alu_output_WB <= alu_output_EX;
    alu_output_WB_odd <= alu_output_EX_odd;

    // register selection
    regsel_WB <= regsel_EX;
    regsel_WB_odd <= regsel_EX_odd;

    // for lui instruction, write to register
    upper_imm_WB <= upper_imm_EX;
    upper_imm_WB_odd <= upper_imm_EX_odd;

    // for writing switches to register
    io_WB <= {14'b0, io_in};
    io_WB_odd <= {14'b0, io_in};

    // delay the stall signal so that the next instruction will be a no op
    stall_EX <= stall_FETCH;
    stall_EX_odd <= stall_FETCH_odd;

    if (gpio_we) io_out <= rs1_data;
    if (gpio_we_odd) io_out <= rs1_data_odd;
  end

endmodule
