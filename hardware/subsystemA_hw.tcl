# _hw.tcl file for subsystemA
package require -exact qsys 14.0

# module properties
set_module_property NAME {subsystemA_export}
set_module_property DISPLAY_NAME {subsystemA_export_display}

# default module properties
set_module_property VERSION {1.0}
set_module_property GROUP {default group}
set_module_property DESCRIPTION {default description}
set_module_property AUTHOR {author}

set_module_property COMPOSITION_CALLBACK compose
set_module_property opaque_address_map false

proc compose { } {
    # Instances and instance parameters
    # (disabled instances are intentionally culled)
    add_instance ASCII_to_Image altera_up_avalon_video_ascii_to_image 18.0
    set_instance_parameter_value ASCII_to_Image {colour_format} {1-bit Black/White}

    add_instance Avalon_MM_Bridge altera_avalon_mm_bridge 18.1
    set_instance_parameter_value Avalon_MM_Bridge {ADDRESS_UNITS} {SYMBOLS}
    set_instance_parameter_value Avalon_MM_Bridge {ADDRESS_WIDTH} {10}
    set_instance_parameter_value Avalon_MM_Bridge {DATA_WIDTH} {32}
    set_instance_parameter_value Avalon_MM_Bridge {LINEWRAPBURSTS} {0}
    set_instance_parameter_value Avalon_MM_Bridge {MAX_BURST_SIZE} {1}
    set_instance_parameter_value Avalon_MM_Bridge {MAX_PENDING_RESPONSES} {1}
    set_instance_parameter_value Avalon_MM_Bridge {PIPELINE_COMMAND} {0}
    set_instance_parameter_value Avalon_MM_Bridge {PIPELINE_RESPONSE} {0}
    set_instance_parameter_value Avalon_MM_Bridge {SYMBOL_WIDTH} {8}
    set_instance_parameter_value Avalon_MM_Bridge {USE_AUTO_ADDRESS_WIDTH} {1}
    set_instance_parameter_value Avalon_MM_Bridge {USE_RESPONSE} {0}

    add_instance Character_Buffer altera_avalon_onchip_memory2 18.1
    set_instance_parameter_value Character_Buffer {allowInSystemMemoryContentEditor} {0}
    set_instance_parameter_value Character_Buffer {blockType} {AUTO}
    set_instance_parameter_value Character_Buffer {copyInitFile} {0}
    set_instance_parameter_value Character_Buffer {dataWidth} {8}
    set_instance_parameter_value Character_Buffer {dataWidth2} {32}
    set_instance_parameter_value Character_Buffer {dualPort} {0}
    set_instance_parameter_value Character_Buffer {ecc_enabled} {0}
    set_instance_parameter_value Character_Buffer {enPRInitMode} {0}
    set_instance_parameter_value Character_Buffer {enableDiffWidth} {0}
    set_instance_parameter_value Character_Buffer {initMemContent} {1}
    set_instance_parameter_value Character_Buffer {initializationFileName} {onchip_mem.hex}
    set_instance_parameter_value Character_Buffer {instanceID} {NONE}
    set_instance_parameter_value Character_Buffer {memorySize} {4800.0}
    set_instance_parameter_value Character_Buffer {readDuringWriteMode} {DONT_CARE}
    set_instance_parameter_value Character_Buffer {resetrequest_enabled} {1}
    set_instance_parameter_value Character_Buffer {simAllowMRAMContentsFile} {0}
    set_instance_parameter_value Character_Buffer {simMemInitOnlyFilename} {0}
    set_instance_parameter_value Character_Buffer {singleClockOperation} {0}
    set_instance_parameter_value Character_Buffer {slave1Latency} {1}
    set_instance_parameter_value Character_Buffer {slave2Latency} {1}
    set_instance_parameter_value Character_Buffer {useNonDefaultInitFile} {0}
    set_instance_parameter_value Character_Buffer {useShallowMemBlocks} {0}
    set_instance_parameter_value Character_Buffer {writable} {1}

    add_instance Clock clock_source 18.1
    set_instance_parameter_value Clock {clockFrequency} {50000000.0}
    set_instance_parameter_value Clock {clockFrequencyKnown} {0}
    set_instance_parameter_value Clock {resetSynchronousEdges} {NONE}

    add_instance Memory_to_Stream altera_up_avalon_video_dma_controller 18.0
    set_instance_parameter_value Memory_to_Stream {addr_mode} {X-Y}
    set_instance_parameter_value Memory_to_Stream {back_start_address} {0}
    set_instance_parameter_value Memory_to_Stream {color_bits} {8}
    set_instance_parameter_value Memory_to_Stream {color_planes} {1}
    set_instance_parameter_value Memory_to_Stream {dma_enabled} {1}
    set_instance_parameter_value Memory_to_Stream {height} {60}
    set_instance_parameter_value Memory_to_Stream {mode} {From Memory to Stream}
    set_instance_parameter_value Memory_to_Stream {start_address} {0}
    set_instance_parameter_value Memory_to_Stream {width} {80}

    add_instance Scaler altera_up_avalon_video_scaler 18.0
    set_instance_parameter_value Scaler {color_bits} {8}
    set_instance_parameter_value Scaler {color_planes} {1}
    set_instance_parameter_value Scaler {height_in} {480}
    set_instance_parameter_value Scaler {height_scaling} {8}
    set_instance_parameter_value Scaler {include_channel} {0}
    set_instance_parameter_value Scaler {width_in} {640}
    set_instance_parameter_value Scaler {width_scaling} {8}

    # connections and connection parameters
    add_connection Avalon_MM_Bridge.m0 Character_Buffer.s1 avalon
    set_connection_parameter_value Avalon_MM_Bridge.m0/Character_Buffer.s1 arbitrationPriority {1}
    set_connection_parameter_value Avalon_MM_Bridge.m0/Character_Buffer.s1 baseAddress {0x0000}
    set_connection_parameter_value Avalon_MM_Bridge.m0/Character_Buffer.s1 defaultConnection {0}

    add_connection Clock.clk ASCII_to_Image.clk clock

    add_connection Clock.clk Avalon_MM_Bridge.clk clock

    add_connection Clock.clk Character_Buffer.clk1 clock

    add_connection Clock.clk Memory_to_Stream.clk clock

    add_connection Clock.clk Scaler.clk clock

    add_connection Clock.clk_reset ASCII_to_Image.reset reset

    add_connection Clock.clk_reset Avalon_MM_Bridge.reset reset

    add_connection Clock.clk_reset Character_Buffer.reset1 reset

    add_connection Clock.clk_reset Memory_to_Stream.reset reset

    add_connection Clock.clk_reset Scaler.reset reset

    add_connection Memory_to_Stream.avalon_dma_master Character_Buffer.s1 avalon
    set_connection_parameter_value Memory_to_Stream.avalon_dma_master/Character_Buffer.s1 arbitrationPriority {1}
    set_connection_parameter_value Memory_to_Stream.avalon_dma_master/Character_Buffer.s1 baseAddress {0x0000}
    set_connection_parameter_value Memory_to_Stream.avalon_dma_master/Character_Buffer.s1 defaultConnection {0}

    add_connection Memory_to_Stream.avalon_pixel_source Scaler.avalon_scaler_sink avalon_streaming

    add_connection Scaler.avalon_scaler_source ASCII_to_Image.avalon_ascii_sink avalon_streaming

    # exported interfaces
    add_interface char_buffer avalon slave
    set_interface_property char_buffer EXPORT_OF Avalon_MM_Bridge.s0
    add_interface char_control avalon slave
    set_interface_property char_control EXPORT_OF Memory_to_Stream.avalon_dma_control_slave
    add_interface char_source avalon_streaming source
    set_interface_property char_source EXPORT_OF ASCII_to_Image.avalon_image_source
    add_interface clk clock sink
    set_interface_property clk EXPORT_OF Clock.clk_in
    add_interface reset reset sink
    set_interface_property reset EXPORT_OF Clock.clk_in_reset

    # interconnect requirements
    set_interconnect_requirement {$system} {qsys_mm.clockCrossingAdapter} {HANDSHAKE}
    set_interconnect_requirement {$system} {qsys_mm.enableEccProtection} {FALSE}
    set_interconnect_requirement {$system} {qsys_mm.insertDefaultSlave} {FALSE}
    set_interconnect_requirement {$system} {qsys_mm.maxAdditionalLatency} {1}
}
