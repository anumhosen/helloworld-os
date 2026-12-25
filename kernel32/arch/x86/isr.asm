[BITS 32]

section .text
extern exception_handler
extern pit_irq_handler
extern keyboard_irq_handler

%macro ISR_NO_ERROR 1
global isr%1
isr%1:
    push dword 0
    push dword %1
    jmp exception_common
%endmacro

%macro ISR_ERROR 1
global isr%1
isr%1:
    push dword %1
    jmp exception_common
%endmacro

ISR_NO_ERROR 0
ISR_NO_ERROR 1
ISR_NO_ERROR 2
ISR_NO_ERROR 3
ISR_NO_ERROR 4
ISR_NO_ERROR 5
ISR_NO_ERROR 6
ISR_NO_ERROR 7
ISR_ERROR    8
ISR_NO_ERROR 9
ISR_ERROR    10
ISR_ERROR    11
ISR_ERROR    12
ISR_ERROR    13
ISR_ERROR    14
ISR_NO_ERROR 15
ISR_NO_ERROR 16
ISR_ERROR    17
ISR_NO_ERROR 18
ISR_NO_ERROR 19
ISR_NO_ERROR 20
ISR_ERROR    21
ISR_NO_ERROR 22
ISR_NO_ERROR 23
ISR_NO_ERROR 24
ISR_NO_ERROR 25
ISR_NO_ERROR 26
ISR_NO_ERROR 27
ISR_NO_ERROR 28
ISR_ERROR    29
ISR_ERROR    30
ISR_NO_ERROR 31

exception_common:
    pusha
    mov ax, 0x10
    mov ds, ax
    mov es, ax
    mov fs, ax
    mov gs, ax

    mov eax, [esp + 32]
    mov edx, [esp + 36]
    and esp, 0xFFFFFFF0
    sub esp, 8
    push edx
    push eax
    call exception_handler

.halt:
    cli
    hlt
    jmp .halt

%macro IRQ_STUB 2
global irq%1_stub
irq%1_stub:
    pushad
    mov ax, 0x10
    mov ds, ax
    mov es, ax
    mov fs, ax
    mov gs, ax

    mov ebp, esp
    and esp, 0xFFFFFFF0
    call %2
    mov esp, ebp

    popad
    iretd
%endmacro

IRQ_STUB 0, pit_irq_handler
IRQ_STUB 1, keyboard_irq_handler
