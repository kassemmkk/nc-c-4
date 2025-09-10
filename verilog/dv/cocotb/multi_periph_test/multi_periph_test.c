/*
 * Multi-Peripheral Test Firmware
 * 
 * Configures Caravel for multi-peripheral user project testing
 */

#include <firmware_apis.h>

// Base addresses
#define SPI0_BASE 0x30000000
#define SPI1_BASE 0x30000100
#define SPI2_BASE 0x30000200
#define SPI3_BASE 0x30000300
#define I2C0_BASE 0x30001000
#define I2C1_BASE 0x30001100
#define PWM_BASE  0x30002000

void multi_periph_test() {
    // Configure management GPIO for signaling
    ManagmentGpio_outputEnable();
    ManagmentGpio_write(0);
    
    // Configure all user project pads
    // SPI pads (0-19): configure as needed for SPI
    for (int i = 0; i < 20; i++) {
        if (i == 2 || i == 10 || i == 14 || i == 18) {
            // MISO pads - input
            GPIOs_configure(i, GPIO_MODE_MGMT_STD_INPUT_NOPULL);
        } else {
            // SCLK, MOSI, CS pads - output
            GPIOs_configure(i, GPIO_MODE_MGMT_STD_OUTPUT);
        }
    }
    
    // I2C pads (20-23): configure as bidirectional open-drain
    for (int i = 20; i < 24; i++) {
        GPIOs_configure(i, GPIO_MODE_MGMT_STD_BIDIRECTIONAL);
    }
    
    // PWM pads (24-37): configure as output
    for (int i = 24; i < 38; i++) {
        GPIOs_configure(i, GPIO_MODE_MGMT_STD_OUTPUT);
    }
    
    // Load all configurations
    GPIOs_loadConfigs();
    
    // Signal test start
    ManagmentGpio_write(1);
    
    // Simple register access tests
    volatile uint32_t *spi0_pr = (volatile uint32_t *)(SPI0_BASE + 0x10);
    volatile uint32_t *pwm_ctrl = (volatile uint32_t *)(PWM_BASE + 0x00);
    
    // Test SPI register access
    *spi0_pr = 0x12345678;
    uint32_t readback = *spi0_pr;
    
    // Test PWM register access  
    *pwm_ctrl = 0x00000001;
    readback = *pwm_ctrl;
    
    // Keep management GPIO high to indicate test completion
    while (1) {
        ManagmentGpio_write(1);
    }
}

void main() {
    multi_periph_test();
}