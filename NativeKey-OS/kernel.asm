[BITS 16]
[ORG 0x8000]

%define KEY_BUFFER_SIZE 32
%define KEY_BUFFER_MASK (KEY_BUFFER_SIZE - 1)

start:
    cli
    xor ax, ax
    mov ds, ax
    mov es, ax
    mov ss, ax
    mov sp, 0x7C00

    mov ah, 0x00
    mov al, 0x03
    int 0x10
    mov si, banner
    call print_string

    mov word [0x24], keyboard_irq
    mov word [0x26], 0
    in al, 0x21
    and al, 0xFD
    out 0x21, al
    sti

    mov si, ready_message
    call print_string

.main_loop:
    call dequeue_key
    jc .overflow

    cmp al, 0x80
    jae .scan_event
    cmp al, 0x0D
    je .enter
    cmp al, 0x08
    je .backspace
    cmp al, 0x09
    je .tab
    cmp al, 0x1B
    je .escape
    test al, al
    jz .main_loop
    call print_char
    inc byte [typed_count]
    jmp .main_loop

.enter:
    mov byte [typed_count], 0
    mov si, newline
    call print_string
    jmp .main_loop

.backspace:
    cmp byte [typed_count], 0
    je .main_loop
    dec byte [typed_count]
    mov si, backspace_sequence
    call print_string
    jmp .main_loop

.tab:
    mov al, ' '
    call print_char
    mov al, ' '
    call print_char
    mov al, ' '
    call print_char
    mov al, ' '
    call print_char
    add byte [typed_count], 4
    jmp .main_loop

.escape:
    mov si, escape_label
    call print_string
    jmp .main_loop

.scan_event:
    and al, 0x7F
    mov [display_scan], al
    mov si, scan_prefix
    call print_string
    mov al, [display_scan]
    call print_hex_byte
    mov si, scan_suffix
    call print_string
    mov si, newline
    call print_string
    jmp .main_loop

.overflow:
    mov si, overflow_message
    call print_string
    jmp .main_loop

keyboard_irq:
    push ax
    push bx
    push cx
    push dx
    push si
    push di
    push ds
    push es

    xor ax, ax
    mov ds, ax
    in al, 0x60
    mov [raw_scan], al

    cmp al, 0xE0
    je .extended_prefix
    cmp al, 0xE1
    je .irq_done
    cmp byte [extended_prefix], 0
    jne .extended_key

    test al, 0x80
    jnz .key_release

    cmp al, 0x2A
    je .left_shift_down
    cmp al, 0x36
    je .right_shift_down
    cmp al, 0x1D
    je .irq_done
    cmp al, 0x38
    je .irq_done
    cmp al, 0x3A
    je .caps_lock
    cmp al, 0x3B
    jae .special_key

    xor bx, bx
    mov bl, al
    mov si, keymap
    mov al, [si + bx]
    mov [translated_key], al
    test al, al
    jz .irq_done

    xor dl, dl
    test byte [shift_flags], 0x03
    jz .check_caps
    mov dl, 1
.check_caps:
    mov al, [translated_key]
    cmp al, 'a'
    jb .select_map
    cmp al, 'z'
    ja .select_map
    cmp byte [caps_lock], 0
    je .select_map
    xor dl, 1
.select_map:
    test dl, dl
    jz .queue_character
    xor bx, bx
    mov bl, [raw_scan]
    mov si, shifted_keymap
    mov al, [si + bx]
.queue_character:
    call enqueue_key
    jmp .irq_done

.left_shift_down:
    or byte [shift_flags], 0x01
    jmp .irq_done
.right_shift_down:
    or byte [shift_flags], 0x02
    jmp .irq_done
.caps_lock:
    xor byte [caps_lock], 1
    jmp .irq_done

.key_release:
    and al, 0x7F
    cmp al, 0x2A
    je .left_shift_up
    cmp al, 0x36
    je .right_shift_up
    jmp .irq_done
