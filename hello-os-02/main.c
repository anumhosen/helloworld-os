__asm__(".code16gcc");

static void bios_clear_screen(void)
{
    __asm__ volatile(
        "movb $0x03, %%al\n"
        "movb $0x00, %%ah\n"
        "int $0x10"
        :
        :
        :
        "ax", "memory");
}

static void bios_set_cursor(unsigned char row, unsigned char column)
{
    __asm__ volatile(
        "movb $0x02, %%ah\n"
        "movb $0x00, %%bh\n"
        "movb %0, %%dh\n"
        "movb %1, %%dl\n"
        "int $0x10"
        :
        : "m"(row), "m"(column)
        : "ax", "bx", "dx", "memory");
}

static void print_char(char character)
{
    __asm__ volatile(
        "movb $0x0e, %%ah\n"
        "int $0x10"
        :
        : "a"(character)
        : "memory");
}

static void print_string(const char *text)
{
    while (*text != '\0') {
        print_char(*text);
        text++;
    }
}

void os_main(void)
{
    char key;

    bios_clear_screen();
    bios_set_cursor(12, 34);
    print_string("Hello, World!");
    bios_set_cursor(14, 31);
    print_string("Booted with love ;)");

    while (1) {
        __asm__ volatile(
            "movb $0x00, %%ah\n"
            "int $0x16"
            : "=a"(key)
            :
            : "memory");

        if (key == 'q' || key == 'Q') {
            __asm__ volatile("cli");
            __asm__ volatile("hlt");
            __asm__ volatile("jmp .");
        }
    }
}

