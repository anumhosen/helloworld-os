#include "terminal.h"
#include "../keyboard/keyboard.h"
#include "../../drivers/screen/vga.h"
#include "../../kernel/shell.h"

#define TERMINAL_INPUT_CAPACITY 128

void terminal_run(const boot_info_t *boot_info)
{
    char input[TERMINAL_INPUT_CAPACITY];
    u32 length = 0;

    vga_write("\nKeyboard IRQ1 ready. Type help for commands.\n");
    vga_write("kernel32> ");

    for (;;) {
        char character;

        keyboard_wait_for_char(&character);
        if (character == '\n') {
            vga_write("\n");
            input[length] = '\0';
            shell_execute(input, boot_info);
            length = 0;
            vga_write("kernel32> ");
        } else if (character == '\b') {
            if (length > 0) {
                length--;
                input[length] = '\0';
                vga_put_char('\b');
            }
        } else if (character >= ' ' && character <= '~' &&
                   length < TERMINAL_INPUT_CAPACITY - 1) {
            input[length] = character;
            length++;
            input[length] = '\0';
            vga_put_char(character);
        }
    }
}
