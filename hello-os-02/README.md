# Hello World OS - C Version

This project is a C implementation of the Hello World boot sector in `hello-os-02`.

## Files

- `main.c` - freestanding C source using BIOS inline assembly.
- `main.s` - assembly generated from `main.c` by MinGW GCC in 16-bit mode.
- `main.asm` - NASM 16-bit boot sector that provides the same display and keyboard behavior.
- `helloworld.img` - 512-byte bootable disk image.
- `build.ps1` - builds the assembly output and image.

The C-to-assembly step produces `main.s` for inspection. The bootable image is assembled from `main.asm`; it is not linked from `main.s`.

## Build

```powershell
.\build.ps1
```

## Run

```powershell
qemu-system-x86_64 -drive format=raw,file=helloworld.img
```

Press `Q` or `q` to enter the shutdown loop.
