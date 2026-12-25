[BITS 16]
[ORG 0x7C00]

%define STAGE2_SECTORS 8
%define STAGE2_ADDRESS 0x8000

start:
    cli
    xor ax, ax
    mov ds, ax
    mov ss, ax
    mov sp, 0x7C00
    sti
    mov [boot_drive], dl

    mov es, ax
    mov bx, STAGE2_ADDRESS
    mov ah, 0x02
    mov al, STAGE2_SECTORS
    mov ch, 0
    mov cl, 2
    mov dh, 0
    mov dl, [boot_drive]
    int 0x13
    jc disk_error

    jmp 0x0000:STAGE2_ADDRESS

disk_error:
    mov si, error_message
    call print_string
.halt:
    cli
    hlt
    jmp .halt

print_string:
    lodsb
    test al, al
    jz .done
    call print_char
    jmp print_string
.done:
    ret

print_char:
    push ax
    push bx
    push si
    mov ah, 0x0E
    mov bh, 0
    int 0x10
    pop si
    pop bx
    pop ax
    ret

error_message db "NativeKey OS: disk read error.", 13, 10, 0
boot_drive db 0

times 510 - ($ - $$) db 0
dw 0xAA55
