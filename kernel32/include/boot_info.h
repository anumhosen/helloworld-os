#ifndef KERNEL32_BOOT_INFO_H
#define KERNEL32_BOOT_INFO_H

#include "types.h"

#define E820_MAX_ENTRIES 32

#define E820_STATUS_AVAILABLE 0x01
#define E820_STATUS_TRUNCATED 0x02
#define E820_STATUS_FAILED 0x04

typedef struct {
    u64 base;
    u64 length;
    u32 type;
    u32 attributes;
} e820_entry_t;

typedef struct {
    u32 e820_count;
    u32 e820_status;
    e820_entry_t e820_entries[E820_MAX_ENTRIES];
} boot_info_t;

#endif
