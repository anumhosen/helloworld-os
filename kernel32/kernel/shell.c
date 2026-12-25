#include "shell.h"
#include "../arch/x86/io.h"
#include "../drivers/screen/vga.h"
#include "../drivers/timer/pit.h"

static int strings_equal(const char *left, const char *right)
{
    while (*left != '\0' && *right != '\0') {
        if (*left != *right) {
            return 0;
        }
        left++;
        right++;
    }
    return *left == *right;
}

static int starts_with(const char *text, const char *prefix)
{
    while (*prefix != '\0') {
        if (*text != *prefix) {
            return 0;
        }
        text++;
        prefix++;
    }
    return 1;
}

static void print_memory_summary(const boot_info_t *boot_info)
{
    u32 count = boot_info->e820_count;
    u32 index;
    u64 usable_bytes = 0;

    if ((boot_info->e820_status & E820_STATUS_AVAILABLE) == 0) {
        vga_write("E820 memory map unavailable.\n");
        return;
    }

    if (count > E820_MAX_ENTRIES) {
        count = E820_MAX_ENTRIES;
    }

    for (index = 0; index < count; index++) {
        if (boot_info->e820_entries[index].type == 1) {
            usable_bytes += boot_info->e820_entries[index].length;
        }
    }

    vga_write("E820 entries: 0x");
    vga_write_hex(count);
    vga_write("\nUsable bytes: 0x");
    vga_write_hex64(usable_bytes);
    vga_write("\n");
}

static void reboot_system(void)
{
    u32 timeout = 1000000;

    vga_write("Rebooting...\n");
    __asm__ volatile("cli" : : : "memory");

    while ((inb(0x64) & 0x02) != 0 && timeout > 0) {
        timeout--;
    }

    if (timeout > 0) {
        outb(0x64, 0xFE);
        for (timeout = 0; timeout < 1000000; timeout++) {
            __asm__ volatile("pause");
        }
    }

    vga_write("Keyboard controller reset failed; kernel halted.\n");
    for (;;) {
        __asm__ volatile("hlt");
    }
}

void shell_execute(const char *command, const boot_info_t *boot_info)
{
    if (*command == '\0') {
        return;
    }

    if (strings_equal(command, "help")) {
        vga_write("Commands: help, clear, about, echo, uptime, mem, reboot\n");
    } else if (strings_equal(command, "clear")) {
        vga_clear();
    } else if (strings_equal(command, "about")) {
        vga_write("kernel32: a 32-bit protected-mode teaching OS.\n");
    } else if (starts_with(command, "echo ")) {
        vga_write(command + 5);
        vga_write("\n");
    } else if (strings_equal(command, "uptime")) {
        vga_write("PIT ticks (hex): 0x");
        vga_write_hex(pit_get_ticks());
        vga_write("\n");
    } else if (strings_equal(command, "mem")) {
        print_memory_summary(boot_info);
    } else if (strings_equal(command, "reboot")) {
        reboot_system();
    } else {
        vga_write("Unknown command. Type help.\n");
    }
}
