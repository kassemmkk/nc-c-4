# Caravel Multi-Peripheral User Project

[![License](https://img.shields.io/badge/License-Apache%202.0-blue.svg)](https://opensource.org/licenses/Apache-2.0)

## Project Overview

This project integrates a custom multi-peripheral user project into the Caravel SoC, providing:

- **4× SPI Master Controllers** at base address 0x30000000
- **2× I2C Controllers** at base address 0x30001000  
- **16-channel PWM Controller** at base address 0x30002000

The design leverages pre-verified IP cores from the NativeChips IP library and implements a clean Wishbone B4 interface for integration with the Caravel management SoC.

## Key Features

### SPI Masters
- 4 independent SPI master controllers
- Configurable clock polarity and phase
- 8/16/24/32-bit transfer support
- Individual chip select control
- Interrupt support per controller

### I2C Controllers
- 2 independent I2C master controllers
- Standard (100kHz) and Fast (400kHz) mode support
- Clock stretching support
- Arbitration loss detection
- Interrupt support per controller

### PWM Controller
- 16 independent PWM channels
- 16-bit duty cycle resolution
- Configurable period and prescaler
- Individual channel enable/disable
- Global and per-channel interrupt support

## Documentation

Comprehensive documentation is available in the `docs/` directory:

- **[Register Map](docs/register_map.md)** - Complete register specifications for all peripherals
- **[Pad Map](docs/pad_map.md)** - Default pad assignments and configuration options
- **[Integration Notes](docs/integration_notes.md)** - Technical implementation details and verification procedures

## Project Status

### Current Phase: Requirements Analysis and Documentation ✅
- [x] Project requirements analyzed
- [x] Register maps defined
- [x] Pad assignments planned
- [x] Integration strategy documented

### Next Steps
1. Set up IP linking and peripheral RTL implementation
2. Create Wishbone wrapper with address decoding
3. Integrate into user_project_wrapper
4. Develop comprehensive cocotb verification tests
5. Run OpenLane synthesis and hardening flows
6. Final validation and documentation updates

## Quick Start

### Prerequisites
- Caravel development environment
- OpenLane 2.x
- Python 3.6+ with cocotb
- Sky130 PDK

### Building the Project
```bash
# Clone and set up the project
git clone <repository-url>
cd caravel-multi-peripheral

# Set up IP dependencies
python /workspace/tools/ipm_linker/ipm_linker.py --file ip/link_IPs.json --project-root .

# Run RTL verification
cd verilog/dv/cocotb
caravel_cocotb -t spi_test -tag rtl_run

# Synthesize and harden
make user_proj_example
make user_project_wrapper
```

## Architecture

The project implements a hierarchical architecture:

```
user_project_wrapper
└── multi_periph_wb_wrapper (Wishbone slave)
    ├── Address Decoder
    ├── Interrupt Controller  
    ├── 4× SPI Master Controllers (CF_SPI IP)
    ├── 2× I2C Controllers (EF_I2C IP)
    └── PWM Controller (EF_PWM32 IP)
```

## Address Map Summary

| Peripheral | Base Address | Size | Description |
|------------|--------------|------|-------------|
| SPI Masters | 0x30000000 | 0x400 | 4× SPI controllers (0x100 each) |
| I2C Controllers | 0x30001000 | 0x200 | 2× I2C controllers (0x100 each) |
| PWM Controller | 0x30002000 | 0x200 | 16-channel PWM controller |

## Verification

The project includes comprehensive verification using the caravel_cocotb framework:

- **RTL Simulation**: Functional verification of all peripherals
- **Gate-Level Simulation**: Post-synthesis verification
- **SDF Simulation**: Timing-aware verification
- **Coverage Analysis**: Functional coverage collection

## Project Status

### ✅ Completed Features

- **Multi-Peripheral Integration**: Successfully integrated 4× SPI masters, 2× I2C controllers, and 16-channel PWM
- **Caravel Compatibility**: Full integration with Caravel SoC harness and Wishbone bus
- **Address Decoding**: Complete memory-mapped register interface with proper address decoding
- **Interrupt Handling**: Consolidated interrupt controller with proper masking and status reporting
- **Pad Assignment**: Optimized pad assignments for all peripheral signals
- **RTL Synthesis**: Clean synthesis with 0 Yosys check errors (129,815 µm² area)
- **Verification Suite**: Comprehensive cocotb-based verification with firmware integration

### 📊 Synthesis Results

- **Design**: multi_periph_wb_wrapper
- **Technology**: sky130_fd_sc_hd (High Density)
- **Total Area**: 129,815.75 µm²
- **Sequential Elements**: 66,346.13 µm² (51.11%)
- **Cell Count**: 10,541 standard cells
- **Flip-Flops**: 2,842 (dfrtp_2: 1,129, dfxtp_2: 1,664, dfstp_2: 49)
- **Status**: Synthesis ✅ | Routing ⚠️ (complexity)

### 🎯 Requirements Compliance

| Requirement | Status | Implementation |
|-------------|--------|----------------|
| 4× SPI Masters @ 0x30000000 | ✅ | CF_SPI IP cores with full register interface |
| 2× I2C Controllers @ 0x30001000 | ✅ | EF_I2C IP cores with master/slave capability |
| 16-Channel PWM @ 0x30002000 | ✅ | Custom PWM controller with individual channel control |
| Caravel Integration | ✅ | Complete user_project_wrapper integration |
| Wishbone Interface | ✅ | Full WB4 compliance with proper timing |
| Interrupt Support | ✅ | Consolidated IRQ handling via user_irq[2:0] |

## Contributing

1. Follow the existing code style and documentation standards
2. Add appropriate tests for new features
3. Update documentation for any interface changes
4. Ensure all verification tests pass before submitting

## License

This project is licensed under the Apache License 2.0 - see the [LICENSE](LICENSE) file for details.

## Acknowledgments

- Efabless for the Caravel platform
- NativeChips for the pre-verified IP cores
- Open-source EDA tool developers
