[BITS 16]
[ORG 0x7C00]

%define LOAD_SECTORS 15
%define KERNEL_ADDRESS 0x8000
%define BOOT_INFO_ADDRESS 0x5000
%define E820_ENTRIES_ADDRESS (BOOT_INFO_ADDRESS + 8)
%define E820_ENTRY_SIZE 24
%define E820_MAX_ENTRIES 32
%define E820_STATUS_AVAILABLE 0x01
%define E820_STATUS_TRUNCATED 0x02
%define E820_STATUS_FAILED 0x04

start:
    cli
    xor ax, ax
    mov ds, ax
    mov ss, ax
    mov sp, 0x7C00
    sti
    mov [boot_drive], dl

    call collect_e820

    xor ax, ax
    mov es, ax
    mov bx, KERNEL_ADDRESS
    mov ah, 0x02
    mov al, LOAD_SECTORS
    mov ch, 0
    mov cl, 2
    mov dh, 0
    mov dl, [boot_drive]
    int 0x13
    jc disk_error

    jmp 0x0000:KERNEL_ADDRESS

collect_e820:
    xor ax, ax
    mov es, ax
    mov dword [BOOT_INFO_ADDRESS], 0
    mov dword [BOOT_INFO_ADDRESS + 4], 0
    xor ebx, ebx

.next_entry:
    mov ax, [BOOT_INFO_ADDRESS]
    cmp ax, E820_MAX_ENTRIES
    jae .truncated

    imul ax, E820_ENTRY_SIZE
    mov di, E820_ENTRIES_ADDRESS
    add di, ax
    mov dword [es:di + 20], 1

    mov eax, 0xE820
    mov edx, 0x534D4150
    mov ecx, E820_ENTRY_SIZE
    int 0x15
    jc .failed
    cmp eax, 0x534D4150
    jne .failed
    cmp ecx, 20
    jb .failed

    inc dword [BOOT_INFO_ADDRESS]
    or dword [BOOT_INFO_ADDRESS + 4], E820_STATUS_AVAILABLE
    test ebx, ebx
    jnz .next_entry
    ret

.truncated:
    or dword [BOOT_INFO_ADDRESS + 4], E820_STATUS_TRUNCATED
    ret

.failed:
    or dword [BOOT_INFO_ADDRESS + 4], E820_STATUS_FAILED
    ret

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

error_message db "kernel32: boot disk read failed.", 13, 10, 0
boot_drive db 0

times 510 - ($ - $$) db 0
dw 0xAA55
