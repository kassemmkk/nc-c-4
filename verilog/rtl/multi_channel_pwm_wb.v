`default_nettype none

/*
 * Multi-Channel PWM Wishbone Wrapper
 * 
 * Provides 16 independent PWM channels with simple counter-based implementation
 */

module multi_channel_pwm_wb (
    input wire clk_i,
    input wire rst_i,
    input wire [31:0] adr_i,
    input wire [31:0] dat_i,
    output reg [31:0] dat_o,
    input wire [3:0] sel_i,
    input wire cyc_i,
    input wire stb_i,
    output reg ack_o,
    input wire we_i,
    output wire IRQ,
    output wire [15:0] pwm_out
);

    // Register addresses
    localparam CTRL_REG_ADDR      = 16'h0000;
    localparam PRESCALER_REG_ADDR = 16'h0004;
    localparam PERIOD_REG_ADDR    = 16'h0008;
    localparam IRQ_EN_REG_ADDR    = 16'h000C;
    localparam IRQ_STATUS_REG_ADDR = 16'h0010;
    
    // Duty cycle registers: 0x20 + 4*n (n=0-15)
    localparam DUTY_BASE_ADDR     = 16'h0020;
    
    // Enable registers: 0x60 + 4*n (n=0-15)  
    localparam ENABLE_BASE_ADDR   = 16'h0060;

    // Global control registers
    reg [31:0] ctrl_reg;
    reg [31:0] prescaler_reg;
    reg [31:0] period_reg;
    reg [31:0] irq_en_reg;
    reg [31:0] irq_status_reg;

    // Per-channel duty cycle and enable registers
    reg [15:0] duty_reg [0:15];
    reg enable_reg [0:15];

    // Wishbone interface
    wire wb_valid = cyc_i & stb_i;
    wire wb_we = we_i & wb_valid;

    // Address decoding
    wire ctrl_sel = (adr_i[15:0] == CTRL_REG_ADDR);
    wire prescaler_sel = (adr_i[15:0] == PRESCALER_REG_ADDR);
    wire period_sel = (adr_i[15:0] == PERIOD_REG_ADDR);
    wire irq_en_sel = (adr_i[15:0] == IRQ_EN_REG_ADDR);
    wire irq_status_sel = (adr_i[15:0] == IRQ_STATUS_REG_ADDR);
    
    wire duty_sel = (adr_i[15:6] == 10'h08) && (adr_i[5:2] < 4'd15);  // 0x20 >> 6 = 0x08
    wire enable_sel = (adr_i[15:6] == 10'h18) && (adr_i[5:2] < 4'd15);  // 0x60 >> 6 = 0x18
    
    wire [3:0] duty_idx = adr_i[5:2];
    wire [3:0] enable_idx = adr_i[5:2];

    // Global enable and interrupt enable
    wire global_en = ctrl_reg[0];
    wire global_irq_en = ctrl_reg[1];

    // PWM generation logic
    reg [31:0] prescaler_counter;
    reg [15:0] pwm_counter;
    wire prescaler_tick = (prescaler_counter == 0);
    
    // Prescaler counter
    always @(posedge clk_i or posedge rst_i) begin
        if (rst_i) begin
            prescaler_counter <= 32'h0;
        end else if (global_en) begin
            if (prescaler_tick) begin
                prescaler_counter <= prescaler_reg;
            end else begin
                prescaler_counter <= prescaler_counter - 1;
            end
        end
    end

    // PWM counter
    always @(posedge clk_i or posedge rst_i) begin
        if (rst_i) begin
            pwm_counter <= 16'h0;
        end else if (global_en && prescaler_tick) begin
            if (pwm_counter >= period_reg[15:0]) begin
                pwm_counter <= 16'h0;
            end else begin
                pwm_counter <= pwm_counter + 1;
            end
        end
    end

    // Generate PWM outputs
    genvar i;
    generate
        for (i = 0; i < 16; i = i + 1) begin : pwm_gen
            assign pwm_out[i] = global_en && enable_reg[i] && (pwm_counter < duty_reg[i]);
        end
    endgenerate

    // Register write logic
    integer j;
    always @(posedge clk_i or posedge rst_i) begin
        if (rst_i) begin
            ctrl_reg <= 32'h0;
            prescaler_reg <= 32'h1;
            period_reg <= 32'hFFFF;
            irq_en_reg <= 32'h0;
            irq_status_reg <= 32'h0;
            
            for (j = 0; j < 16; j = j + 1) begin
                duty_reg[j] <= 16'h0;
                enable_reg[j] <= 1'b0;
            end
        end else begin
            // Handle Wishbone writes
            if (wb_we) begin
                if (ctrl_sel) begin
                    ctrl_reg <= dat_i;
                end else if (prescaler_sel) begin
                    prescaler_reg <= dat_i;
                end else if (period_sel) begin
                    period_reg <= dat_i;
                end else if (irq_en_sel) begin
                    irq_en_reg <= dat_i;
                end else if (irq_status_sel) begin
                    // W1C - Write 1 to clear
                    irq_status_reg <= irq_status_reg & ~dat_i;
                end else if (duty_sel) begin
                    duty_reg[duty_idx] <= dat_i[15:0];
                end else if (enable_sel) begin
                    enable_reg[enable_idx] <= dat_i[0];
                end
            end
            
            // Handle interrupt generation (period overflow)
            if (period_overflow_event) begin
                irq_status_reg[0] <= 1'b1;
            end
        end
    end

    // Register read logic
    always @(*) begin
        dat_o = 32'h0;
        if (ctrl_sel) begin
            dat_o = ctrl_reg;
        end else if (prescaler_sel) begin
            dat_o = prescaler_reg;
        end else if (period_sel) begin
            dat_o = period_reg;
        end else if (irq_en_sel) begin
            dat_o = irq_en_reg;
        end else if (irq_status_sel) begin
            dat_o = irq_status_reg;
        end else if (duty_sel) begin
            dat_o = {16'h0, duty_reg[duty_idx]};
        end else if (enable_sel) begin
            dat_o = {31'h0, enable_reg[enable_idx]};
        end
    end

    // ACK generation
    always @(posedge clk_i or posedge rst_i) begin
        if (rst_i) begin
            ack_o <= 1'b0;
        end else if (wb_valid && !ack_o) begin
            ack_o <= 1'b1;
        end else begin
            ack_o <= 1'b0;
        end
    end

    // Interrupt generation (period overflow)
    wire period_overflow_event = global_en && prescaler_tick && (pwm_counter >= period_reg[15:0]);

    assign IRQ = global_irq_en && (|irq_status_reg);

endmodule

`default_nettype wire