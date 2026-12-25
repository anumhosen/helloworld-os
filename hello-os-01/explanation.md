# Hello World OS: Detailed Assembly Explanation

This document explains all 60 lines of `main.asm`. The program is a 16-bit x86 boot sector that runs directly in real mode after the BIOS loads it into memory.

## 1. Source header and origin

1. `[BITS 16]`
   - Tells NASM to generate 16-bit instructions.
   - A PC starts booting in 16-bit real mode.
   - Real mode addresses instructions as 20-bit physical addresses and normally limits direct access to 1 MiB.

2. `[ORG 0x7C00]`
   - Informs NASM that the boot sector will be loaded at memory address `0x7C00`.
   - This offset is required for labels and memory references to resolve to the correct addresses.
   - The BIOS boot process normally copies the first 512-byte sector of a bootable disk to `0x7C00`.

## 2. Program entry point

3. `start:`
   - Defines the program entry label.
   - It does not create data or machine code by itself.
   - Execution begins here if the BIOS transfers control to `0x7C00`.

4. `    ; clear screen clrscr()`
   - A NASM comment.
   - Comments begin with `;` and do not become part of the generated boot image.

5. `    mov ah, 0x00`
   - Loads hexadecimal value `00` into the high byte of the `AX` register.
   - BIOS video service `INT 0x10`, function `AH = 0x00`, is the set-video-mode function.

6. `    mov al, 0x03`
   - Loads hexadecimal value `03` into the low byte of `AX`.
   - This selects 80-bytes-by-25-lines text mode.
   - The complete `AX` value is `0x0003`.

7. `    int 0x10`
   - Calls BIOS interrupt `0x10`.
   - The BIOS processes the video service request and clears or resets the display for mode 3.

## 3. Position the cursor for the first message

8. `    ; center msg row 12, col 34`
   - Documents the cursor position used for the first text string.

9. `    mov ah, 0x02`
   - Selects BIOS video function `0x02`.
   - This function moves the text cursor to a specified row and column.

10. `    mov bh, 0`
   - Sets `BH` to page number `0`.
   - Page 0 is the active text-display page.

11. `    mov dh, 12`
   - Sets `DH` to row `12`.
   - Text rows are numbered from `0` to `24`.

12. `    mov dl, 34`
   - Sets `DL` to column `34`.
   - Text columns are numbered from `0` to `79`.

13. `    int 0x10`
   - Calls the BIOS cursor-position service.
   - The cursor moves to row 12, column 34.

14. `    mov si, msg`
   - Copies the address of the `msg` label into `SI`.
   - `SI` is then used as a source pointer by `lodsb`.

15. `    call print_string`
   - Calls the `print_string` subroutine.
   - The CPU saves the address of the next instruction on the stack and jumps to `print_string`.

## 4. Position the cursor for the signature

16. `    ; row 14, col 28 for sign`
   - Documents the cursor position used for the signature.

17. `    mov ah, 0x02`
   - Selects the BIOS cursor-position function again.

18. `    mov bh, 0`
   - Uses display page 0.

19. `    mov dh, 14`
   - Moves the cursor to row 14.

20. `    mov dl, 31`
   - Moves the cursor to column 31.

21. `    int 0x10`
   - Tells the BIOS to move the cursor to row 14, column 31.

22. `    mov si, sign`
   - Copies the address of `sign` into `SI`.
   - This makes the signature string the next input to `print_string`.

23. `    call print_string`
   - Calls the printing subroutine for the signature.

## 5. Wait for keyboard input

24. `; wait for key press`
   - A comment describing the wait loop.

25. `.wait_key:`
   - Defines a local label associated with `start`.
   - NASM allows this `.wait_key` form to refer to the nearest previous label named `start`.

26. `    mov ah, 0x00`
   - Selects BIOS keyboard function `0x00`.
   - This function waits for a key and returns the key's ASCII value.

27. `    int 0x16`
   - Calls the BIOS keyboard interrupt.
   - Execution waits until a key is pressed.
   - The BIOS stores the returned ASCII character in `AL`.

28. `    cmp al, 'q'`
   - Compares the low byte of `AX` with lowercase ASCII `q`.
   - Internally, the CPU performs a comparison used by the following conditional jump.

29. `    je shutdown`
   - Jumps to `shutdown` if `AL` exactly equals `q`.
   - `JE` means “jump if equal.”

