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

;=====Portion 5=====
; ======================= game states ============================
; TitleUpd - Up/Down move the highlight, Enter selects, Esc exits
; in: lastkey   out: state   changes: none
TitleUpd:
pusha
mov al, [lastkey]
mov byte [lastkey], 0
cmp al, K_UP
je tu1
cmp al, K_DOWN
jne tu2
tu1:
xor word [menusel], 1           ; toggle START GAME / EXIT
jmp tu4
tu2:
cmp al, K_ESC
je tu3
cmp al, K_ENTER
jne tu4
cmp word [menusel], 0
jne tu3
call NewGame
jmp tu4
tu3:
mov word [state], ST_EXIT
tu4:
popa
ret

; TitleDraw - title screen with the menu and team details
; in: menusel   out: frame buffer   changes: none
TitleDraw:
pusha
push SKY
call ClearBuffer
mov cx, 20                      ; two rows of ground tiles
xor ax, ax
td1:
push ax
push 10
push T_GROUND
call DrawTile
push ax
push 11
push T_GROUND
call DrawTile
add ax, 16
loop td1
push 40
push 14
push 240
push 52
call DrawBox
mov cx, 52                      ; dotted line between the title rows
mov ax, 58
td2:
push ax
push 40
push WHITE
call PutPixel
add ax, 4
loop td2
push title_list
call DrawList
mov ax, YELLOW                  ; selected item yellow, the other white
mov bx, WHITE
mov dx, 84                      ; y of the '>' arrow
cmp word [menusel], 0
je td3
xchg ax, bx
mov dx, 100
td3:
push 120
push 84
push ax
push s_start
call DrawString
push 144
push 100
push bx
push s_exit
call DrawString
push 104
push dx
push YELLOW
push '>'
call DrawChar
push 48                         ; Mario and a Goomba on the ground
push 144
push spr_mstand
push 0
call DrawSprite
push 256
push 144
push spr_goomba
push 0
call DrawSprite
popa
ret

; NewGame - score, coins and lives for a new game, then the level
; in: none   out: game variables   changes: none
NewGame:
mov word [scorelo], 0
mov word [scorehi], 0
mov word [coins], 0
mov word [lives], 3
call ResetLevel
mov word [state], ST_PLAY
ret

; ResetLevel - map, enemies, Mario, camera and clock for a new life
; in: none   out: level variables   changes: none
ResetLevel:
pusha
mov si, map_orig                ; working map = original map
mov di, map
mov cx, MAP_W*MAP_H
rep movsb                       ; one block move restores every block
mov di, enemies                 ; empty the enemy table
mov cx, MAXEN*ESIZE/2
xor ax, ax
rep stosw
mov di, hero                    ; empty Mario's record
mov cx, ESIZE/2
rep stosw
mov si, enstart                 ; place the enemies from the start table
mov di, enemies
rl1:
lodsw                           ; type (0 = end of the table)
or ax, ax
jz rl3
or al, 0x80                     ; waiting until the camera comes near
mov [di+E_TYPE], al
lodsw
mov [di+E_X], ax
mov word [di+E_Y], 144          ; standing on the ground (row 9)
mov word [di+E_H], 16
mov ax, GOOMBAV
cmp byte [di+E_TYPE], EN_KOOPA+0x80
jne rl2
mov ax, KOOPAV
rl2:
mov [di+E_VX], ax               ; enemies walk to the left
add di, ESIZE
jmp rl1
rl3:
mov word [hero+E_X], 32         ; Mario at the level start, Small
mov word [hero+E_Y], 144
mov word [hero+E_H], 16
mov word [hp], 1
mov word [camx], 0
mov word [gtime], 300
mov word [secticks], 0
mov word [invuln], 0
mov word [chain], 0
mov word [facing], 0
mov word [poptime], 0
mov word [hidehero], 0
mov byte [touchflag], 0
mov byte [jumplock], 1
mov byte [lastkey], 0
popa
ret
