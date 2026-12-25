#include "pit.h"
#include "../../arch/x86/io.h"
#include "../../arch/x86/pic.h"

#define PIT_INPUT_HZ 1193182u
#define PIT_TICK_HZ 100u
#define PIT_CHANNEL_0 0x40
#define PIT_COMMAND 0x43

static volatile u32 tick_count;

void pit_initialize(void)
{
    u16 divisor = (u16)(PIT_INPUT_HZ / PIT_TICK_HZ);

    tick_count = 0;
    outb(PIT_COMMAND, 0x36);
    outb(PIT_CHANNEL_0, (u8)(divisor & 0xFF));
    outb(PIT_CHANNEL_0, (u8)(divisor >> 8));
}

void pit_irq_handler(void)
{
    tick_count++;
    pic_send_eoi(0);
}

u32 pit_get_ticks(void)
{
    return tick_count;
}
