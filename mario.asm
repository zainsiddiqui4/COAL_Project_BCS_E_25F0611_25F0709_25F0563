;=====Portion 3=====
; ======================= main loop ==============================
; Every timer tick runs one update of the current state. If drawing
; was slow and ticks were missed, extra updates are run so the game
; speed stays the same on every PC. Then the frame is drawn once.
mainloop:
call WaitTick                   ; ax = ticks passed since last time
mov cx, ax
ml1:
inc word [frame]
mov bx, [state]
shl bx, 1                       ; word table
call [updtab+bx]                ; update procedure of this state
cmp word [state], ST_EXIT
je quit
loop ml1
mov bx, [state]
shl bx, 1
call [drawtab+bx]               ; draw procedure of this state
call CopyBuffer                 ; show the finished frame
jmp mainloop

quit:
mov al, 0x36
out 0x43, al
xor al, al
out 0x40, al                    ; divisor 0 = 65536: normal 18.2 Hz
out 0x40, al
push ds
lds dx, [oldtimer]              ; ds:dx = old timer handler
mov ax, 0x2508
int 0x21
pop ds
push ds
lds dx, [oldkb]
mov ax, 0x2509
int 0x21
pop ds
mov ax, 0x0003
int 0x10                        ; back to text mode
mov ax, 0x4c00
int 0x21
