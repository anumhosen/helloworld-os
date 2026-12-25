[BITS 16]
[ORG 0x8000]

%define MAX_LINE 60

start:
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

.prompt:
    mov byte [line_len], 0
    mov byte [cursor_pos], 0
    mov byte [buffer], 0
    mov si, prompt
    call print_string
    mov ah, 0x03
    mov bh, 0
    int 0x10
    mov [input_row], dh
    mov [input_column], dl

.read_key:
    xor ah, ah
    int 0x16
    mov [key_ascii], al
    mov [key_scan], ah

    cmp al, 0x0D
    je .enter
    cmp al, 0x08
    je .backspace
    test al, al
    jz .extended
    cmp al, 0x20
    jb .read_key
    cmp al, 0x7F
    jae .read_key
    call insert_character
    jmp .read_key

.extended:
    cmp byte [key_scan], 0x4B
    je .left
    cmp byte [key_scan], 0x4D
    je .right
    cmp byte [key_scan], 0x47
    je .home
    cmp byte [key_scan], 0x4F
    je .end
    jmp .read_key

.left:
    cmp byte [cursor_pos], 0
    je .read_key
    dec byte [cursor_pos]
    call redraw_line
    jmp .read_key

.right:
    mov al, [cursor_pos]
    cmp al, [line_len]
    jae .read_key
    inc byte [cursor_pos]
    call redraw_line
    jmp .read_key

.home:
    mov byte [cursor_pos], 0
    call redraw_line
    jmp .read_key

.end:
    mov al, [line_len]
    mov [cursor_pos], al
    call redraw_line
    jmp .read_key

.backspace:
    cmp byte [cursor_pos], 0
    je .read_key
    dec byte [cursor_pos]
    xor bx, bx
    mov bl, [cursor_pos]
.backspace_shift:
    cmp bl, [line_len]
    jae .backspace_finish
    mov al, [buffer + bx + 1]
    mov [buffer + bx], al
    inc bl
    jmp .backspace_shift
.backspace_finish:
    dec byte [line_len]
    xor bx, bx
    mov bl, [line_len]
    mov byte [buffer + bx], 0
    call redraw_line
    jmp .read_key

.enter:
    mov dh, [input_row]
    mov dl, [input_column]
    add dl, [line_len]
    mov ah, 0x02
    mov bh, 0
    int 0x10
    mov si, newline
    call print_string
    xor bx, bx
    mov bl, [line_len]
    mov byte [buffer + bx], 0
    call process_command
    jmp .prompt

insert_character:
    cmp byte [line_len], MAX_LINE
    jae .done
    xor bx, bx
    mov bl, [line_len]
.shift_right:
    cmp bl, [cursor_pos]
    jbe .insert
    mov al, [buffer + bx - 1]
    mov [buffer + bx], al
    dec bl
    jmp .shift_right
.insert:
    xor bx, bx
    mov bl, [cursor_pos]
    mov al, [key_ascii]
    mov [buffer + bx], al
    inc byte [line_len]
    inc byte [cursor_pos]
    xor bx, bx
    mov bl, [line_len]
    mov byte [buffer + bx], 0
    call redraw_line
.done:
    ret

redraw_line:
    mov ah, 0x02
    mov bh, 0
    mov dh, [input_row]
    mov dl, [input_column]
    int 0x10

    xor cx, cx
    mov cl, [line_len]
    mov si, buffer
.draw_character:
    jcxz .clear_tail
    lodsb
    call print_char
    loop .draw_character
.clear_tail:
    mov al, ' '
    call print_char

    mov ah, 0x02
    mov bh, 0
    mov dh, [input_row]
    mov dl, [input_column]
    add dl, [cursor_pos]
    int 0x10
    ret

process_command:
    cmp byte [line_len], 0
    je .done

    mov si, buffer
    mov di, command_help
    call string_equal
    je .help

    mov si, buffer
    mov di, command_about
    call string_equal
    je .about

    mov si, buffer
    mov di, command_clear
    call string_equal
    je .clear

    mov si, buffer
    mov di, command_reboot
    call string_equal
    je .reboot

    mov si, unknown_command
    call print_string
    jmp .done

.help:
    mov si, help_message
    call print_string
    jmp .done

.about:
    mov si, about_message
    call print_string
    jmp .done

.clear:
    mov ah, 0x00
    mov al, 0x03
    int 0x10
    jmp .done

.reboot:
    mov si, reboot_message
    call print_string
    cli
.wait_controller:
    in al, 0x64
    test al, 0x02
    jnz .wait_controller
    mov al, 0xFE
    out 0x64, al
.halt:
    hlt
    jmp .halt

.done:
    ret

string_equal:
.compare:
    lodsb
    cmp al, [di]
    jne .done
    inc di
    test al, al
    jnz .compare
.done:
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

banner db "============================", 13, 10
       db "          SHELL OS", 13, 10
       db "============================", 13, 10, 13, 10
       db "Type help for available commands.", 13, 10, 13, 10, 0
prompt db "shell> ", 0
newline db 13, 10, 0
help_message db "Commands: help, clear, about, reboot", 13, 10, 0
about_message db "Shell OS - a tiny BIOS command shell.", 13, 10, 0
unknown_command db "Unknown command. Type help.", 13, 10, 0
reboot_message db "Rebooting...", 13, 10, 0
command_help db "help", 0
command_about db "about", 0
command_clear db "clear", 0
command_reboot db "reboot", 0
key_ascii db 0
key_scan db 0
input_row db 0
input_column db 0
line_len db 0
cursor_pos db 0
buffer times MAX_LINE + 1 db 0
