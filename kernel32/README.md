# kernel32

A small BIOS-bootable 32-bit protected-mode teaching kernel. It keeps the earlier 16-bit OS projects intact.

## Features

- BIOS boot sector loads the flat kernel at physical address `0x8000`.
- NASM entry code enables A20, loads a flat GDT, switches to protected mode, sets the stack, clears BSS, and passes boot information to C.
- BIOS E820 memory map collection, bounded to 32 entries, with status flags for unavailable, failed, or truncated maps.
- VGA text output with scrolling, hardware cursor, backspace, hexadecimal output, and a memory-map summary.
- IDT exception handlers for vectors 0-31; exceptions display the vector and error code before halting.
- 8259 PIC remapped to vectors `0x20`-`0x2F`; IRQ0 and IRQ1 are enabled.
- PIT runs at 100 Hz and counts ticks.
- PS/2 keyboard IRQ1 driver reads Set 1 scan codes, handles Shift and Caps Lock, and queues characters in a bounded ring buffer.
- Interactive command line with character echo, Enter, and Backspace.
- Shell commands: `help`, `clear`, `about`, `echo <text>`, `uptime`, `mem`, and `reboot`.

This is a single-tasking kernel without a filesystem, dynamic memory allocator, user mode, or persistent storage.

## Build

Run from PowerShell:

```powershell
.\build.ps1
```

The script uses NASM, Clang, LLD, and `llvm-objcopy` from `C:\Program Files\mingw64\bin` to compile the C objects, link the 32-bit ELF kernel, make a flat kernel binary, and combine it with the boot sector. Clang targets `i386-unknown-none-elf`.

## Run

```powershell
qemu-system-x86_64 -drive format=raw,file=kernel32.img
```

At the prompt, try `help`, `about`, `echo hello`, `uptime`, `mem`, and `clear`. The `reboot` command restarts the emulated machine through the keyboard controller.
