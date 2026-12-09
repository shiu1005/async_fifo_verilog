
# =====================================
# Gray Pointer CDC Register Selection
# =====================================

set w2r_src [get_cells -hierarchical -filter {
    NAME =~ u_wptr_full/wptr_reg* ||
    NAME == "u_wptr_full/wbin_reg[4]"
}]

set w2r_dst [get_cells -hierarchical -filter {
    NAME =~ u_sync_w2r/rq1_wptr_reg*
}]

set r2w_src [get_cells -hierarchical -filter {
    NAME =~ u_rptr_empty/rptr_reg* ||
    NAME == "u_rptr_empty/rbin_reg[4]"
}]

set r2w_dst [get_cells -hierarchical -filter {
    NAME =~ u_sync_r2w/wq1_rptr_reg*
}]

# =====================================
# Maximum Data Path Delay
# =====================================

set_max_delay -datapath_only \
    -from $w2r_src -to $w2r_dst 10.000

set_max_delay -datapath_only \
    -from $r2w_src -to $r2w_dst 14.000

# =====================================
# Gray Pointer Bus Skew
# =====================================

set_bus_skew \
    -from $w2r_src -to $w2r_dst 10.000

set_bus_skew \
    -from $r2w_src -to $r2w_dst 10.000
