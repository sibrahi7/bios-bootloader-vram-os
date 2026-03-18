org 0x4567

start_datetime:
    ; set DS = CS so data labels work
    push cs
    pop ds

    ; clear screen using VRAM
    call my_clr

    ; print title
    mov dh, 5
    mov dl, 10
    mov bl, 0x0F
    mov bp, msg_datetime
    mov cx, msg_datetime_len
    call my_ptstr

    ; get time from BIOS INT 1Ah
    mov ah, 02h
    int 1Ah

    ; CH = hour, CL = minute, DH = second (BCD)
    mov dh, 7
    mov dl, 10
    mov bl, 0x0E
    mov bp, msg_time
    mov cx, msg_time_len
    call my_ptstr
        ; get time from BIOS INT 1Ah
    mov ah, 02h
    int 1Ah

    ; save BIOS time values first
    mov [time_hour], ch
    mov [time_min],  cl
    mov [time_sec],  dh

    mov dh, 7
    mov dl, 10
    mov bl, 0x0E
    mov bp, msg_time
    mov cx, msg_time_len
    call my_ptstr

    mov byte [cursor_dt_row], 7
    mov byte [cursor_dt_col], 16

    ; display HH:MM:SS
    mov al, [time_hour]
    call print_bcd_byte
    mov al, ':'
    call print_char
    mov al, [time_min]
    call print_bcd_byte
    mov al, ':'
    call print_char
    mov al, [time_sec]
    call print_bcd_byte

    ; get date
    mov ah, 04h
    int 1Ah
    
    ; save date
    mov [date_century], ch
    mov [date_year],    cl
    mov [date_month],   dh
    mov [date_day],     dl

    ; print "Date:"
    mov dh, 9
    mov dl, 10
    mov bl, 0x0E
    mov bp, msg_date
    mov cx, msg_date_len
    call my_ptstr
    
    mov byte [cursor_dt_row], 9
    mov byte [cursor_dt_col], 16

    ; print MM/DD/CCYY
    mov al, [date_month]
    call print_bcd_byte
    mov al, '/'
    call print_char
    mov al, [date_day]
    call print_bcd_byte
    mov al, '/'
    call print_char
   
    ; OPTIONAL FIX: force century 20
    mov al, 0x20
    call print_bcd_byte

    mov al, [date_year]
    call print_bcd_byte

    ; prompt
    mov dh, 12
    mov dl, 10
    mov bl, 0x0A
    mov bp, msg_continue
    mov cx, msg_continue_len
    call my_ptstr

    ; wait key
    mov ah, 00h
    int 16h

    call my_clr

    jmp $


; -----------------------------
; print one ASCII character at current cursor_dt_row/cursor_dt_col
; -----------------------------
  print_char:
    push ax
    push bx
    push dx
    push es
    push di

    mov ah, 0          ; clear AH so AX = char
    push ax            ; save char

    mov ax, 0xB800
    mov es, ax

    xor ax, ax
    mov al, [cursor_dt_row]
    mov bl, 160
    mul bl
    mov di, ax

    xor ax, ax
    mov al, [cursor_dt_col]
    shl ax, 1
    add di, ax

    pop ax             ; restore character

    mov [es:di], al
    mov byte [es:di+1], 0x0F

    inc byte [cursor_dt_col]

    pop di
    pop es
    pop dx
    pop bx
    pop ax
    ret
; -----------------------------
; print packed BCD byte as two digits
; -----------------------------
print_bcd_byte:
    push ax

    mov ah, al
    shr al, 4
    add al, '0'
    call print_char

    mov al, ah
    and al, 0x0F
    add al, '0'
    call print_char

    pop ax
    ret

; -----------------------------
; clear screen by VRAM with '.'
; -----------------------------
my_clr:
    push ax
    push cx
    push es
    push di

    mov ax, 0xB800
    mov es, ax
    xor di, di
    mov ax, 0x072E      ; '.' with attribute 07
    mov cx, 2000

clr_loop:
    stosw
    loop clr_loop

    pop di
    pop es
    pop cx
    pop ax
    ret

; -----------------------------
; quick string print to VRAM
; DS:BP = string, CX = len
; DH=row, DL=col, BL=color
; -----------------------------
my_ptstr:
    mov si, cx
    mov di, 0xB800
    mov es, di

.cursor:
    mov al, 160
    mul dh

    mov cl, dl
    add cl, cl
    mov ch, 0
    add ax, cx
    mov di, ax

.loop2:
    mov ah, byte [ds:bp]
    cmp ah, 10
    je .break

    cmp ah, 13
    je .next

    mov byte [es:di], ah
    inc di
    mov byte [es:di], bl
    inc di

    inc dl
    cmp dl, 80
    je .newline
.next:
    inc bp
    dec si
    jne .loop2
    ret

.newline:
    mov dl, 0
    inc dh
    jmp .next

.break:
    inc bp
    mov dl, 0
    inc dh
    jmp .cursor

cursor_dt_row db 7
cursor_dt_col db 16

msg_datetime db 'DATE AND TIME SCREEN'
msg_datetime_len equ $ - msg_datetime

msg_time db 'Time: '
msg_time_len equ $ - msg_time

msg_date db 'Date: '
msg_date_len equ $ - msg_date

msg_continue db 'Press a key to continue ...'
msg_continue_len equ $ - msg_continue

time_hour db 0
time_min  db 0
time_sec  db 0

date_century db 0
date_year    db 0
date_month   db 0
date_day     db 0
