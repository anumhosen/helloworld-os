__asm__(".code16gcc");

static void set_text_mode(void)
{
    __asm__ volatile(
        "movb $0x03, %%al\n"
        "movb $0x00, %%ah\n"
        "int $0x10"
        :
        :
        : "ax", "bx", "cx", "dx", "si", "di", "cc", "memory");
}

static void print_char(unsigned char character)
{
    __asm__ volatile(
        "movb $0x0e, %%ah\n"
        "movb $0x00, %%bh\n"
        "int $0x10"
        : "+a"(character)
        :
        : "bx", "cx", "dx", "si", "di", "cc", "memory");
}

static void print_string(const char *text)
{
    while (*text != '\0') {
        print_char((unsigned char)*text);
        text++;
    }
}

static unsigned short read_key(void)
{
    unsigned short key;

    __asm__ volatile(
        "movb $0x00, %%ah\n"
        "int $0x16"
        : "=a"(key)
        :
        : "bx", "cx", "dx", "si", "di", "cc", "memory");

    return key;
}

static char hex_digit(unsigned char value)
{
    value &= 0x0F;
    if (value < 10) {
        return (char)('0' + value);
    }
    return (char)('A' + value - 10);
}

static void print_hex_byte(unsigned char value)
{
    print_char((unsigned char)hex_digit(value >> 4));
    print_char((unsigned char)hex_digit(value));
}

void os_main(void)
{
    set_text_mode();
    print_string(
        "============================\r\n"
        "        KEYBOARD OS\r\n"
        "============================\r\n"
        "\r\n"
        "OS initialized.\r\n"
        "Keyboard driver ready.\r\n"
        "\r\n"
        "Press any key:\r\n"
        "\r\n");

    for (;;) {
        unsigned short key = read_key();
        unsigned char ascii = (unsigned char)(key & 0x00FF);
        unsigned char scan_code = (unsigned char)(key >> 8);

        print_string("> ");
        if (ascii >= 0x20 && ascii < 0x7F) {
            print_char(ascii);
        } else {
            print_string("[scan 0x");
            print_hex_byte(scan_code);
            print_char(']');
        }
        print_string("\r\n");
    }
}
