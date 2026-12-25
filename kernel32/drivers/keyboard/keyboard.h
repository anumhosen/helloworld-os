#ifndef KERNEL32_KEYBOARD_H
#define KERNEL32_KEYBOARD_H

void keyboard_initialize(void);
void keyboard_irq_handler(void);
void keyboard_wait_for_char(char *character);

#endif
