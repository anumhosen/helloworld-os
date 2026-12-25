[BITS 16]

%define CODE_SELECTOR 0x08
%define DATA_SELECTOR 0x10

section .text.start
global _start
extern kernel_main
extern __bss_start
extern __bss_end

_start:
    cli
    xor ax, ax
    mov ds, ax
    mov es, ax
    mov ss, ax
    mov sp, 0x7C00

    in al, 0x92
    or al, 0x02
    and al, 0xFE
    out 0x92, al

    lgdt [gdt_descriptor]
    mov eax, cr0
    or eax, 0x01
    mov cr0, eax
    jmp CODE_SELECTOR:protected_entry

[BITS 32]
protected_entry:
    mov ax, DATA_SELECTOR
    mov ds, ax
    mov es, ax
    mov fs, ax
    mov gs, ax
    mov ss, ax
    mov esp, kernel_stack_top
    cld

    mov edi, __bss_start
    mov ecx, __bss_end
    sub ecx, __bss_start
    xor eax, eax
    rep stosb

    push dword 0x5000
    call kernel_main

.halt:
    cli
    hlt
    jmp .halt

section .rodata
align 8
gdt_start:
    dq 0x0000000000000000
    dq 0x00CF9A000000FFFF
    dq 0x00CF92000000FFFF
gdt_end:

gdt_descriptor:
    dw gdt_end - gdt_start - 1
    dd gdt_start

section .bss
align 16
kernel_stack_bottom:
    resb 16384
kernel_stack_top:
