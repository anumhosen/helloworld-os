#ifndef KERNEL32_PIC_H
#define KERNEL32_PIC_H

#include "../../include/types.h"

void pic_initialize(void);
void pic_unmask_irq(u8 irq);
void pic_send_eoi(u8 irq);

#endif
