
# =====================================
# Async FIFO Timing Constraints
# =====================================

# Write Clock: 100 MHz
create_clock -name wclk -period 10.000 [get_ports wclk]

# Read Clock: 71.43 MHz
create_clock -name rclk -period 14.000 [get_ports rclk]
