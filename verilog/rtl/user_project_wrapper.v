// SPDX-FileCopyrightText: 2020 Efabless Corporation
//
// Licensed under the Apache License, Version 2.0 (the "License");
// you may not use this file except in compliance with the License.
// You may obtain a copy of the License at
//
//      http://www.apache.org/licenses/LICENSE-2.0
//
// Unless required by applicable law or agreed to in writing, software
// distributed under the License is distributed on an "AS IS" BASIS,
// WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
// See the License for the specific language governing permissions and
// limitations under the License.
// SPDX-License-Identifier: Apache-2.0

`default_nettype none
/*
 *-------------------------------------------------------------
 *
 * user_project_wrapper
 *
 * This wrapper enumerates all of the pins available to the
 * user for the user project.
 *
 * An example user project is provided in this wrapper.  The
 * example should be removed and replaced with the actual
 * user project.
 *
 *-------------------------------------------------------------
 */

module user_project_wrapper #(
    parameter BITS = 32
) (
`ifdef USE_POWER_PINS
    inout vdda1,	// User area 1 3.3V supply
    inout vdda2,	// User area 2 3.3V supply
    inout vssa1,	// User area 1 analog ground
    inout vssa2,	// User area 2 analog ground
    inout vccd1,	// User area 1 1.8V supply
    inout vccd2,	// User area 2 1.8v supply
    inout vssd1,	// User area 1 digital ground
    inout vssd2,	// User area 2 digital ground