30. `    cmp al, 'Q'`
   - Compares `AL` with uppercase ASCII `Q`.

31. `    je shutdown`
   - Jumps to `shutdown` if the user pressed uppercase `Q`.

32. `    jmp .wait_key`
   - Loops back to the keyboard wait label for any other key.
   - This makes the OS remain active until `Q` or `q` is pressed.

## 6. Shutdown sequence

33. `shutdown:`
   - Defines the label for the shutdown routine.

34. `    cli`
   - Clears the interrupt-enable flag.
   - Maskable hardware interrupts will no longer be accepted.

35. `    hlt`
   - Stops processor execution until an interrupt or reset occurs.
   - Since maskable interrupts were disabled with `CLI`, normal wake-up interrupts are prevented.

36. `    jmp $`
   - `JMP $` jumps to the current address.
   - The dollar sign represents the address of the current instruction.
   - It creates an infinite loop if execution continues beyond `HLT`.

## 7. String-printing subroutine

37. `print_string:`
   - Defines the subroutine that prints a null-terminated string.

38. `    lodsb`
   - Loads the byte at `[DS:SI]` into `AL`.
   - It then increments `SI` because no direction override is active.
   - This enables the subroutine to process one character at a time.

39. `    or al, al`
   - Performs a bitwise OR of `AL` with itself.
   - The CPU sets flags based on the result.
   - If `AL` is `0`, the zero flag is set.

40. `    jz .done`
   - Jumps to `.done` when `AL` contains the null terminator `0`.
   - This stops printing the current string.

41. `    mov ah, 0x0E`
   - Selects BIOS video function `0x0E`.
   - This function writes a character in teletype mode.

42. `    int 0x10`
   - Calls the BIOS video interrupt.
   - The character in `AL` is written at the current cursor position.
   - Teletype output normally advances the cursor after the character.

43. `    jmp print_string`
   - Restarts the subroutine body.
   - `SI` already points to the next character.

44. `.done:`
   - Defines the local label reached after the final null byte.

45. `    ret`
   - Pops the saved return address from the stack.
   - Execution resumes after the matching `call print_string` instruction.

## 8. String data

46. `msg db "Hello, World!", 0`
   - `DB` declares bytes in memory.
   - The characters encode the text `Hello, World!`.
   - The final `0` is the null terminator detected by `OR AL, AL`.

47. `sign db "Booted with love ;)", 0`
   - Declares the signature text as bytes.
   - The final `0` terminates the signature for `print_string`.

## 9. Boot-sector padding and signature

48. `times 510 - ($ - $$) db 0`
   - NASM repeatedly emits zero bytes until the generated file reaches 510 bytes.
   - `$` is the current assembled address.
   - `$$` is the address of the beginning of the assembled section.
   - The expression `510 - ($ - $$)` calculates how many padding bytes are still required.

49. `dw 0xAA55`
   - Declares a 16-bit value in little-endian byte order.
   - Its encoded bytes are `55 AA`.
   - This is the final two bytes of the 512-byte boot sector.
   - The BIOS recognizes `0x55AA` as a valid boot-sector signature.

## 10. Complete 16-bit execution flow

1. The BIOS loads the 512-byte sector at memory address `0x7C00`.
2. The processor begins executing at the image's origin.
3. The program selects 80-by-25 text mode, clearing the screen.
4. It moves the cursor to row 12 and prints `Hello, World!`.
5. It moves the cursor to row 14 and prints `Booted with love ;)`.
6. It enters a loop that reads a keyboard character.
7. Pressing `q` or `Q` transfers control to the shutdown label.
8. The interrupt flag is cleared, the processor halts, and `JMP $` prevents normal continued execution.

## 11. Registers used in this program

- `AX`: `AH` holds BIOS function numbers and `AL` holds character or mode values.
- `BH`: Selects the BIOS video display page.
- `DH`: Selects the cursor row.
- `DL`: Selects the cursor column.
- `SI`: Points to the next character in the current string.
- `SP`: Is managed internally by `CALL` and `RET` for return addresses.
- `DS:SI`: Provides the source memory address used by `LODSB`.

## 12. Build and run commands

Build the bootable disk image:

```powershell
nasm -f bin main.asm -o helloworld.img
```

Run it with QEMU:

```powershell
qemu-system-x86_64 -drive format=raw,file=helloworld.img
```
