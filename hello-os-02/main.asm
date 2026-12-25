[BITS 16]
[ORG 0x7C00]

; NASM boot entry for the behavior implemented in main.c.
start:
    cli
    xor ax, ax
    mov ds, ax
    mov ss, ax
    mov sp, 0x7C00
    sti

    mov ah, 0x00
    mov al, 0x03
    int 0x10

    mov ah, 0x02
    mov bh, 0
    mov dh, 12
    mov dl, 34
    int 0x10

    mov si, msg
    call print_string

    mov ah, 0x02
    mov bh, 0
    mov dh, 14
    mov dl, 31
    int 0x10

    mov si, sign
    call print_string

.wait_key:
    mov ah, 0x00
    int 0x16
    cmp al, 'q'
    je shutdown
    cmp al, 'Q'
    je shutdown
    jmp .wait_key

shutdown:
    cli
    hlt
    jmp $

print_string:
    lodsb
    or al, al
    jz .done
    mov ah, 0x0E
    int 0x10
    jmp print_string
.done:
    ret

msg db "Hello, World!", 0
sign db "Booted with love ;)", 0

times 510 - ($ - $$) db 0
dw 0xAA55
