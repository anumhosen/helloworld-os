# Terminal OS

A 16-bit BIOS-based command-line OS. The boot sector loads a small second-stage terminal from the disk image.

- `main.c` contains a freestanding C implementation of the terminal input and command behavior.
- `main.s` is generated from `main.c` by MinGW GCC in 16-bit mode.
- `explanation.md` walks through the C source and BIOS interactions.
- `boot.asm` and `kernel.asm` are the sources used to build the runnable image.

## Input and editing

- Type printable characters to enter a command.
- **Backspace** deletes the character before the cursor.
- **Left/Right** move the cursor within the command line.
- **Home/End** move to the beginning or end of the line.
- **Enter** runs the command.
- Command input supports insertion at the cursor and is limited to 60 characters.

## Commands

- `help` - list commands.
- `clear` - clear the screen.
- `echo <text>` - print the supplied text.
- `ver` - print the OS version.

Commands are lowercase. Unknown commands show a help hint.

## Build

```powershell
.\build.ps1
```

The script generates `main.s`, builds `boot.bin` and `kernel.bin`, then combines the boot sector and second stage into a raw disk image with the boot-sector signature. The current disk image is assembled from the NASM sources; `main.s` is not linked into the image.

## Run

```powershell
qemu-system-x86_64 -drive format=raw,file=terminal-os.img
```
