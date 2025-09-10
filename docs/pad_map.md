# Pad Map - Caravel Multi-Peripheral User Project

## Overview

This document describes the default pad assignments for the multi-peripheral user project. The project uses Caravel's `mprj_io[]` pads for external connectivity.

## Default Pad Assignments

### SPI Master Interfaces

#### SPI Master 0 (mprj_io[7:0])
| Pad | Signal | Direction | Type | Description |
|-----|--------|-----------|------|-------------|
| mprj_io[0] | spi0_sclk | Output | Push-pull | SPI Clock |
| mprj_io[1] | spi0_mosi | Output | Push-pull | Master Out Slave In |
| mprj_io[2] | spi0_miso | Input | - | Master In Slave Out |
| mprj_io[3] | spi0_cs | Output | Push-pull | Chip Select |

#### SPI Master 1 (mprj_io[11:8])
| Pad | Signal | Direction | Type | Description |
|-----|--------|-----------|------|-------------|
| mprj_io[8] | spi1_sclk | Output | Push-pull | SPI Clock |
| mprj_io[9] | spi1_mosi | Output | Push-pull | Master Out Slave In |
| mprj_io[10] | spi1_miso | Input | - | Master In Slave Out |
| mprj_io[11] | spi1_cs | Output | Push-pull | Chip Select |

#### SPI Master 2 (mprj_io[15:12])
| Pad | Signal | Direction | Type | Description |
|-----|--------|-----------|------|-------------|
| mprj_io[12] | spi2_sclk | Output | Push-pull | SPI Clock |
| mprj_io[13] | spi2_mosi | Output | Push-pull | Master Out Slave In |
| mprj_io[14] | spi2_miso | Input | - | Master In Slave Out |
| mprj_io[15] | spi2_cs | Output | Push-pull | Chip Select |

#### SPI Master 3 (mprj_io[19:16])
| Pad | Signal | Direction | Type | Description |
|-----|--------|-----------|------|-------------|
| mprj_io[16] | spi3_sclk | Output | Push-pull | SPI Clock |
| mprj_io[17] | spi3_mosi | Output | Push-pull | Master Out Slave In |
| mprj_io[18] | spi3_miso | Input | - | Master In Slave Out |
| mprj_io[19] | spi3_cs | Output | Push-pull | Chip Select |

### I2C Controller Interfaces

#### I2C Controller 0 (mprj_io[21:20])
| Pad | Signal | Direction | Type | Description |
|-----|--------|-----------|------|-------------|
| mprj_io[20] | i2c0_scl | Bidirectional | Open-drain | I2C Clock |
| mprj_io[21] | i2c0_sda | Bidirectional | Open-drain | I2C Data |

#### I2C Controller 1 (mprj_io[23:22])
| Pad | Signal | Direction | Type | Description |
|-----|--------|-----------|------|-------------|
| mprj_io[22] | i2c1_scl | Bidirectional | Open-drain | I2C Clock |
| mprj_io[23] | i2c1_sda | Bidirectional | Open-drain | I2C Data |

### PWM Controller Interface

#### PWM Channels (mprj_io[37:24])
| Pad | Signal | Direction | Type | Description |
|-----|--------|-----------|------|-------------|
| mprj_io[24] | pwm_out[0] | Output | Push-pull | PWM Channel 0 |
| mprj_io[25] | pwm_out[1] | Output | Push-pull | PWM Channel 1 |
| mprj_io[26] | pwm_out[2] | Output | Push-pull | PWM Channel 2 |
| mprj_io[27] | pwm_out[3] | Output | Push-pull | PWM Channel 3 |
| mprj_io[28] | pwm_out[4] | Output | Push-pull | PWM Channel 4 |
| mprj_io[29] | pwm_out[5] | Output | Push-pull | PWM Channel 5 |
| mprj_io[30] | pwm_out[6] | Output | Push-pull | PWM Channel 6 |
| mprj_io[31] | pwm_out[7] | Output | Push-pull | PWM Channel 7 |
| mprj_io[32] | pwm_out[8] | Output | Push-pull | PWM Channel 8 |
| mprj_io[33] | pwm_out[9] | Output | Push-pull | PWM Channel 9 |
| mprj_io[34] | pwm_out[10] | Output | Push-pull | PWM Channel 10 |
| mprj_io[35] | pwm_out[11] | Output | Push-pull | PWM Channel 11 |
| mprj_io[36] | pwm_out[12] | Output | Push-pull | PWM Channel 12 |
| mprj_io[37] | pwm_out[13] | Output | Push-pull | PWM Channel 13 |

**Note:** PWM channels 14 and 15 are not connected to external pads in the default configuration to stay within the available pad count.

## Pad Configuration Parameters

The pad assignments can be modified by changing the following parameters in the `user_project_wrapper.v` file:

```verilog
// SPI pad base indices
parameter SPI0_PAD_BASE = 0;
parameter SPI1_PAD_BASE = 8;
parameter SPI2_PAD_BASE = 12;
parameter SPI3_PAD_BASE = 16;

// I2C pad base indices  
parameter I2C0_PAD_BASE = 20;
parameter I2C1_PAD_BASE = 22;

// PWM pad base index
parameter PWM_PAD_BASE = 24;
parameter PWM_PAD_COUNT = 14;  // Number of PWM channels connected to pads
```

## Pad Type Configuration

### Push-Pull Outputs
For standard digital outputs (SPI signals, PWM outputs):
- `io_out` = signal value
- `io_oeb` = 1'b0 (output enable)

### Open-Drain Outputs  
For I2C signals:
- `io_out` = 1'b0 when driving low
- `io_oeb` = 1'b1 when releasing (high-Z)
- External pull-up resistors required

### Inputs
For input signals (SPI MISO):
- `io_oeb` = 1'b1 (input mode)
- Read from `io_in`

## Changing Pad Assignments

To modify the pad assignments:

1. Edit the parameters in `user_project_wrapper.v`
2. Update the pad connection logic in the wrapper
3. Ensure no pad conflicts with other Caravel functions
4. Update this documentation
5. Re-run the OpenLane flow for `user_project_wrapper`

## Caravel Pad Constraints

- Total available user pads: mprj_io[37:0] (38 pads)
- Some pads may be reserved for specific Caravel functions
- Avoid conflicts with management SoC requirements
- Consider signal integrity for high-speed signals

## External Requirements

### I2C Interfaces
- External pull-up resistors (typically 4.7kΩ) required on SCL and SDA lines
- Pull-up voltage should match I/O voltage level

### SPI Interfaces  
- No external components required for basic operation
- Consider signal integrity for high-speed operation

### PWM Outputs
- Can drive LEDs, motors, or other PWM-controlled devices directly
- Add appropriate current limiting/protection as needed