# Register Map - Caravel Multi-Peripheral User Project

## Overview

This document describes the register map for the custom user project integrated into the Caravel SoC. The project includes:

- 4× SPI Master controllers at base address 0x30000000
- 2× I2C controllers at base address 0x30001000  
- 16-channel PWM controller at base address 0x30002000

## Address Map

| Peripheral | Base Address | Size | Description |
|------------|--------------|------|-------------|
| SPI Master 0 | 0x30000000 | 0x100 | SPI Master Controller 0 |
| SPI Master 1 | 0x30000100 | 0x100 | SPI Master Controller 1 |
| SPI Master 2 | 0x30000200 | 0x100 | SPI Master Controller 2 |
| SPI Master 3 | 0x30000300 | 0x100 | SPI Master Controller 3 |
| I2C Controller 0 | 0x30001000 | 0x100 | I2C Controller 0 |
| I2C Controller 1 | 0x30001100 | 0x100 | I2C Controller 1 |
| PWM Controller | 0x30002000 | 0x200 | 16-channel PWM Controller |

## SPI Master Register Map (per controller)

Each SPI master controller occupies 256 bytes (0x100) of address space.

| Offset | Name | Access | Reset | Description |
|--------|------|--------|-------|-------------|
| 0x00 | CTRL | RW | 0x00000000 | Control Register |
| 0x04 | STATUS | RO | 0x00000001 | Status Register |
| 0x08 | DATA | RW | 0x00000000 | Data Register |
| 0x0C | PRESCALER | RW | 0x00000002 | Clock Prescaler |
| 0x10 | SS | RW | 0x00000000 | Slave Select |

### CTRL Register (0x00)
| Bits | Name | Access | Reset | Description |
|------|------|--------|-------|-------------|
| [0] | EN | RW | 0 | SPI Enable |
| [1] | IE | RW | 0 | Interrupt Enable |
| [2] | LSB | RW | 0 | LSB First (0=MSB first, 1=LSB first) |
| [3] | TX_NEG | RW | 0 | Transmit on negative edge |
| [4] | RX_NEG | RW | 0 | Receive on negative edge |
| [5] | GO_BSY | RW | 0 | Start transfer / Busy flag |
| [7:6] | CHAR_LEN | RW | 0 | Character length (0=8bit, 1=16bit, 2=24bit, 3=32bit) |
| [31:8] | Reserved | RO | 0 | Reserved |

### STATUS Register (0x04)
| Bits | Name | Access | Reset | Description |
|------|------|--------|-------|-------------|
| [0] | TIP | RO | 0 | Transfer in progress |
| [1] | IF | RW1C | 0 | Interrupt flag |
| [31:2] | Reserved | RO | 0 | Reserved |

## I2C Controller Register Map (per controller)

Each I2C controller occupies 256 bytes (0x100) of address space.

| Offset | Name | Access | Reset | Description |
|--------|------|--------|-------|-------------|
| 0x00 | PRESCALER_LO | RW | 0x00000000 | Prescaler Low Byte |
| 0x04 | PRESCALER_HI | RW | 0x00000000 | Prescaler High Byte |
| 0x08 | CTRL | RW | 0x00000000 | Control Register |
| 0x0C | DATA | RW | 0x00000000 | Transmit/Receive Data |
| 0x10 | CMD_STATUS | RW | 0x00000000 | Command/Status Register |

### CTRL Register (0x08)
| Bits | Name | Access | Reset | Description |
|------|------|--------|-------|-------------|
| [6] | IEN | RW | 0 | Interrupt Enable |
| [7] | EN | RW | 0 | I2C Core Enable |
| [31:8] | Reserved | RO | 0 | Reserved |

### CMD_STATUS Register (0x10)
| Bits | Name | Access | Reset | Description |
|------|------|--------|-------|-------------|
| [0] | IF | RW1C | 0 | Interrupt Flag |
| [1] | TIP | RO | 0 | Transfer in Progress |
| [5] | AL | RO | 0 | Arbitration Lost |
| [6] | BUSY | RO | 0 | I2C Bus Busy |
| [7] | RxACK | RO | 0 | Received Acknowledge |
| [31:8] | Reserved | RO | 0 | Reserved |

## PWM Controller Register Map

The PWM controller occupies 512 bytes (0x200) of address space for 16 channels.

| Offset | Name | Access | Reset | Description |
|--------|------|--------|-------|-------------|
| 0x00 | CTRL | RW | 0x00000000 | Global Control Register |
| 0x04 | PRESCALER | RW | 0x00000001 | Clock Prescaler |
| 0x08 | PERIOD | RW | 0x0000FFFF | PWM Period |
| 0x0C | IRQ_EN | RW | 0x00000000 | Interrupt Enable |
| 0x10 | IRQ_STATUS | RW1C | 0x00000000 | Interrupt Status |
| 0x20-0x5C | DUTY[0-15] | RW | 0x00000000 | Duty Cycle for channels 0-15 |
| 0x60-0x9C | ENABLE[0-15] | RW | 0x00000000 | Channel Enable for channels 0-15 |

### CTRL Register (0x00)
| Bits | Name | Access | Reset | Description |
|------|------|--------|-------|-------------|
| [0] | EN | RW | 0 | PWM Global Enable |
| [1] | IE | RW | 0 | Global Interrupt Enable |
| [31:2] | Reserved | RO | 0 | Reserved |

### Channel DUTY Registers (0x20 + 4*n, where n=0-15)
| Bits | Name | Access | Reset | Description |
|------|------|--------|-------|-------------|
| [15:0] | DUTY | RW | 0 | Duty cycle value |
| [31:16] | Reserved | RO | 0 | Reserved |

### Channel ENABLE Registers (0x60 + 4*n, where n=0-15)
| Bits | Name | Access | Reset | Description |
|------|------|--------|-------|-------------|
| [0] | EN | RW | 0 | Channel Enable |
| [31:1] | Reserved | RO | 0 | Reserved |

## Interrupt Mapping

The user project uses the Caravel `user_irq[2:0]` signals:

| IRQ Line | Source | Description |
|----------|--------|-------------|
| user_irq[0] | SPI Masters | OR of all SPI master interrupt flags |
| user_irq[1] | I2C Controllers | OR of all I2C controller interrupt flags |
| user_irq[2] | PWM Controller | PWM controller interrupt |

## Notes

- All registers are 32-bit aligned
- Byte writes are supported via the Wishbone `wbs_sel_i` signal
- W1C = Write 1 to Clear
- RO = Read Only
- RW = Read/Write
- Reserved bits read as 0 and should be written as 0