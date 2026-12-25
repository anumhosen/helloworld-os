# Keyboard OS

A 16-bit BIOS boot sector that displays a startup banner and then reports each key read from the BIOS keyboard service.

- `main.c` implements the same screen and key-reporting behavior in freestanding C.
- `main.s` is generated from `main.c` by MinGW GCC in 16-bit mode.
- `main.asm` is the boot-sector source used to make the runnable image.
- Printable characters appear as `> H`, one key per line.
- Non-printable keys appear as `> [scan 0xNN]`, where `NN` is the BIOS scan code.
- The screen scrolls as more keys are pressed.

The build produces `main.s` for inspection, but the current `keyboard-os.img` is assembled from `main.asm`; it is not linked from the C-generated assembly.

## Build

```powershell
.\build.ps1
```

## Run

```powershell
qemu-system-x86_64 -drive format=raw,file=keyboard-os.img
```

The OS continues reading keys until the QEMU window is closed.
