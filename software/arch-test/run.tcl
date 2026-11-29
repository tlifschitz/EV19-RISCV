# Runs a list of riscv-arch-test images on the board through the In-System
# Memory Content Editor, without resetting the core between tests.
#
#   quartus_stp -t run.tcl <jobs file> <output dir>
#
# Each job line:  name rom.mif ram.mif sig_first_word sig_words timeout_s
# For each job: write ROM, write RAM, write START to the mailbox, poll the
# done flag, read the signature into <output dir>/<name>.signature (one hex
# word per line, lowest address first), or report a timeout.
# The core must already be idle in the runner (load idle.mif images and press
# KEY0 once, see run.py); this is checked before the first job.

set jobs_file [lindex $quartus(args) 0]
set out_dir   [lindex $quartus(args) 1]

set MAILBOX_WORD 1022  ;# 0x0200_0FF8
set DONE_WORD    1023  ;# 0x0200_0FFC
set START  57A27001
set DONE   D0D0D0D0

foreach hw [get_hardware_names] { if {[string match "USB-Blaster*" $hw]} { set hardware $hw } }
foreach dev [get_device_names -hardware_name $hardware] { if {[string match "@1*" $dev]} { set device $dev } }

set rom -1; set ram -1
foreach inst [get_editable_mem_instances -hardware_name $hardware -device_name $device] {
    if {[lindex $inst 5] eq "ROM"} { set rom [lindex $inst 0] }
    if {[lindex $inst 5] eq "RAM"} { set ram [lindex $inst 0] }
}
if {$rom < 0 || $ram < 0} { puts "ERROR: ROM/RAM instances not found"; exit 1 }

begin_memory_edit -hardware_name $hardware -device_name $device

proc read_word {inst addr} {
    return [string toupper [read_content_from_memory -instance_index $inst -start_address $addr -word_count 1 -content_in_hex]]
}

if {[read_word $ram $DONE_WORD] ne $DONE} {
    puts "NOT_IDLE: the core is not waiting in the runner (load the idle image and press KEY0)"
    end_memory_edit
    exit 2
}

set f [open $jobs_file r]
while {[gets $f line] >= 0} {
    if {[string trim $line] eq ""} continue
    lassign $line name rom_mif ram_mif sig_first sig_words timeout
    update_content_to_memory_from_file -instance_index $rom -mem_file_path $rom_mif -mem_file_type mif
    update_content_to_memory_from_file -instance_index $ram -mem_file_path $ram_mif -mem_file_type mif
    write_content_to_memory -instance_index $ram -start_address $MAILBOX_WORD -word_count 1 -content $START -content_in_hex
    set t0 [clock milliseconds]
    set ok 0
    while {[clock milliseconds] - $t0 < $timeout * 1000} {
        if {[read_word $ram $DONE_WORD] eq $DONE} { set ok 1; break }
        after 20
    }
    set ms [expr {[clock milliseconds] - $t0}]
    if {!$ok} {
        puts "RESULT $name TIMEOUT $ms"
        flush stdout
        break   ;# the core is stuck; it needs a reset (KEY0)
    }
    # One bulk read; the hex string lists the highest address first.
    set hex [read_content_from_memory -instance_index $ram -start_address $sig_first -word_count $sig_words -content_in_hex]
    set out [open [file join $out_dir "$name.signature"] w]
    for {set i [expr {$sig_words - 1}]} {$i >= 0} {incr i -1} {
        puts $out [string tolower [string range $hex [expr {$i * 8}] [expr {$i * 8 + 7}]]]
    }
    close $out
    puts "RESULT $name DONE $ms"
    flush stdout
}
close $f
end_memory_edit
