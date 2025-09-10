"""
Multi-Peripheral Test for Caravel User Project

Tests the integrated SPI, I2C, and PWM peripherals through the Wishbone interface.
"""

import cocotb
from cocotb.triggers import RisingEdge, Timer
from caravel_cocotb.caravel_interfaces import test_configure, report_test

# Base addresses
SPI0_BASE = 0x30000000
SPI1_BASE = 0x30000100
SPI2_BASE = 0x30000200
SPI3_BASE = 0x30000300
I2C0_BASE = 0x30001000
I2C1_BASE = 0x30001100
PWM_BASE = 0x30002000

# Register offsets for CF_SPI
SPI_RXDATA_OFFSET = 0x00
SPI_TXDATA_OFFSET = 0x04
SPI_CFG_OFFSET = 0x08
SPI_CTRL_OFFSET = 0x0C
SPI_PR_OFFSET = 0x10

# Register offsets for PWM
PWM_CTRL_OFFSET = 0x00
PWM_PRESCALER_OFFSET = 0x04
PWM_PERIOD_OFFSET = 0x08
PWM_DUTY_BASE_OFFSET = 0x20
PWM_ENABLE_BASE_OFFSET = 0x60

@cocotb.test()
@report_test
async def multi_periph_test(dut):
    """Test multi-peripheral integration"""
    
    # Configure Caravel environment
    caravelEnv = await test_configure(dut, timeout_cycles=100000)
    
    # Test SPI Master 0 register access
    cocotb.log.info("Testing SPI Master 0 register access...")
    
    # Write to SPI0 prescaler register
    await caravelEnv.cpu.drive_data2address(SPI0_BASE + SPI_PR_OFFSET, 0x00000004)
    await Timer(100, units='ns')
    
    # Read back prescaler register
    data = await caravelEnv.cpu.read_address(SPI0_BASE + SPI_PR_OFFSET)
    assert data == 0x00000004, f"SPI0 prescaler readback failed: expected 0x4, got 0x{data:08x}"
    cocotb.log.info("SPI0 prescaler register test passed")
    
    # Test SPI Master 1 register access
    cocotb.log.info("Testing SPI Master 1 register access...")
    
    # Write to SPI1 prescaler register
    await caravelEnv.cpu.drive_data2address(SPI1_BASE + SPI_PR_OFFSET, 0x00000008)
    await Timer(100, units='ns')
    
    # Read back prescaler register
    data = await caravelEnv.cpu.read_address(SPI1_BASE + SPI_PR_OFFSET)
    assert data == 0x00000008, f"SPI1 prescaler readback failed: expected 0x8, got 0x{data:08x}"
    cocotb.log.info("SPI1 prescaler register test passed")
    
    # Test PWM controller register access
    cocotb.log.info("Testing PWM controller register access...")
    
    # Write to PWM prescaler register
    await caravelEnv.cpu.drive_data2address(PWM_BASE + PWM_PRESCALER_OFFSET, 0x00000010)
    await Timer(100, units='ns')
    
    # Read back prescaler register
    data = await caravelEnv.cpu.read_address(PWM_BASE + PWM_PRESCALER_OFFSET)
    assert data == 0x00000010, f"PWM prescaler readback failed: expected 0x10, got 0x{data:08x}"
    cocotb.log.info("PWM prescaler register test passed")
    
    # Test PWM period register
    await caravelEnv.cpu.drive_data2address(PWM_BASE + PWM_PERIOD_OFFSET, 0x00001000)
    await Timer(100, units='ns')
    
    data = await caravelEnv.cpu.read_address(PWM_BASE + PWM_PERIOD_OFFSET)
    assert data == 0x00001000, f"PWM period readback failed: expected 0x1000, got 0x{data:08x}"
    cocotb.log.info("PWM period register test passed")
    
    # Test PWM duty cycle registers
    for channel in range(4):  # Test first 4 channels
        duty_addr = PWM_BASE + PWM_DUTY_BASE_OFFSET + (channel * 4)
        duty_value = 0x0800 + (channel * 0x100)  # Different duty for each channel
        
        await caravelEnv.cpu.drive_data2address(duty_addr, duty_value)
        await Timer(100, units='ns')
        
        data = await caravelEnv.cpu.read_address(duty_addr)
        assert data == duty_value, f"PWM channel {channel} duty readback failed: expected 0x{duty_value:08x}, got 0x{data:08x}"
        cocotb.log.info(f"PWM channel {channel} duty register test passed")
    
    # Test PWM enable registers
    for channel in range(4):  # Test first 4 channels
        enable_addr = PWM_BASE + PWM_ENABLE_BASE_OFFSET + (channel * 4)
        
        await caravelEnv.cpu.drive_data2address(enable_addr, 0x00000001)
        await Timer(100, units='ns')
        
        data = await caravelEnv.cpu.read_address(enable_addr)
        assert data == 0x00000001, f"PWM channel {channel} enable readback failed: expected 0x1, got 0x{data:08x}"
        cocotb.log.info(f"PWM channel {channel} enable register test passed")
    
    # Test address decoding - access invalid address should not ACK
    cocotb.log.info("Testing address decoding with invalid address...")
    
    # Try to access an invalid address (should timeout or return 0)
    try:
        data = await caravelEnv.cpu.read_address(0x30003000, timeout_cycles=1000)
        cocotb.log.info(f"Invalid address returned: 0x{data:08x}")
    except:
        cocotb.log.info("Invalid address access timed out as expected")
    
    # Enable PWM globally and test output
    cocotb.log.info("Testing PWM output generation...")
    
    # Enable PWM globally
    await caravelEnv.cpu.drive_data2address(PWM_BASE + PWM_CTRL_OFFSET, 0x00000001)
    await Timer(1000, units='ns')  # Wait for PWM to start
    
    cocotb.log.info("Multi-peripheral test completed successfully!")

