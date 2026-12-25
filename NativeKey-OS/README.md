# NativeKey OS

A 16-bit real-mode keyboard-driver demo. It replaces the BIOS keyboard interrupt vector with its own IRQ1 handler and does not call BIOS keyboard services.

## Driver behavior

- Hooks legacy IRQ1 at interrupt vector `09h`.
- Reads Set 1 scan codes directly from keyboard-controller port `60h`.
- Processes make/break codes, left/right Shift, Caps Lock, and `E0` extended keys.
- Translates ordinary keys to ASCII and places events in a 32-byte circular buffer.
- Uses the master PIC's existing legacy mapping and sends an EOI after each IRQ.
- Drops the newest event if the ring buffer is full and reports the overflow from the main loop.
- Displays non-character and extended keys as `[SCAN 0xNN]`.

The keyboard buffer has 31 usable entries because one slot distinguishes full from empty. Shift and Caps Lock affect letter case; modifier-only presses are consumed by the driver rather than echoed.

## Build

```powershell
.\build.ps1
```

The script assembles the boot sector and kernel, then combines them into `NativeKey-OS.img`.

## Run

```powershell
qemu-system-x86_64 -drive format=raw,file=NativeKey-OS.img
```
