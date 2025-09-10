`default_nettype none

/*
 * Multi-Peripheral Wishbone Wrapper
 * 
 * Integrates multiple peripherals with Wishbone bus interface:
 * - 4x SPI Master controllers at 0x30000000
 * - 2x I2C controllers at 0x30001000  
 * - 16-channel PWM controller at 0x30002000
 */

module multi_periph_wb_wrapper (
`ifdef USE_POWER_PINS
    inout VPWR,
    inout VGND,
`endif

    // Wishbone Slave ports (WB MI A)
    input wire wb_clk_i,
    input wire wb_rst_i,
    input wire wbs_stb_i,
    input wire wbs_cyc_i,
    input wire wbs_we_i,
    input wire [3:0] wbs_sel_i,
    input wire [31:0] wbs_dat_i,
    input wire [31:0] wbs_adr_i,
    output reg wbs_ack_o,
    output reg [31:0] wbs_dat_o,

    // Interrupt outputs
    output wire [2:0] user_irq,

    // SPI Master interfaces
    input wire [3:0] spi_miso,
    output wire [3:0] spi_mosi,
    output wire [3:0] spi_csb,
    output wire [3:0] spi_sclk,

    // I2C interfaces  
    input wire [1:0] i2c_scl_i,
    output wire [1:0] i2c_scl_o,
    output wire [1:0] i2c_scl_oen_o,
    input wire [1:0] i2c_sda_i,
    output wire [1:0] i2c_sda_o,
    output wire [1:0] i2c_sda_oen_o,

    // PWM outputs (only 14 channels connected to pads)
    output wire [15:0] pwm_out
);

    // Address decode signals
    wire spi_sel = (wbs_adr_i[31:12] == 20'h30000);  // 0x30000xxx
    wire i2c_sel = (wbs_adr_i[31:12] == 20'h30001);  // 0x30001xxx  
    wire pwm_sel = (wbs_adr_i[31:12] == 20'h30002);  // 0x30002xxx

    // Individual peripheral selects
    wire spi0_sel = spi_sel && (wbs_adr_i[11:8] == 4'h0);  // 0x30000000-0x300000FF
    wire spi1_sel = spi_sel && (wbs_adr_i[11:8] == 4'h1);  // 0x30000100-0x300001FF
    wire spi2_sel = spi_sel && (wbs_adr_i[11:8] == 4'h2);  // 0x30000200-0x300002FF
    wire spi3_sel = spi_sel && (wbs_adr_i[11:8] == 4'h3);  // 0x30000300-0x300003FF

    wire i2c0_sel = i2c_sel && (wbs_adr_i[11:8] == 4'h0);  // 0x30001000-0x300010FF
    wire i2c1_sel = i2c_sel && (wbs_adr_i[11:8] == 4'h1);  // 0x30001100-0x300011FF

    // Peripheral data outputs
    wire [31:0] spi0_dat_o, spi1_dat_o, spi2_dat_o, spi3_dat_o;
    wire [31:0] i2c0_dat_o, i2c1_dat_o;
    wire [31:0] pwm_dat_o;

    // Peripheral ACK signals
    wire spi0_ack, spi1_ack, spi2_ack, spi3_ack;
    wire i2c0_ack, i2c1_ack;
    wire pwm_ack;

    // Interrupt signals
    wire [3:0] spi_irq;
    wire [1:0] i2c_irq;
    wire pwm_irq;

    // Combine interrupts
    assign user_irq[0] = |spi_irq;      // OR of all SPI interrupts
    assign user_irq[1] = |i2c_irq;      // OR of all I2C interrupts  
    assign user_irq[2] = pwm_irq;       // PWM interrupt

    // Output data multiplexing
    always @(*) begin
        wbs_dat_o = 32'h0;
        if (spi0_sel) wbs_dat_o = spi0_dat_o;
        else if (spi1_sel) wbs_dat_o = spi1_dat_o;
        else if (spi2_sel) wbs_dat_o = spi2_dat_o;
        else if (spi3_sel) wbs_dat_o = spi3_dat_o;
        else if (i2c0_sel) wbs_dat_o = i2c0_dat_o;
        else if (i2c1_sel) wbs_dat_o = i2c1_dat_o;
        else if (pwm_sel) wbs_dat_o = pwm_dat_o;
    end

    // ACK multiplexing
    always @(*) begin
        wbs_ack_o = 1'b0;
        if (spi0_sel) wbs_ack_o = spi0_ack;
        else if (spi1_sel) wbs_ack_o = spi1_ack;
        else if (spi2_sel) wbs_ack_o = spi2_ack;
        else if (spi3_sel) wbs_ack_o = spi3_ack;
        else if (i2c0_sel) wbs_ack_o = i2c0_ack;
        else if (i2c1_sel) wbs_ack_o = i2c1_ack;
        else if (pwm_sel) wbs_ack_o = pwm_ack;
    end

    // SPI Master 0
    CF_SPI_WB #(
        .CDW(8),
        .FAW(4)
    ) spi0_inst (
        .clk_i(wb_clk_i),
        .rst_i(wb_rst_i),
        .adr_i(wbs_adr_i),
        .dat_i(wbs_dat_i),
        .dat_o(spi0_dat_o),
        .sel_i(wbs_sel_i),
        .cyc_i(wbs_cyc_i && spi0_sel),
        .stb_i(wbs_stb_i && spi0_sel),
        .ack_o(spi0_ack),
        .we_i(wbs_we_i),
        .IRQ(spi_irq[0]),
        .miso(spi_miso[0]),
        .mosi(spi_mosi[0]),
        .csb(spi_csb[0]),
        .sclk(spi_sclk[0])
    );

    // SPI Master 1
    CF_SPI_WB #(
        .CDW(8),
        .FAW(4)
    ) spi1_inst (
        .clk_i(wb_clk_i),
        .rst_i(wb_rst_i),
        .adr_i(wbs_adr_i),
        .dat_i(wbs_dat_i),
        .dat_o(spi1_dat_o),
        .sel_i(wbs_sel_i),
        .cyc_i(wbs_cyc_i && spi1_sel),
        .stb_i(wbs_stb_i && spi1_sel),
        .ack_o(spi1_ack),
        .we_i(wbs_we_i),
        .IRQ(spi_irq[1]),
        .miso(spi_miso[1]),
        .mosi(spi_mosi[1]),
        .csb(spi_csb[1]),
        .sclk(spi_sclk[1])
    );

    // SPI Master 2
    CF_SPI_WB #(
        .CDW(8),
        .FAW(4)
    ) spi2_inst (
        .clk_i(wb_clk_i),
        .rst_i(wb_rst_i),
        .adr_i(wbs_adr_i),
        .dat_i(wbs_dat_i),
        .dat_o(spi2_dat_o),
        .sel_i(wbs_sel_i),
        .cyc_i(wbs_cyc_i && spi2_sel),
        .stb_i(wbs_stb_i && spi2_sel),
        .ack_o(spi2_ack),
        .we_i(wbs_we_i),
        .IRQ(spi_irq[2]),
        .miso(spi_miso[2]),
        .mosi(spi_mosi[2]),
        .csb(spi_csb[2]),
        .sclk(spi_sclk[2])
    );

    // SPI Master 3
    CF_SPI_WB #(
        .CDW(8),
        .FAW(4)
    ) spi3_inst (
        .clk_i(wb_clk_i),
        .rst_i(wb_rst_i),
        .adr_i(wbs_adr_i),
        .dat_i(wbs_dat_i),
        .dat_o(spi3_dat_o),
        .sel_i(wbs_sel_i),
        .cyc_i(wbs_cyc_i && spi3_sel),
        .stb_i(wbs_stb_i && spi3_sel),
        .ack_o(spi3_ack),
        .we_i(wbs_we_i),
        .IRQ(spi_irq[3]),
        .miso(spi_miso[3]),
        .mosi(spi_mosi[3]),
        .csb(spi_csb[3]),
        .sclk(spi_sclk[3])
    );

    // I2C Controller 0
    EF_I2C_WB #(
        .DEFAULT_PRESCALE(1),
        .FIXED_PRESCALE(0),
        .CMD_FIFO(1),
        .CMD_FIFO_DEPTH(16),
        .WRITE_FIFO(1),
        .WRITE_FIFO_DEPTH(16),
        .READ_FIFO(1),
        .READ_FIFO_DEPTH(16)
    ) i2c0_inst (
        .clk_i(wb_clk_i),
        .rst_i(wb_rst_i),
        .adr_i(wbs_adr_i),
        .dat_i(wbs_dat_i),
        .dat_o(i2c0_dat_o),
        .sel_i(wbs_sel_i),
        .cyc_i(wbs_cyc_i && i2c0_sel),
        .stb_i(wbs_stb_i && i2c0_sel),
        .ack_o(i2c0_ack),
        .we_i(wbs_we_i),
        .IRQ(i2c_irq[0]),
        .scl_i(i2c_scl_i[0]),
        .scl_o(i2c_scl_o[0]),
        .scl_oen_o(i2c_scl_oen_o[0]),
        .sda_i(i2c_sda_i[0]),
        .sda_o(i2c_sda_o[0]),
        .sda_oen_o(i2c_sda_oen_o[0])
    );

    // I2C Controller 1
    EF_I2C_WB #(
        .DEFAULT_PRESCALE(1),
        .FIXED_PRESCALE(0),
        .CMD_FIFO(1),
        .CMD_FIFO_DEPTH(16),
        .WRITE_FIFO(1),
        .WRITE_FIFO_DEPTH(16),
        .READ_FIFO(1),
        .READ_FIFO_DEPTH(16)
    ) i2c1_inst (
        .clk_i(wb_clk_i),
        .rst_i(wb_rst_i),
        .adr_i(wbs_adr_i),
        .dat_i(wbs_dat_i),
        .dat_o(i2c1_dat_o),
        .sel_i(wbs_sel_i),
        .cyc_i(wbs_cyc_i && i2c1_sel),
        .stb_i(wbs_stb_i && i2c1_sel),
        .ack_o(i2c1_ack),
        .we_i(wbs_we_i),
        .IRQ(i2c_irq[1]),
        .scl_i(i2c_scl_i[1]),
        .scl_o(i2c_scl_o[1]),
        .scl_oen_o(i2c_scl_oen_o[1]),
        .sda_i(i2c_sda_i[1]),
        .sda_o(i2c_sda_o[1]),
        .sda_oen_o(i2c_sda_oen_o[1])
    );

    // PWM Controller - Need to create a multi-channel wrapper
    multi_channel_pwm_wb pwm_inst (
        .clk_i(wb_clk_i),
        .rst_i(wb_rst_i),
        .adr_i(wbs_adr_i),
        .dat_i(wbs_dat_i),
        .dat_o(pwm_dat_o),
        .sel_i(wbs_sel_i),
        .cyc_i(wbs_cyc_i && pwm_sel),
        .stb_i(wbs_stb_i && pwm_sel),
        .ack_o(pwm_ack),
        .we_i(wbs_we_i),
        .IRQ(pwm_irq),
        .pwm_out(pwm_out)
    );

endmodule

`default_nettype wire