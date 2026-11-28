[LOCATION]:
- linespec - e.g. "factorial.c:fact:the_top"
- explicit location - "-source factorial.c -function fact -label the_top"
- address location - starts with a "*", e.g. "*main + 4"

[BREAKPOINTNUM] - b number from "info b"

# breakpoints

b [LOCATION] - set breakpoint
delete [BREAKPOINTNUM] - delete all breakpoints
clear [LOCATION] - delete breakpoint by location
enable [BREAKPOINTNUM] - enable b by num
disable [BREAKPOINTNUM] - disable b by num

# execute

quit - quit gdb
run [args] - run loaded program
kill - stop program

stepi - advance one instruction
nexti - stepi but step through procedure calls
continue - until next breakpoint
finish - until current stack frame returns
until
call

# examine

disas
x/FMT ADDRESS
print

# info

backtrace
display/FMT ADDRESS

info program
info functions
info address
info stack
info frame
info registers
info breakpoints

help
