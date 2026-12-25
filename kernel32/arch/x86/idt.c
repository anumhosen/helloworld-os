#include "idt.h"
#include "../../drivers/screen/vga.h"

struct idt_entry {
    u16 offset_low;
    u16 selector;
    u8 reserved;
    u8 type_attributes;
    u16 offset_high;
} __attribute__((packed));

struct idt_pointer {
    u16 limit;
    u32 base;
} __attribute__((packed));

typedef void (*isr_function)(void);

static struct idt_entry idt[256];

extern void isr0(void);
extern void isr1(void);
extern void isr2(void);
extern void isr3(void);
extern void isr4(void);
extern void isr5(void);
extern void isr6(void);
extern void isr7(void);
extern void isr8(void);
extern void isr9(void);
extern void isr10(void);
extern void isr11(void);
extern void isr12(void);
extern void isr13(void);
extern void isr14(void);
extern void isr15(void);
extern void isr16(void);
extern void isr17(void);
extern void isr18(void);
extern void isr19(void);
extern void isr20(void);
extern void isr21(void);
extern void isr22(void);
extern void isr23(void);
extern void isr24(void);
extern void isr25(void);
extern void isr26(void);
extern void isr27(void);
extern void isr28(void);
extern void isr29(void);
extern void isr30(void);
extern void isr31(void);
extern void irq0_stub(void);
extern void irq1_stub(void);

static const isr_function exception_stubs[32] = {
    isr0,  isr1,  isr2,  isr3,  isr4,  isr5,  isr6,  isr7,
    isr8,  isr9,  isr10, isr11, isr12, isr13, isr14, isr15,
    isr16, isr17, isr18, isr19, isr20, isr21, isr22, isr23,
    isr24, isr25, isr26, isr27, isr28, isr29, isr30, isr31
};

static void set_gate(u32 vector, isr_function handler)
{
    u32 address = (u32)handler;

    idt[vector].offset_low = (u16)(address & 0xFFFF);
    idt[vector].selector = 0x08;
    idt[vector].reserved = 0;
    idt[vector].type_attributes = 0x8E;
    idt[vector].offset_high = (u16)(address >> 16);
}

void idt_initialize(void)
{
    struct idt_pointer pointer;
    u32 vector;

    for (vector = 0; vector < 32; vector++) {
        set_gate(vector, exception_stubs[vector]);
    }

    set_gate(32, irq0_stub);
    set_gate(33, irq1_stub);

    pointer.limit = (u16)(sizeof(idt) - 1);
    pointer.base = (u32)idt;
    __asm__ volatile("lidt %0" : : "m"(pointer));
}

void exception_handler(u32 vector, u32 error_code)
{
    vga_write("\n*** CPU EXCEPTION ***\nVector: 0x");
    vga_write_hex(vector);
    vga_write("\nError:  0x");
    vga_write_hex(error_code);
    vga_write("\nKernel halted.\n");

    for (;;) {
        __asm__ volatile("cli; hlt");
    }
}
