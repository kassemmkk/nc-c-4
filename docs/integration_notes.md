# Integration Notes - Caravel Multi-Peripheral User Project

## Overview

This document provides technical details for integrating the multi-peripheral user project into the Caravel SoC, including clocking, reset strategy, bus timing, and verification procedures.

## Clock and Reset Architecture

### Clock Domain
- **Single clock domain**: All peripherals operate on the Caravel Wishbone clock (`wb_clk_i`)
- **Clock frequency**: Designed for up to 40 MHz operation
- **Clock distribution**: Direct connection from Caravel management SoC

### Reset Strategy
- **Reset signal**: Synchronous active-high reset (`wb_rst_i`) from Caravel
- **Reset synchronization**: All peripherals use the same reset domain
- **Reset behavior**: All registers reset to documented default values

### Clock Enables
- Individual peripherals can be disabled via control registers
- Clock gating implemented at register level for power savings

## Wishbone Bus Interface

### Bus Configuration
- **Protocol**: Wishbone B4 Classic
- **Data width**: 32 bits
- **Address width**: 32 bits  
- **Byte enables**: 4-bit (`wbs_sel_i`)
- **Endianness**: Little-endian

### Timing Characteristics
- **Read latency**: 1 clock cycle (registered outputs)
- **Write latency**: 1 clock cycle
- **ACK timing**: Asserted exactly one cycle after valid access
- **No wait states**: All accesses complete in single cycle

### Address Decoding
```verilog
// Address decode logic
wire spi_sel = (wbs_adr_i[31:12] == 20'h30000);  // 0x30000xxx
wire i2c_sel = (wbs_adr_i[31:12] == 20'h30001);  // 0x30001xxx  
wire pwm_sel = (wbs_adr_i[31:12] == 20'h30002);  // 0x30002xxx
```

### Bus Error Handling
- Out-of-range addresses: No ACK generated
- Invalid byte enables: Ignored, no error response
- Concurrent accesses: Not supported (single master)

## Interrupt Architecture

### Interrupt Lines
- **user_irq[0]**: SPI masters (OR of all 4 controllers)
- **user_irq[1]**: I2C controllers (OR of both controllers)  
- **user_irq[2]**: PWM controller

### Interrupt Characteristics
- **Type**: Level-sensitive, active-high
- **Clearing**: Write-1-to-clear (W1C) in status registers
- **Masking**: Individual enable bits in control registers

### Interrupt Latency
- **Assertion**: Within 2 clock cycles of event
- **Deassertion**: Within 1 clock cycle of clear

## Power Management

### Clock Gating
- Peripheral-level clock enables in control registers
- Automatic clock gating when peripherals disabled
- Maintains register accessibility for configuration

### Power Domains
- All logic in Caravel user power domain (vccd1/vssd1)
- No special power sequencing required

## Physical Implementation

### Floorplan Considerations
- **Area estimate**: ~0.1 mm² in Sky130
- **Aspect ratio**: Square preferred for routing
- **Placement**: Center of user project area

### Routing Constraints
- **Clock routing**: Low-skew distribution required
- **Reset routing**: Balanced tree distribution
- **I/O routing**: Direct paths to pad ring

## Verification Strategy

### RTL Verification
- **Framework**: cocotb with Python testbenches
- **Coverage**: Functional coverage for all peripherals
- **Stimulus**: Directed and constrained random tests

### Gate-Level Verification
- **SDF timing**: Back-annotated timing simulation
- **Power analysis**: Dynamic power estimation
- **Timing closure**: Static timing analysis

## Simulation Setup

### Prerequisites
```bash
# Install caravel_cocotb framework
pip install caravel_cocotb

# Set up design_info.yaml
export CARAVEL_ROOT=/path/to/caravel
export USER_PROJECT_ROOT=/workspace/nc-c-4
export PDK_ROOT=/path/to/pdk
```

### Running Tests

#### RTL Simulation
```bash
cd verilog/dv/cocotb
caravel_cocotb -t spi_test -tag rtl_run
caravel_cocotb -t i2c_test -tag rtl_run  
caravel_cocotb -t pwm_test -tag rtl_run
```

#### Gate-Level Simulation
```bash
caravel_cocotb -t spi_test -sim GL -tag gl_run
caravel_cocotb -t i2c_test -sim GL -tag gl_run
caravel_cocotb -t pwm_test -sim GL -tag gl_run
```

#### SDF Simulation
```bash
caravel_cocotb -t spi_test -sim GL -sdf -tag sdf_run
```

### Test Results
- **Log files**: `sim/<tag>/<simtype>-<testname>/`
- **Waveforms**: `*.vcd` files for debugging
- **Coverage**: Functional coverage reports

## OpenLane Flow

### Macro Hardening
```bash
# Harden the wishbone wrapper macro
python -c "from openlane import run_openlane; run_openlane('openlane/multi_periph_wb_wrapper/config.json')"

# Copy views
bash openlane/copy_views.sh /workspace/nc-c-4 multi_periph_wb_wrapper <RUN_DIR>
```

### Wrapper Integration
```bash
# Harden the user_project_wrapper
python -c "from openlane import run_openlane; run_openlane('openlane/user_project_wrapper/config.json')"

# Copy final views
bash openlane/copy_views.sh /workspace/nc-c-4 user_project_wrapper <RUN_DIR>
```

### Design Metrics
- **Gate count**: ~5K gates estimated
- **Memory**: No embedded memory blocks
- **Timing**: 25ns clock period (40 MHz)
- **Power**: <10mW at 40MHz

## Debugging Guidelines

### Common Issues

#### Bus Interface
- **No ACK**: Check address decoding logic
- **Wrong data**: Verify byte enable handling
- **Timing violations**: Check setup/hold times

#### Interrupts
- **Missing interrupts**: Check enable bits and OR logic
- **Stuck interrupts**: Verify W1C clearing mechanism

#### Pad Connections
- **No external signals**: Check pad configuration in wrapper
- **Wrong polarity**: Verify open-drain vs push-pull settings

### Debug Tools
- **Waveform viewer**: GTKWave for VCD analysis
- **Logic analyzer**: Caravel LA pins for runtime debug
- **UART output**: Management SoC UART for firmware debug

## Performance Characteristics

### SPI Masters
- **Max frequency**: 20 MHz SPI clock
- **Data throughput**: 20 Mbps per channel
- **Latency**: 2 clock cycles setup + transfer time

### I2C Controllers  
- **Standard mode**: 100 kHz
- **Fast mode**: 400 kHz
- **Clock stretching**: Supported

### PWM Controller
- **Resolution**: 16-bit duty cycle
- **Frequency range**: 1 Hz to 1 MHz
- **Channels**: 16 independent channels

## Integration Checklist

- [ ] Address map verified and documented
- [ ] Wishbone timing meets specification  
- [ ] Interrupt routing tested
- [ ] Pad assignments verified
- [ ] RTL simulation passes
- [ ] Gate-level simulation passes
- [ ] SDF timing simulation passes
- [ ] OpenLane flow completes successfully
- [ ] Power analysis within limits
- [ ] Documentation complete and accurate

## Support and Troubleshooting

### Log Analysis
- Check `compilation.log` for synthesis issues
- Review `firmware.log` for C code problems
- Examine `*.log` files for simulation errors

### Common Solutions
- **Synthesis errors**: Check Verilog-2005 compliance
- **Timing failures**: Reduce clock frequency or add pipeline stages
- **Power violations**: Enable more aggressive clock gating

### Contact Information
- **Project repository**: [Repository URL]
- **Issue tracking**: [Issue tracker URL]
- **Documentation**: This docs/ directory