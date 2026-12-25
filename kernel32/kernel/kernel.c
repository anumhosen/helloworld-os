#include "../arch/x86/idt.h"
#include "../arch/x86/pic.h"
#include "../drivers/keyboard/keyboard.h"
#include "../drivers/screen/vga.h"
#include "../drivers/terminal/terminal.h"
#include "../drivers/timer/pit.h"
#include "../include/boot_info.h"

static void print_e820_map(const boot_info_t *boot_info)
{
    u32 count = boot_info->e820_count;
    u32 index;
    u64 usable_bytes = 0;

    vga_write("\nE820 memory map:\n");
    if ((boot_info->e820_status & E820_STATUS_AVAILABLE) == 0) {
        vga_write("Unavailable\n");
        if ((boot_info->e820_status & E820_STATUS_FAILED) != 0) {
            vga_write("Warning: BIOS E820 query failed.\n");
        }
        return;
    }

    if (count > E820_MAX_ENTRIES) {
        count = E820_MAX_ENTRIES;
    }

    vga_write("Entries: 0x");
    vga_write_hex(count);
    vga_write("\n");

    for (index = 0; index < count; index++) {
        const e820_entry_t *entry = &boot_info->e820_entries[index];

        vga_write("Type: 0x");
        vga_write_hex(entry->type);
        vga_write(" Base: 0x");
        vga_write_hex64(entry->base);
        vga_write(" Len: 0x");
        vga_write_hex64(entry->length);
        vga_write("\n");

        if (entry->type == 1) {
            usable_bytes += entry->length;
        }
    }

    vga_write("Usable bytes: 0x");
    vga_write_hex64(usable_bytes);
    vga_write("\n");

    if ((boot_info->e820_status & E820_STATUS_TRUNCATED) != 0) {
        vga_write("Warning: map reached the entry limit.\n");
    }
    if ((boot_info->e820_status & E820_STATUS_FAILED) != 0) {
        vga_write("Warning: BIOS E820 query ended early.\n");
    }
}

void kernel_main(const boot_info_t *boot_info)
{
    vga_initialize();
    idt_initialize();
    pic_initialize();
    pit_initialize();
    keyboard_initialize();
    pic_unmask_irq(0);
    pic_unmask_irq(1);

    vga_write("BUILD & LEARN OS\n");
    vga_write("==============================\n");
    vga_write("Bootloader: OK\n");
    vga_write("Protected Mode: 32-bit\n");
    vga_write("Kernel: Running in C\n");
    vga_write("CPU Exceptions: IDT ready\n");
    vga_write("PIC: Remapped; IRQ0 and IRQ1 enabled\n");
    vga_write("PIT: 100 Hz\n");

    print_e820_map(boot_info);

    __asm__ volatile("sti" : : : "memory");
    terminal_run(boot_info);
}
