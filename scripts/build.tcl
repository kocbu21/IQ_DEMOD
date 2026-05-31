set cmd [lindex $argv 0]
if {$cmd eq ""} { set cmd "bitstream" }

set script_dir [file normalize [file dirname [info script]]]
set proj_dir   [file normalize [file join $script_dir ".."]]
set build_dir  [file join $proj_dir "build"]
set proj_name  "iq_demod_build"
set proj_file  [file join $build_dir "$proj_name.xpr"]
set part       "xc7z020clg400-1"
set top_module "iq_demod_fpga_top"

proc create_proj {} {
    global proj_dir build_dir proj_name part top_module proj_file

    if {[file exists $proj_file]} {
        open_project $proj_file
        return
    }

    if {[file exists $build_dir]} { file delete -force $build_dir }
    file mkdir $build_dir

    create_project $proj_name $build_dir -part $part -force

    set src_files [glob -nocomplain [file join $proj_dir "src" "*.v"]]
    add_files -fileset sources_1 -norecurse $src_files
    set_property top $top_module [get_filesets sources_1]

    set xdc_files [glob -nocomplain [file join $proj_dir "constraints" "*.xdc"]]
    if {[llength $xdc_files] > 0} {
        add_files -fileset constrs_1 -norecurse $xdc_files
    }

    create_ip -name xfft -vendor xilinx.com -library ip -version 9.1 \
        -module_name xfft_3
    set_property -dict [list                                                  \
        CONFIG.transform_length                          {512}                \
        CONFIG.implementation_options                    {pipelined_streaming_io} \
        CONFIG.run_time_configurable_transform_length    {false}              \
        CONFIG.data_format                               {fixed_point}        \
        CONFIG.input_width                               {16}                 \
        CONFIG.phase_factor_width                        {16}                 \
        CONFIG.scaling_options                           {scaled}             \
        CONFIG.rounding_modes                            {convergent_rounding} \
        CONFIG.output_ordering                           {natural_order}      \
        CONFIG.xk_index                                  {true}               \
        CONFIG.ovflo                                     {false}              \
        CONFIG.throttle_scheme                           {nonrealtime}        \
        CONFIG.channels                                  {1}                  \
        CONFIG.aclken                                    {false}              \
        CONFIG.aresetn                                   {false}              \
        CONFIG.target_clock_frequency                    {100}                \
        CONFIG.target_data_throughput                    {100}                \
        CONFIG.butterfly_type                            {use_luts}           \
        CONFIG.complex_mult_type                         {use_mults_resources} \
        CONFIG.memory_options_data                       {block_ram}          \
        CONFIG.memory_options_phase_factors              {block_ram}          \
        CONFIG.memory_options_reorder                    {block_ram}          \
        CONFIG.memory_options_hybrid                     {false}              \
        CONFIG.number_of_stages_using_block_ram_for_data_and_phase_factors {2} \
        CONFIG.cyclic_prefix_insertion                   {false}              \
    ] [get_ips xfft_3]
    generate_target {synthesis simulation} [get_ips xfft_3]

    create_ip -name ila -vendor xilinx.com -library ip -version 6.2 \
        -module_name ila_0
    set_property -dict [list \
        CONFIG.C_NUM_OF_PROBES        {6}     \
        CONFIG.C_PROBE0_WIDTH         {16}    \
        CONFIG.C_PROBE1_WIDTH         {16}    \
        CONFIG.C_PROBE2_WIDTH         {16}    \
        CONFIG.C_PROBE3_WIDTH         {16}    \
        CONFIG.C_PROBE4_WIDTH         {2}     \
        CONFIG.C_PROBE5_WIDTH         {1}     \
        CONFIG.C_DATA_DEPTH           {8192}  \
        CONFIG.C_INPUT_PIPE_STAGES    {0}     \
        CONFIG.C_EN_STRG_QUAL         {1}     \
        CONFIG.C_ADV_TRIGGER          {false} \
    ] [get_ips ila_0]
    generate_target {synthesis simulation} [get_ips ila_0]

    set tb_files [glob -nocomplain [file join $proj_dir "tb" "*.v"]]
    if {[llength $tb_files] > 0} {
        add_files -fileset sim_1 -norecurse $tb_files
        set_property top iq_demod_top_module_tb [get_filesets sim_1]
    }

    update_compile_order -fileset sources_1
    update_compile_order -fileset sim_1

    set_property STEPS.SYNTH_DESIGN.ARGS.FLATTEN_HIERARCHY rebuilt           [get_runs synth_1]
    set_property STEPS.SYNTH_DESIGN.ARGS.CONTROL_SET_OPT_THRESHOLD 16        [get_runs synth_1]
    set_property STEPS.SYNTH_DESIGN.ARGS.FSM_EXTRACTION one_hot              [get_runs synth_1]
    set_property STEPS.SYNTH_DESIGN.ARGS.RESOURCE_SHARING auto               [get_runs synth_1]

    set_property strategy "Area_Explore" [get_runs impl_1]
}

proc open_proj_if_exists {} {
    global proj_file
    if {![catch {current_project} cur] && $cur ne ""} {
        return
    }
    if {![file exists $proj_file]} {
        create_proj
    } else {
        open_project $proj_file
    }
}

proc run_synth {} {
    open_proj_if_exists
    reset_run synth_1
    launch_runs synth_1 -jobs 4
    wait_on_run synth_1
    if {[get_property PROGRESS [get_runs synth_1]] != "100%"} {
        exit 1
    }
}

proc run_impl {} {
    open_proj_if_exists
    if {[get_property PROGRESS [get_runs synth_1]] != "100%"} {
        run_synth
    }
    reset_run impl_1
    launch_runs impl_1 -jobs 4
    wait_on_run impl_1
    if {[get_property PROGRESS [get_runs impl_1]] != "100%"} {
        exit 1
    }
}

proc run_bitstream {} {
    open_proj_if_exists
    if {[get_property PROGRESS [get_runs synth_1]] != "100%"} {
        run_synth
    }
    reset_run impl_1
    launch_runs impl_1 -to_step write_bitstream -jobs 4
    wait_on_run impl_1
    if {[get_property PROGRESS [get_runs impl_1]] != "100%"} {
        exit 1
    }
}

proc run_sim {} {
    open_proj_if_exists
    set_property top iq_demod_top_module_tb [get_filesets sim_1]
    launch_simulation -mode behavioral
    run all
    close_sim
}

switch -- $cmd {
    "project"   { create_proj }
    "synth"     { run_synth }
    "impl"      { run_impl }
    "bitstream" { run_bitstream }
    "sim"       { run_sim }
    default {
        exit 1
    }
}

catch {close_project}
