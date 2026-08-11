set script_dir [file dirname [file normalize [info script]]]
set repo_root [file normalize [file join $script_dir ../..]]

source [file join $script_dir create_project.tcl]

launch_runs synth_1 -jobs 4
wait_on_run synth_1

launch_runs impl_1 -to_step write_bitstream -jobs 4
wait_on_run impl_1

set impl_status [get_property STATUS [get_runs impl_1]]
if {[string first "Complete" $impl_status] < 0} {
    error "Implementation did not complete: $impl_status"
}

set handoff_dir [file join $repo_root build hardware-handoff]
file mkdir $handoff_dir
write_hw_platform -fixed -include_bit -force \
    -file [file join $handoff_dir mission_soc_wrapper.xsa]

puts "Bitstream and hardware handoff completed: $handoff_dir"
