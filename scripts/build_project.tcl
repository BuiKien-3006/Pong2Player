# ==============================================================================
# Vivado Project Rebuild Script - VGA Game: Pong 2 Player (Arty A7-35T)
# Usage:
#   vivado -mode batch -source scripts/build_project.tcl
#   (or in Vivado Tcl Console: source scripts/build_project.tcl)
# ==============================================================================

set script_dir [file dirname [file normalize [info script]]]
set repo_root  [file normalize [file join $script_dir ".."]]
set proj_name  "Pong2Player"
set proj_dir   [file join $repo_root "vivado_build"]
set part_name  "xc7a35ticsg324-1L"

puts "INFO: Creating Vivado project '$proj_name' for part $part_name in $proj_dir"
create_project $proj_name $proj_dir -part $part_name -force

# Set target language to VHDL
set_property target_language VHDL [current_project]
set_property simulator_language VHDL [current_project]

# Add RTL design sources (VHDL-2008)
set rtl_files [list \
    [file join $repo_root "Pong2Player.srcs/sources_1/new/vga_controller.vhd"] \
    [file join $repo_root "Pong2Player.srcs/sources_1/new/pong_game.vhd"] \
    [file join $repo_root "Pong2Player.srcs/sources_1/new/pong_top.vhd"] \
]
add_files -norecurse -fileset sources_1 $rtl_files
foreach f $rtl_files {
    set_property file_type {VHDL 2008} [get_files $f]
}
set_property top pong_top [get_filesets sources_1]

# Add constraints
set xdc_file [file join $repo_root "Pong2Player.srcs/constrs_1/new/arty_a7.xdc"]
add_files -norecurse -fileset constrs_1 $xdc_file

# Add simulation testbenches
set sim_files [list \
    [file join $repo_root "Pong2Player.srcs/sim_1/new/tb_vga_controller.vhd"] \
    [file join $repo_root "Pong2Player.srcs/sim_1/new/tb_pong_game.vhd"] \
]
add_files -norecurse -fileset sim_1 $sim_files
foreach f $sim_files {
    set_property file_type {VHDL 2008} [get_files $f]
}
set_property top tb_pong_game [get_filesets sim_1]

update_compile_order -fileset sources_1
update_compile_order -fileset sim_1

puts "INFO: Project '$proj_name' created successfully."
puts "INFO: To synthesize, implement, and generate bitstream, run:"
puts "      launch_runs impl_1 -to_step write_bitstream -jobs 4"
