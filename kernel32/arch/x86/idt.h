#ifndef KERNEL32_IDT_H
#define KERNEL32_IDT_H

#include "../../include/types.h"

void idt_initialize(void);
void exception_handler(u32 vector, u32 error_code);

#endif
