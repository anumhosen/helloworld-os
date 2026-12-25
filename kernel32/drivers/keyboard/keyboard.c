#include "keyboard.h"
#include "../../arch/x86/io.h"
#include "../../arch/x86/pic.h"
#include "../../include/types.h"

#define KEYBOARD_BUFFER_SIZE 128u
#define KEYBOARD_BUFFER_MASK (KEYBOARD_BUFFER_SIZE - 1u)

static const char keymap[128] = {
    [0x02] = '1', [0x03] = '2', [0x04] = '3', [0x05] = '4',
    [0x06] = '5', [0x07] = '6', [0x08] = '7', [0x09] = '8',
    [0x0A] = '9', [0x0B] = '0', [0x0C] = '-', [0x0D] = '=',
    [0x0F] = '\t',
    [0x10] = 'q', [0x11] = 'w', [0x12] = 'e', [0x13] = 'r',
    [0x14] = 't', [0x15] = 'y', [0x16] = 'u', [0x17] = 'i',
    [0x18] = 'o', [0x19] = 'p', [0x1A] = '[', [0x1B] = ']',
    [0x1C] = '\n',
    [0x1E] = 'a', [0x1F] = 's', [0x20] = 'd', [0x21] = 'f',
    [0x22] = 'g', [0x23] = 'h', [0x24] = 'j', [0x25] = 'k',
    [0x26] = 'l', [0x27] = ';', [0x28] = '\'', [0x29] = '`',
    [0x2B] = '\\',
    [0x2C] = 'z', [0x2D] = 'x', [0x2E] = 'c', [0x2F] = 'v',
    [0x30] = 'b', [0x31] = 'n', [0x32] = 'm', [0x33] = ',',
    [0x34] = '.', [0x35] = '/',
    [0x39] = ' '
};

static const char shifted_keymap[128] = {
    [0x02] = '!', [0x03] = '@', [0x04] = '#', [0x05] = '$',
    [0x06] = '%', [0x07] = '^', [0x08] = '&', [0x09] = '*',
    [0x0A] = '(', [0x0B] = ')', [0x0C] = '_', [0x0D] = '+',
    [0x10] = 'Q', [0x11] = 'W', [0x12] = 'E', [0x13] = 'R',
    [0x14] = 'T', [0x15] = 'Y', [0x16] = 'U', [0x17] = 'I',
    [0x18] = 'O', [0x19] = 'P', [0x1A] = '{', [0x1B] = '}',
    [0x1E] = 'A', [0x1F] = 'S', [0x20] = 'D', [0x21] = 'F',
    [0x22] = 'G', [0x23] = 'H', [0x24] = 'J', [0x25] = 'K',
    [0x26] = 'L', [0x27] = ':', [0x28] = '"', [0x29] = '~',
    [0x2B] = '|',
    [0x2C] = 'Z', [0x2D] = 'X', [0x2E] = 'C', [0x2F] = 'V',
    [0x30] = 'B', [0x31] = 'N', [0x32] = 'M', [0x33] = '<',
    [0x34] = '>', [0x35] = '?'
};

static volatile char keyboard_buffer[KEYBOARD_BUFFER_SIZE];
static volatile u32 read_index;
static volatile u32 write_index;
static u8 left_shift_down;
static u8 right_shift_down;
static u8 caps_lock_enabled;
static u8 caps_lock_down;
static u8 extended_scancode;

static void enqueue_character(char character)
{
    u32 next_index = (write_index + 1u) & KEYBOARD_BUFFER_MASK;

    if (next_index == read_index) {
        return;
    }

    keyboard_buffer[write_index] = character;
    write_index = next_index;
}

static void process_scancode(u8 scancode)
{
    u8 key;
    u8 released;
    char character;

    if (scancode == 0xE0) {
        extended_scancode = 1;
        return;
    }

    if (extended_scancode != 0) {
        extended_scancode = 0;
        return;
    }

    released = (u8)(scancode & 0x80);
    key = (u8)(scancode & 0x7F);

    if (key == 0x2A) {
        left_shift_down = (u8)!released;
        return;
    }
    if (key == 0x36) {
        right_shift_down = (u8)!released;
        return;
    }
    if (key == 0x3A) {
        if (released != 0) {
            caps_lock_down = 0;
        } else if (caps_lock_down == 0) {
            caps_lock_enabled = (u8)!caps_lock_enabled;
            caps_lock_down = 1;
        }
        return;
    }
    if (released != 0) {
        return;
    }

    if (key == 0x0E) {
        enqueue_character('\b');
        return;
    }

    character = keymap[key];
    if (character == '\0' || character == '\t') {
        return;
    }

    if (character >= 'a' && character <= 'z') {
        if ((left_shift_down != 0 || right_shift_down != 0) ^
            (caps_lock_enabled != 0)) {
            character = (char)(character - 'a' + 'A');
        }
    } else if (left_shift_down != 0 || right_shift_down != 0) {
        char shifted_character = shifted_keymap[key];

        if (shifted_character != '\0') {
            character = shifted_character;
        }
    }

    enqueue_character(character);
}

void keyboard_initialize(void)
{
    read_index = 0;
    write_index = 0;
    left_shift_down = 0;
    right_shift_down = 0;
    caps_lock_enabled = 0;
    caps_lock_down = 0;
    extended_scancode = 0;
}

void keyboard_irq_handler(void)
{
    process_scancode(inb(0x60));
    pic_send_eoi(1);
}

void keyboard_wait_for_char(char *character)
{
    for (;;) {
        __asm__ volatile("cli" : : : "memory");

        if (read_index != write_index) {
            *character = keyboard_buffer[read_index];
            read_index = (read_index + 1u) & KEYBOARD_BUFFER_MASK;
            __asm__ volatile("sti" : : : "memory");
            return;
        }

        __asm__ volatile("sti; hlt" : : : "memory");
    }
}
