#ifndef KERNEL32_PIT_H
#define KERNEL32_PIT_H

#include "../../include/types.h"

void pit_initialize(void);
void pit_irq_handler(void);
u32 pit_get_ticks(void);

#endif