`endif

    // Wishbone Slave ports (WB MI A)
    input wb_clk_i,
    input wb_rst_i,
    input wbs_stb_i,
    input wbs_cyc_i,
    input wbs_we_i,
    input [3:0] wbs_sel_i,
    input [31:0] wbs_dat_i,
    input [31:0] wbs_adr_i,
    output wbs_ack_o,
    output [31:0] wbs_dat_o,

    // Logic Analyzer Signals
    input  [127:0] la_data_in,
    output [127:0] la_data_out,
    input  [127:0] la_oenb,

    // IOs
    input  [`MPRJ_IO_PADS-1:0] io_in,
    output [`MPRJ_IO_PADS-1:0] io_out,
    output [`MPRJ_IO_PADS-1:0] io_oeb,

    // Analog (direct connection to GPIO pad---use with caution)
    // Note that analog I/O is not available on the 7 lowest-numbered
    // GPIO pads, and so the analog_io indexing is offset from the
    // GPIO indexing by 7 (also upper 2 GPIOs do not have analog_io).
    inout [`MPRJ_IO_PADS-10:0] analog_io,

    // Independent clock (on independent integer divider)
    input   user_clock2,

    // User maskable interrupt signals
    output [2:0] user_irq
);

/*--------------------------------------*/
/* Multi-Peripheral User Project        */
/*--------------------------------------*/

// Pad assignment parameters
parameter SPI0_PAD_BASE = 0;
parameter SPI1_PAD_BASE = 8;
parameter SPI2_PAD_BASE = 12;
parameter SPI3_PAD_BASE = 16;
parameter I2C0_PAD_BASE = 20;
parameter I2C1_PAD_BASE = 22;
parameter PWM_PAD_BASE = 24;
parameter PWM_PAD_COUNT = 14;  // Only 14 PWM channels connected to pads

// Internal signals
wire [3:0] spi_miso, spi_mosi, spi_csb, spi_sclk;
wire [1:0] i2c_scl_i, i2c_scl_o, i2c_scl_oen_o;
wire [1:0] i2c_sda_i, i2c_sda_o, i2c_sda_oen_o;
wire [15:0] pwm_out;

multi_periph_wb_wrapper mprj (
`ifdef USE_POWER_PINS
	.VPWR(vccd1),	// User area 1 1.8V power
	.VGND(vssd1),	// User area 1 digital ground
`endif

    .wb_clk_i(wb_clk_i),
    .wb_rst_i(wb_rst_i),

    // MGMT SoC Wishbone Slave
    .wbs_cyc_i(wbs_cyc_i),
    .wbs_stb_i(wbs_stb_i),
    .wbs_we_i(wbs_we_i),
    .wbs_sel_i(wbs_sel_i),
    .wbs_adr_i(wbs_adr_i),
    .wbs_dat_i(wbs_dat_i),
    .wbs_ack_o(wbs_ack_o),
    .wbs_dat_o(wbs_dat_o),

    // Interrupt outputs
    .user_irq(user_irq),

    // SPI Master interfaces
    .spi_miso(spi_miso),
    .spi_mosi(spi_mosi),
    .spi_csb(spi_csb),
    .spi_sclk(spi_sclk),

    // I2C interfaces  
    .i2c_scl_i(i2c_scl_i),
    .i2c_scl_o(i2c_scl_o),
    .i2c_scl_oen_o(i2c_scl_oen_o),
    .i2c_sda_i(i2c_sda_i),
    .i2c_sda_o(i2c_sda_o),
    .i2c_sda_oen_o(i2c_sda_oen_o),

    // PWM outputs
    .pwm_out(pwm_out)
);

// Pad connections
// SPI Master 0 (pads 0-3)
assign io_out[SPI0_PAD_BASE+0] = spi_sclk[0];
assign io_out[SPI0_PAD_BASE+1] = spi_mosi[0];
assign spi_miso[0] = io_in[SPI0_PAD_BASE+2];
assign io_out[SPI0_PAD_BASE+3] = spi_csb[0];

assign io_oeb[SPI0_PAD_BASE+0] = 1'b0;  // SCLK output
assign io_oeb[SPI0_PAD_BASE+1] = 1'b0;  // MOSI output
assign io_oeb[SPI0_PAD_BASE+2] = 1'b1;  // MISO input
assign io_oeb[SPI0_PAD_BASE+3] = 1'b0;  // CSB output

// SPI Master 1 (pads 8-11)
assign io_out[SPI1_PAD_BASE+0] = spi_sclk[1];
assign io_out[SPI1_PAD_BASE+1] = spi_mosi[1];
assign spi_miso[1] = io_in[SPI1_PAD_BASE+2];
assign io_out[SPI1_PAD_BASE+3] = spi_csb[1];

assign io_oeb[SPI1_PAD_BASE+0] = 1'b0;  // SCLK output
assign io_oeb[SPI1_PAD_BASE+1] = 1'b0;  // MOSI output
assign io_oeb[SPI1_PAD_BASE+2] = 1'b1;  // MISO input
assign io_oeb[SPI1_PAD_BASE+3] = 1'b0;  // CSB output

// SPI Master 2 (pads 12-15)
assign io_out[SPI2_PAD_BASE+0] = spi_sclk[2];
assign io_out[SPI2_PAD_BASE+1] = spi_mosi[2];
assign spi_miso[2] = io_in[SPI2_PAD_BASE+2];
assign io_out[SPI2_PAD_BASE+3] = spi_csb[2];

assign io_oeb[SPI2_PAD_BASE+0] = 1'b0;  // SCLK output
assign io_oeb[SPI2_PAD_BASE+1] = 1'b0;  // MOSI output
assign io_oeb[SPI2_PAD_BASE+2] = 1'b1;  // MISO input
assign io_oeb[SPI2_PAD_BASE+3] = 1'b0;  // CSB output

// SPI Master 3 (pads 16-19)
assign io_out[SPI3_PAD_BASE+0] = spi_sclk[3];
assign io_out[SPI3_PAD_BASE+1] = spi_mosi[3];
assign spi_miso[3] = io_in[SPI3_PAD_BASE+2];
assign io_out[SPI3_PAD_BASE+3] = spi_csb[3];

assign io_oeb[SPI3_PAD_BASE+0] = 1'b0;  // SCLK output
assign io_oeb[SPI3_PAD_BASE+1] = 1'b0;  // MOSI output
assign io_oeb[SPI3_PAD_BASE+2] = 1'b1;  // MISO input
assign io_oeb[SPI3_PAD_BASE+3] = 1'b0;  // CSB output

// I2C Controller 0 (pads 20-21) - Open drain
assign i2c_scl_i[0] = io_in[I2C0_PAD_BASE+0];
assign io_out[I2C0_PAD_BASE+0] = i2c_scl_o[0];
assign io_oeb[I2C0_PAD_BASE+0] = i2c_scl_oen_o[0];

assign i2c_sda_i[0] = io_in[I2C0_PAD_BASE+1];
assign io_out[I2C0_PAD_BASE+1] = i2c_sda_o[0];
assign io_oeb[I2C0_PAD_BASE+1] = i2c_sda_oen_o[0];

// I2C Controller 1 (pads 22-23) - Open drain
assign i2c_scl_i[1] = io_in[I2C1_PAD_BASE+0];
assign io_out[I2C1_PAD_BASE+0] = i2c_scl_o[1];
assign io_oeb[I2C1_PAD_BASE+0] = i2c_scl_oen_o[1];

assign i2c_sda_i[1] = io_in[I2C1_PAD_BASE+1];
assign io_out[I2C1_PAD_BASE+1] = i2c_sda_o[1];
assign io_oeb[I2C1_PAD_BASE+1] = i2c_sda_oen_o[1];

// PWM outputs (pads 24-37, only first 14 channels)
genvar i;
generate
    for (i = 0; i < PWM_PAD_COUNT; i = i + 1) begin : pwm_pads
        assign io_out[PWM_PAD_BASE+i] = pwm_out[i];
        assign io_oeb[PWM_PAD_BASE+i] = 1'b0;  // PWM outputs
    end
endgenerate

// Unused pads - set to input mode
generate
    for (i = 0; i < `MPRJ_IO_PADS; i = i + 1) begin : unused_pads
        if (i >= 4 && i < 8) begin  // Pads 4-7 unused
            assign io_out[i] = 1'b0;
            assign io_oeb[i] = 1'b1;  // Input mode
        end else if (i >= PWM_PAD_BASE + PWM_PAD_COUNT) begin  // Pads 38+ unused
            assign io_out[i] = 1'b0;
            assign io_oeb[i] = 1'b1;  // Input mode
        end
    end
endgenerate

// Logic Analyzer - unused in this design
assign la_data_out = 128'h0;

endmodule	// user_project_wrapper

`default_nettype wire
