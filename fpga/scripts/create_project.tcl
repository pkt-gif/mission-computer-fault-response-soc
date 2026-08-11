namespace eval mission_soc_project {
    proc script_dir {} {
        return [file dirname [file normalize [info script]]]
    }
}

set script_dir [mission_soc_project::script_dir]
set repo_root [file normalize [file join $script_dir ../..]]
set build_dir [file normalize [file join $repo_root build vivado]]

file mkdir $build_dir
create_project mission_soc $build_dir -part xc7a35tcpg236-1 -force

set_property target_language Verilog [current_project]
set_property simulator_language Mixed [current_project]
set_property ip_repo_paths [list \
    [file join $repo_root fpga ip_repo fault_manager_ip_1_0] \
    [file join $repo_root fpga ip_repo myip_heartbeat_monitor_1_0] \
    [file join $repo_root fpga ip_repo safety_controller_1_0] \
] [current_project]
update_ip_catalog

add_files -norecurse [file join $repo_root rtl common eval_tick_generator.v]
source [file join $script_dir mission_soc_bd.tcl]

set bd_file [get_files -quiet */mission_soc.bd]
if {$bd_file eq ""} {
    error "mission_soc.bd was not created"
}

generate_target all $bd_file
set wrapper_file [make_wrapper -files $bd_file -top]
add_files -norecurse $wrapper_file
add_files -fileset constrs_1 -norecurse \
    [file join $repo_root fpga constraints basys3.xdc]

set_property top mission_soc_wrapper [get_filesets sources_1]
update_compile_order -fileset sources_1
update_compile_order -fileset sim_1
save_bd_design

puts "Mission SoC project created: $build_dir/mission_soc.xpr"
