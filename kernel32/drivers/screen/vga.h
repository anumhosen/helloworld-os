#ifndef KERNEL32_VGA_H
#define KERNEL32_VGA_H

#include "../../include/types.h"

void vga_initialize(void);
void vga_clear(void);
void vga_put_char(char character);
void vga_write(const char *text);
void vga_write_hex(u32 value);
void vga_write_hex64(u64 value);

#endif
