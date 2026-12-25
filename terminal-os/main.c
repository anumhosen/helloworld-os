__asm__(".code16gcc");

#define MAX_LINE 60

static char command_buffer[MAX_LINE + 1];
static unsigned char line_length;
static unsigned char cursor_position;
static unsigned char input_row;
static unsigned char input_column;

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

static void set_cursor(unsigned char row, unsigned char column)
{
    __asm__ volatile(
        "movb $0x02, %%ah\n"
        "movb $0x00, %%bh\n"
        "movb %0, %%dh\n"
        "movb %1, %%dl\n"
        "int $0x10"
        :
        : "m"(row), "m"(column)
        : "ax", "bx", "dx", "si", "di", "cc", "memory");
}

static void get_cursor(unsigned char *row, unsigned char *column)
{
    unsigned short position;

    __asm__ volatile(
        "movb $0x03, %%ah\n"
        "movb $0x00, %%bh\n"
        "int $0x10"
        : "=d"(position)
        :
        : "ax", "bx", "cx", "si", "di", "cc", "memory");

    *row = (unsigned char)(position >> 8);
    *column = (unsigned char)position;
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

static void redraw_line(void)
{
    unsigned char index;

    set_cursor(input_row, input_column);
    for (index = 0; index < line_length; index++) {
        print_char((unsigned char)command_buffer[index]);
    }
    print_char(' ');
    set_cursor(input_row, (unsigned char)(input_column + cursor_position));
}

static void insert_character(unsigned char character)
{
    unsigned char index;

    if (line_length >= MAX_LINE) {
        return;
    }

    index = line_length;
    while (index > cursor_position) {
        command_buffer[index] = command_buffer[index - 1];
        index--;
    }

    command_buffer[cursor_position] = (char)character;
    line_length++;
    cursor_position++;
    command_buffer[line_length] = '\0';
    redraw_line();
}

static void delete_before_cursor(void)
{
    unsigned char index;

    if (cursor_position == 0) {
        return;
    }

    cursor_position--;
    index = cursor_position;
    while (index < line_length) {
        command_buffer[index] = command_buffer[index + 1];
        index++;
    }

    line_length--;
    command_buffer[line_length] = '\0';
    redraw_line();
}

static void print_newline(void)
{
    print_string("\r\n");
}

static int strings_equal(const char *left, const char *right)
{
    while (*left != '\0' && *left == *right) {
        left++;
        right++;
    }
    return *left == *right;
}

static int starts_with(const char *text, const char *prefix)
{
    while (*prefix != '\0' && *text == *prefix) {
        text++;
        prefix++;
    }
    return *prefix == '\0';
}

static void process_command(void)
{
    if (line_length == 0) {
        return;
    }

    if (strings_equal(command_buffer, "help")) {
        print_string("Commands: help, clear, echo <text>, ver");
        print_newline();
    } else if (strings_equal(command_buffer, "ver")) {
        print_string("Terminal OS 0.1");
        print_newline();
    } else if (strings_equal(command_buffer, "clear")) {
        set_text_mode();
    } else if (starts_with(command_buffer, "echo ")) {
        print_string(command_buffer + 5);
        print_newline();
    } else {
        print_string("Unknown command. Type help.");
        print_newline();
    }
}

void os_main(void)
{
    set_text_mode();
    print_string(
        "============================\r\n"
        "        TERMINAL OS\r\n"
        "============================\r\n"
        "\r\n"
        "Type help for available commands.\r\n"
        "\r\n");

    for (;;) {
        unsigned short key;
        unsigned char ascii;
        unsigned char scan_code;

        line_length = 0;
        cursor_position = 0;
        command_buffer[0] = '\0';
        print_string("terminal> ");
        get_cursor(&input_row, &input_column);

        for (;;) {
            key = read_key();
            ascii = (unsigned char)key;
            scan_code = (unsigned char)(key >> 8);

            if (ascii == 0x0D) {
                set_cursor(input_row, (unsigned char)(input_column + line_length));
                print_newline();
                command_buffer[line_length] = '\0';
                process_command();
                break;
            }

            if (ascii == 0x08) {
                delete_before_cursor();
                continue;
            }

            if (ascii == 0) {
                if (scan_code == 0x4B && cursor_position > 0) {
                    cursor_position--;
                    redraw_line();
                } else if (scan_code == 0x4D && cursor_position < line_length) {
                    cursor_position++;
                    redraw_line();
                } else if (scan_code == 0x47) {
                    cursor_position = 0;
                    redraw_line();
                } else if (scan_code == 0x4F) {
                    cursor_position = line_length;
                    redraw_line();
                }
                continue;
            }

            if (ascii >= 0x20 && ascii < 0x7F) {
                insert_character(ascii);
            }
        }
    }
}
