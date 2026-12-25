#include "vga.h"
#include "../../arch/x86/io.h"

#define VGA_WIDTH 80
#define VGA_HEIGHT 25
#define VGA_COLOR 0x0F

static volatile u16 *const video_memory = (volatile u16 *)0xB8000;
static u32 cursor_row;
static u32 cursor_column;

static u16 make_cell(char character)
{
    return (u16)((VGA_COLOR << 8) | (u8)character);
}

static void scroll_if_needed(void)
{
    u32 row;
    u32 column;

    if (cursor_row < VGA_HEIGHT) {
        return;
    }

    for (row = 1; row < VGA_HEIGHT; row++) {
        for (column = 0; column < VGA_WIDTH; column++) {
            video_memory[(row - 1) * VGA_WIDTH + column] =
                video_memory[row * VGA_WIDTH + column];
        }
    }

    for (column = 0; column < VGA_WIDTH; column++) {
        video_memory[(VGA_HEIGHT - 1) * VGA_WIDTH + column] = make_cell(' ');
    }
    cursor_row = VGA_HEIGHT - 1;
}

static void vga_put_char_internal(char character)
{
    if (character == '\r') {
        cursor_column = 0;
    } else if (character == '\n') {
        cursor_column = 0;
        cursor_row++;
    } else if (character == '\b') {
        int moved = 0;

        if (cursor_column > 0) {
            cursor_column--;
            moved = 1;
        } else if (cursor_row > 0) {
            cursor_row--;
            cursor_column = VGA_WIDTH - 1;
            moved = 1;
        }
        if (moved != 0) {
            video_memory[cursor_row * VGA_WIDTH + cursor_column] =
                make_cell(' ');
        }
    } else {
        video_memory[cursor_row * VGA_WIDTH + cursor_column] =
            make_cell(character);
        cursor_column++;
        if (cursor_column == VGA_WIDTH) {
            cursor_column = 0;
            cursor_row++;
        }
    }

    scroll_if_needed();
}

static void vga_update_cursor(void)
{
    u16 position = (u16)(cursor_row * VGA_WIDTH + cursor_column);

    outb(0x3D4, 0x0F);
    outb(0x3D5, (u8)(position & 0xFF));
    outb(0x3D4, 0x0E);
    outb(0x3D5, (u8)(position >> 8));
}

void vga_initialize(void)
{
    cursor_row = 0;
    cursor_column = 0;
    vga_clear();
}

void vga_clear(void)
{
    u32 index;
    const u32 cell_count = VGA_WIDTH * VGA_HEIGHT;

    for (index = 0; index < cell_count; index++) {
        video_memory[index] = make_cell(' ');
    }
    cursor_row = 0;
    cursor_column = 0;
    vga_update_cursor();
}

void vga_put_char(char character)
{
    vga_put_char_internal(character);
    vga_update_cursor();
}

void vga_write(const char *text)
{
    while (*text != '\0') {
        vga_put_char_internal(*text);
        text++;
    }
    vga_update_cursor();
}

void vga_write_hex(u32 value)
{
    static const char digits[] = "0123456789ABCDEF";
    int shift;

    for (shift = 28; shift >= 0; shift -= 4) {
        vga_put_char_internal(digits[(value >> shift) & 0x0F]);
    }
    vga_update_cursor();
}

void vga_write_hex64(u64 value)
{
    vga_write_hex((u32)(value >> 32));
    vga_write_hex((u32)value);
}
