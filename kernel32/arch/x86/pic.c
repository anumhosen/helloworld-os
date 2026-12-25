#include "pic.h"
#include "io.h"

#define PIC_MASTER_COMMAND 0x20
#define PIC_MASTER_DATA 0x21
#define PIC_SLAVE_COMMAND 0xA0
#define PIC_SLAVE_DATA 0xA1

void pic_initialize(void)
{
    outb(PIC_MASTER_COMMAND, 0x11);
    io_wait();
    outb(PIC_SLAVE_COMMAND, 0x11);
    io_wait();

    outb(PIC_MASTER_DATA, 0x20);
    io_wait();
    outb(PIC_SLAVE_DATA, 0x28);
    io_wait();

    outb(PIC_MASTER_DATA, 0x04);
    io_wait();
    outb(PIC_SLAVE_DATA, 0x02);
    io_wait();

    outb(PIC_MASTER_DATA, 0x01);
    io_wait();
    outb(PIC_SLAVE_DATA, 0x01);
    io_wait();

    outb(PIC_MASTER_DATA, 0xFF);
    outb(PIC_SLAVE_DATA, 0xFF);
}

void pic_unmask_irq(u8 irq)
{
    u16 data_port;
    u8 mask;

    if (irq >= 16) {
        return;
    }

    if (irq < 8) {
        data_port = PIC_MASTER_DATA;
        mask = inb(data_port);
        mask = (u8)(mask & (u8)~(1u << irq));
        outb(data_port, mask);
        return;
    }

    mask = inb(PIC_SLAVE_DATA);
    mask = (u8)(mask & (u8)~(1u << (irq - 8)));
    outb(PIC_SLAVE_DATA, mask);

    mask = inb(PIC_MASTER_DATA);
    mask = (u8)(mask & (u8)~(1u << 2));
    outb(PIC_MASTER_DATA, mask);
}

void pic_send_eoi(u8 irq)
{
    if (irq >= 8) {
        outb(PIC_SLAVE_COMMAND, 0x20);
    }
    outb(PIC_MASTER_COMMAND, 0x20);
}
