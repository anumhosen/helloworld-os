#ifndef KERNEL32_SHELL_H
#define KERNEL32_SHELL_H

#include "../include/boot_info.h"

void shell_execute(const char *command, const boot_info_t *boot_info);

#endif