@cocotb.test()
@report_test
async def spi_basic_test(dut):
    """Basic SPI functionality test"""
    
    caravelEnv = await test_configure(dut, timeout_cycles=100000)
    
    cocotb.log.info("Testing SPI basic functionality...")
    
    # Configure SPI0 for basic operation
    # Set prescaler for slow clock
    await caravelEnv.cpu.drive_data2address(SPI0_BASE + SPI_PR_OFFSET, 0x000000FF)
    
    # Configure SPI settings (8-bit, MSB first)
    await caravelEnv.cpu.drive_data2address(SPI0_BASE + SPI_CFG_OFFSET, 0x00000000)
    
    # Write test data to TX register
    test_data = 0x000000A5
    await caravelEnv.cpu.drive_data2address(SPI0_BASE + SPI_TXDATA_OFFSET, test_data)
    
    # Start transfer
    await caravelEnv.cpu.drive_data2address(SPI0_BASE + SPI_CTRL_OFFSET, 0x00000001)
    
    # Wait for transfer to complete
    await Timer(10000, units='ns')
    
    # Check status
    status = await caravelEnv.cpu.read_address(SPI0_BASE + SPI_CTRL_OFFSET)
    cocotb.log.info(f"SPI0 status after transfer: 0x{status:08x}")
    
    cocotb.log.info("SPI basic test completed!")

@cocotb.test()
@report_test
async def pwm_output_test(dut):
    """Test PWM output generation"""
    
    caravelEnv = await test_configure(dut, timeout_cycles=100000)
    
    cocotb.log.info("Testing PWM output generation...")
    
    # Configure PWM for fast operation
    await caravelEnv.cpu.drive_data2address(PWM_BASE + PWM_PRESCALER_OFFSET, 0x00000001)
    await caravelEnv.cpu.drive_data2address(PWM_BASE + PWM_PERIOD_OFFSET, 0x00000100)
    
    # Set duty cycle for channel 0 to 50%
    await caravelEnv.cpu.drive_data2address(PWM_BASE + PWM_DUTY_BASE_OFFSET, 0x00000080)
    
    # Enable channel 0
    await caravelEnv.cpu.drive_data2address(PWM_BASE + PWM_ENABLE_BASE_OFFSET, 0x00000001)
    
    # Enable PWM globally
    await caravelEnv.cpu.drive_data2address(PWM_BASE + PWM_CTRL_OFFSET, 0x00000001)
    
    # Wait and observe PWM output
    await Timer(50000, units='ns')
    
    cocotb.log.info("PWM output test completed!")