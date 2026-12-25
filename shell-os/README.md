# Shell OS

A tiny 16-bit BIOS command shell. The boot sector loads the second-stage shell, which accepts commands through BIOS keyboard input.

## Commands

- `help` - list the available commands.
- `clear` - clear the text screen.
- `about` - show a short description of Shell OS.
- `reboot` - issue a reset through the PC keyboard controller.

The command line supports printable input, Backspace, Left/Right, Home/End, and insertion at the cursor. Input is limited to 60 characters; command names are lowercase.

## Build

```powershell
.\build.ps1
```

The script assembles the boot sector and kernel, then combines them into `shell-os.img`.

## Run

```powershell
qemu-system-x86_64 -drive format=raw,file=shell-os.img
```
