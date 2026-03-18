org 0x7C00

start:
    cli
    xor ax, ax
    mov ds, ax
    mov es, ax
    mov ss, ax
    mov sp, 0x7C00
    sti

    mov [boot_drive], dl

    ; clear screen by VRAM
    call my_clr

    ; load sector 1 (logo) to 0000:7E00
    mov ax, 0x0000
    mov es, ax
    mov bx, 0x7E00
    mov ah, 0x02
    mov al, 1
    mov ch, 0
    mov cl, 2
    mov dh, 0
    mov dl, [boot_drive]
    int 13h
    jc disk_error

    ; display logo by BIOS INT 10h AH=13h
    mov ax, 0x0000
    mov es, ax
    mov bp, 0x7E00
    mov ah, 0x13
    mov al, 1
    mov bh, 0
    mov bl, 0x0F
    mov dh, 2
    mov dl, 10
    mov cx, logo_len
    int 10h

    ; display a message
    mov ah, 0x13
    mov al, 1
    mov bh, 0
    mov bl, 0x0E
    mov dh, 8
    mov dl, 10
    mov bp, msg_loading
    mov cx, msg_loading_len
    push cs
    pop es
    int 10h

    ; load sector 2 (datetime) to 0003:4567
    mov ax, 0x0003
    mov es, ax
    mov bx, 0x4567
    mov ah, 0x02
    mov al, 1
    mov ch, 0
    mov cl, 3
    mov dh, 0
    mov dl, [boot_drive]
    int 13h
    jc disk_error

    ; far jump to 0003:4567
    jmp 0x0003:0x4567

back_in_mbr:
    mov ah, 0x0E
    mov al, '$'
    mov bh, 0
    mov bl, 0x0F
    int 10h

hang:
    jmp hang

disk_error:
    mov ah, 0x13
    mov al, 1
    mov bh, 0
    mov bl, 0x0C
    mov dh, 20
    mov dl, 10
    mov bp, msg_error
    mov cx, msg_error_len
    push cs
    pop es
    int 10h
    jmp hang

; -----------------------------
; clear screen by VRAM using '.'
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

boot_drive db 0

msg_loading db 'Loading datetime module ...'
msg_loading_len equ $ - msg_loading

msg_error db 'Disk read error!'
msg_error_len equ $ - msg_error

logo_len equ 36

times 510-($-$$) db 0
dw 0xAA55

