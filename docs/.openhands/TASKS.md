# Task List

1. ✅ Analyze requirements and create project documentation
Created comprehensive documentation including register maps, pad assignments, and integration notes. Updated main README.
2. 🔄 Set up Caravel user project template
Copied Caravel template. Now setting up IP linking structure.
3. ⏳ Design and implement RTL peripherals
Create SPI master, I2C controller, and PWM modules using pre-installed IPs where available
4. ⏳ Create Wishbone bus wrapper
Implement the main user project with Wishbone interface, address decoding, and peripheral instantiation
5. ⏳ Integrate into user_project_wrapper
Update user_project_wrapper.v to instantiate the wishbone wrapper and configure pad connections
6. ⏳ Create cocotb verification tests
Develop comprehensive cocotb tests for all peripherals and integration
7. ⏳ Run OpenLane synthesis and hardening
Configure and run OpenLane for both the user macro and user_project_wrapper
8. ⏳ Final validation and documentation
Validate the complete integration and update all documentation

