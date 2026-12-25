[BITS 16]
[ORG 0x7C00]

start:
    jmp 0x0000:canonical_start

canonical_start:
    cli
    xor ax, ax
    mov ds, ax
    mov es, ax
    mov ss, ax
    mov sp, 0x7C00
    sti

    mov ah, 0x00
    mov al, 0x03
    int 0x10

    mov si, banner
    call print_string

key_loop:
    xor ah, ah
    int 0x16
    mov [key_ascii], al
    mov [key_scan], ah

    mov si, line_prefix
    call print_string

    mov al, [key_ascii]
    cmp al, 0x20
    jb .show_scan
    cmp al, 0x7F
    jae .show_scan
    call print_char
    jmp .line_end

.show_scan:
    mov si, scan_prefix
    call print_string
    mov al, [key_scan]
    call print_hex_byte
    mov si, scan_suffix
    call print_string

.line_end:
    mov si, newline
    call print_string
    jmp key_loop

print_string:
    lodsb
    test al, al
    jz .done
    call print_char
    jmp print_string
.done:
    ret

print_char:
    push bx
    push si
    mov ah, 0x0E
    mov bh, 0
    int 0x10
    pop si
    pop bx
    ret

print_hex_byte:
    mov [hex_value], al
    mov al, [hex_value]
    shr al, 4
    call print_hex_digit
    mov al, [hex_value]
    and al, 0x0F
    call print_hex_digit
    ret

print_hex_digit:
    cmp al, 9
    jbe .decimal
    add al, 'A' - 10
    jmp .emit
.decimal:
    add al, '0'
.emit:
    call print_char
    ret

banner db "============================", 13, 10
       db "        KEYBOARD OS", 13, 10
       db "============================", 13, 10, 13, 10
       db "OS initialized.", 13, 10
       db "Keyboard driver ready.", 13, 10, 13, 10
       db "Press any key:", 13, 10, 13, 10, 0
line_prefix db "> ", 0
scan_prefix db "[scan 0x", 0
scan_suffix db "]", 0
newline db 13, 10, 0
key_ascii db 0
key_scan db 0
hex_value db 0

times 510 - ($ - $$) db 0
dw 0xAA55