.left_shift_up:
    and byte [shift_flags], 0xFE
    jmp .irq_done
.right_shift_up:
    and byte [shift_flags], 0xFD
    jmp .irq_done

.extended_prefix:
    mov byte [extended_prefix], 1
    jmp .irq_done
.extended_key:
    mov byte [extended_prefix], 0
    test al, 0x80
    jnz .irq_done
    or al, 0x80
    call enqueue_key
    jmp .irq_done

.special_key:
    or al, 0x80
    call enqueue_key

.irq_done:
    mov al, 0x20
    out 0x20, al
    pop es
    pop ds
    pop di
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
    iret

enqueue_key:
    push bx
    push cx
    mov bl, [keyboard_tail]
    mov cl, bl
    inc cl
    and cl, KEY_BUFFER_MASK
    cmp cl, [keyboard_head]
    je .full
    xor bh, bh
    mov [keyboard_buffer + bx], al
    mov [keyboard_tail], cl
    jmp .done
.full:
    mov byte [buffer_overflow], 1
.done:
    pop cx
    pop bx
    ret

dequeue_key:
.wait:
    cli
    mov al, [keyboard_head]
    cmp al, [keyboard_tail]
    jne .available
    cmp byte [buffer_overflow], 0
    jne .overflow
    sti
    hlt
    jmp .wait
.available:
    xor bx, bx
    mov bl, [keyboard_head]
    mov al, [keyboard_buffer + bx]
    inc byte [keyboard_head]
    and byte [keyboard_head], KEY_BUFFER_MASK
    sti
    clc
    ret
.overflow:
    mov byte [buffer_overflow], 0
    sti
    stc
    ret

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
    push cx
    push dx
    push si
    mov ah, 0x0E
    mov bh, 0
    int 0x10
    pop si
    pop dx
    pop cx
    pop bx
    pop ax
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
       db "       NATIVEKEY OS", 13, 10
       db "============================", 13, 10, 13, 10
       db "Own IRQ1 handler; no BIOS keyboard reads.", 13, 10, 0
ready_message db "IRQ1 handler installed. Type keys; Enter starts a new line.", 13, 10
              db "Shift and Caps Lock change letter case.", 13, 10, 0
newline db 13, 10, 0
backspace_sequence db 8, ' ', 8, 0
escape_label db "[ESC]", 0
scan_prefix db "[SCAN 0x", 0
scan_suffix db "]", 0
overflow_message db "[keyboard buffer full; key dropped]", 13, 10, 0

keymap:
    db 0, 27, '1', '2', '3', '4', '5', '6', '7', '8', '9', '0', '-', '='
    db 8, 9, 'q', 'w', 'e', 'r', 't', 'y', 'u', 'i', 'o', 'p', '[', ']'
    db 13, 0, 'a', 's', 'd', 'f', 'g', 'h', 'j', 'k', 'l', ';', 0x27, '`'
    db 0, 0x5C, 'z', 'x', 'c', 'v', 'b', 'n', 'm', ',', '.', '/', 0, '*'
    db 0, ' ', 0

shifted_keymap:
    db 0, 27, '!', '@', '#', '$', '%', '^', '&', '*', '(', ')', '_', '+'
    db 8, 9, 'Q', 'W', 'E', 'R', 'T', 'Y', 'U', 'I', 'O', 'P', '{', '}'
    db 13, 0, 'A', 'S', 'D', 'F', 'G', 'H', 'J', 'K', 'L', ':', 0x22, '~'
    db 0, '|', 'Z', 'X', 'C', 'V', 'B', 'N', 'M', '<', '>', '?', 0, '*'
    db 0, ' ', 0

raw_scan db 0
translated_key db 0
extended_prefix db 0
shift_flags db 0
caps_lock db 0
keyboard_head db 0
keyboard_tail db 0
buffer_overflow db 0
typed_count db 0
display_scan db 0
hex_value db 0
keyboard_buffer times KEY_BUFFER_SIZE db 0
