# GDB initialization file for Assembly Spinlock Demo

# Set Intel syntax for assembly display
set disassembly-flavor intel

# Enable pretty printing
set print pretty on

# Set history size
set history size 1000

# Enable tab completion
set auto-load safe-path /

# Set up useful aliases
define hook-run
    echo Starting program with GDB configuration...\n
end

define hook-quit
    echo Exiting GDB...\n
end

# Useful aliases for debugging
alias -a si = stepi
alias -a ni = nexti
alias -a bt = backtrace
alias -a info = info registers

# Auto-display useful information
display/i $pc
display/x $rax
display/x $rbx
display/x $rcx
display/x $rdx

echo GDB initialized for Assembly Spinlock Demo\n
echo Use 'help' for more commands\n
