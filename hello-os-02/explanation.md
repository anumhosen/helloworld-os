# Hello OS 02: C Source Explanation

This guide walks through every line of `main.c`, including blank lines. The file implements BIOS text output and keyboard input in C, with small inline assembly blocks for BIOS calls.

## Important build context

The project build uses MinGW GCC with `-m16` to generate `main.s` from this C file. The generated assembly is useful for learning and inspection. The current `helloworld.img` is assembled from `main.asm`, which is a separate 16-bit boot-sector implementation of the same visible behavior; `main.s` is not linked into that image. `os_main` also expects a boot environment that has initialized the processor state and stack before calling it.

In GCC inline assembly, `%` introduces a substitution such as `%0`; writing `%%` means “emit a literal register percent sign.” The `$` before a number in the assembly strings denotes an immediate constant in GNU assembler syntax.

## Line-by-line walkthrough

### Compiler mode

**Line 1 — `__asm__(".code16gcc");`**

- This is a GCC file-scope inline-assembly directive, rather than a C function call.
- It asks GNU assembler to interpret subsequent machine instructions in 16-bit code mode using GCC's 16-bit calling-convention conventions.
- The project also passes GCC's `-m16` option, which causes the compiler to emit this mode for its generated assembly.
- This directive does not set up a boot sector, select a BIOS entry point, or make the output image bootable by itself.

**Line 2 — blank**

- Separates the compiler-mode directive from the first function.

### Clearing the display

**Line 3 — `static void bios_clear_screen(void)`**

- Declares and defines a function named `bios_clear_screen`.
- `static` gives it internal linkage: it is intended for use in this translation unit only.
- `void` before the function name means it returns no value; `(void)` means it takes no C arguments.

**Line 4 — `{`**

- Begins the function body.

**Line 5 — `__asm__ volatile(`**

- Starts an inline assembly block.
- `volatile` tells the compiler that the block has an effect that must not be discarded just because C code does not use a result from it.

**Line 6 — `"movb $0x03, %%al\n"`**

- Emits an 8-bit move instruction.
- It puts value `0x03` into `AL`, the low byte of the `AX` register.
- For BIOS video service `INT 10h`, mode-setting function `AH=0`, video mode `AL=3` selects the standard 80-column by 25-row text mode.
- `\n` separates this instruction from the next instruction in the assembly text.

**Line 7 — `"movb $0x00, %%ah\n"`**

- Puts zero in `AH`, the high byte of `AX`.
- Together with line 6, this prepares `AX=0x0003`: BIOS video interrupt `10h`, function `00h`, mode 3.

**Line 8 — `"int $0x10"`**

- Emits the x86 software interrupt instruction for BIOS video services.
- With the register values above, the BIOS switches to text mode 3, which also clears or resets the visible text screen.

**Line 9 — `:`**

- Starts the output-operand section of GCC's extended inline-assembly syntax.
- There are no output operands in this block.

**Line 10 — `:`**

- Starts the input-operand section.
- There are no C values passed as explicit inputs to this assembly block.

**Line 11 — `:`**

- Starts the clobber section, which lists machine state the compiler must treat as changed.

**Line 12 — `"ax", "memory");`**

- `"ax"` tells GCC that the assembly changes the `AX` register.
- `"memory"` is a compiler memory barrier: it prevents the compiler from freely moving memory operations across this block.
- The closing parenthesis and semicolon finish the inline assembly statement.

**Line 13 — `}`**

- Ends `bios_clear_screen`.

**Line 14 — blank**

- Separates the display-reset helper from the cursor helper.

### Moving the text cursor

**Line 15 — `static void bios_set_cursor(unsigned char row, unsigned char column)`**

- Defines a private function that positions the BIOS text cursor.
- Its arguments are the desired row and column; each is an 8-bit unsigned value.
- BIOS cursor coordinates are zero-based, so row 12 and column 34 are the thirteenth row and thirty-fifth column.

**Line 16 — `{`**

- Begins the function body.

**Line 17 — `__asm__ volatile(`**

- Starts the inline assembly block for BIOS cursor positioning.
- `volatile` preserves the hardware-visible action.

**Line 18 — `"movb $0x02, %%ah\n"`**

- Selects BIOS video function `02h`, which sets the cursor position.

**Line 19 — `"movb $0x00, %%bh\n"`**

- Sets `BH` to display page 0.
- `BH` is the BIOS video function's page-number argument.

**Line 20 — `"movb %0, %%dh\n"`**

- Copies the first inline-assembly input operand into `DH`.
- Here `%0` corresponds to `row`, supplied by the first input constraint on line 24.
- `DH` is the row argument for BIOS cursor-position function `02h`.

**Line 21 — `"movb %1, %%dl\n"`**

- Copies the second input operand into `DL`.
- `%1` corresponds to `column`, supplied by the second input constraint on line 24.
- `DL` is the column argument for the BIOS service.

**Line 22 — `"int $0x10"`**

- Invokes the BIOS video interrupt with `AH=02h`, `BH=0`, `DH=row`, and `DL=column`.
- The BIOS moves the active text cursor to those coordinates.

**Line 23 — `:`**

- Begins the output-operand section.
- No outputs are returned through C operands.

**Line 24 — `: "m"(row), "m"(column)`**

- Begins the input-operand section.
- `"m"` asks GCC to provide each value as a memory operand.
- Thus `%0` refers to `row` and `%1` refers to `column`; the `movb` instructions read those values from memory.

**Line 25 — `: "ax", "bx", "dx", "memory");`**

- Declares `AX`, `BX`, and `DX` as clobbered because the block sets or uses their BIOS argument bytes and the interrupt may change their contents.
- `"memory"` prevents compiler memory operations from being reordered across the BIOS call.
- The parenthesis and semicolon end the inline-assembly statement.

**Line 26 — `}`**

- Ends `bios_set_cursor`.

**Line 27 — blank**

- Separates cursor positioning from character output.

### Printing one character

**Line 28 — `static void print_char(char character)`**

- Defines a private helper that prints one character.
- The character is passed in the C parameter `character`.

**Line 29 — `{`**

- Begins the function body.

**Line 30 — `__asm__ volatile(`**

- Starts the BIOS teletype-output inline assembly block.

**Line 31 — `"movb $0x0e, %%ah\n"`**

- Selects BIOS video function `0Eh`, teletype output.
- The character to print is expected in `AL`.

**Line 32 — `"int $0x10"`**

- Calls BIOS video services.
- The BIOS displays the character in `AL` at the current cursor position and normally advances the cursor.

**Line 33 — `:`**

- Begins the output-operand section.
- No output values are declared in this assembly block.

**Line 34 — `: "a"(character)`**

- Begins the input-operand section.
- The `"a"` constraint puts `character` in the `AX` register family; its low byte, `AL`, is the character argument required by BIOS function `0Eh`.

**Line 35 — `: "memory");`**

- Declares a memory clobber so the compiler does not move memory operations across the BIOS output.
- The block writes `AH` as well as reading the character in `AL`. For fully correct compiler bookkeeping when optimizing or inlining this function, the register constraint should also represent that `AX` is changed; as written, the clobber list only names memory.

**Line 36 — `}`**

- Ends `print_char`.

**Line 37 — blank**

- Separates single-character output from string output.

### Printing a null-terminated string

**Line 38 — `static void print_string(const char *text)`**

- Defines a private function that prints a C string.
- `const char *` means `text` points to characters that this function promises not to modify.
- A standard C string ends with a zero byte, written as `'\0'`.

**Line 39 — `{`**

- Begins the function body.

**Line 40 — `while (*text != '\0') {`**

- Dereferences `text` to inspect the character it currently points to.
- Repeats the loop while that character is not the null terminator.
- When the terminator is reached, the loop ends without trying to print it.

**Line 41 — `print_char(*text);`**

- Passes the current character to `print_char`.
- The helper asks the BIOS to display that character.

**Line 42 — `text++;`**

- Advances the pointer by one character.
- On the next loop iteration, the function examines the following byte in the string.

**Line 43 — `}`**

- Ends the `while` loop body.

**Line 44 — `}`**

- Ends `print_string`.

**Line 45 — blank**

- Separates the reusable helper functions from the top-level OS routine.

### Main OS behavior

**Line 46 — `void os_main(void)`**

- Defines the routine that performs the program's main behavior.
- It is named `os_main`, not the hosted C runtime's `main`, because this is freestanding OS-style code.
- The current boot sector does not call this function; the current image is built from `main.asm`.

**Line 47 — `{`**

- Begins the `os_main` function body.

**Line 48 — `char key;`**

- Reserves a local one-byte C variable for the ASCII key returned by the BIOS keyboard service.

**Line 49 — blank**

- Separates local declarations from the actions performed by the function.

**Line 50 — `bios_clear_screen();`**

- Selects BIOS text mode 3 through the helper, clearing/resetting the display before printing.

**Line 51 — `bios_set_cursor(12, 34);`**

- Positions the cursor at row 12, column 34 before printing the greeting.

**Line 52 — `print_string("Hello, World!");`**

- Passes a string literal to `print_string`.
- The compiler stores the string bytes, including a terminating zero, in the program's data area.
- The helper sends each visible character to BIOS teletype output.

**Line 53 — `bios_set_cursor(14, 31);`**

- Positions the cursor at row 14, column 31 for the signature.

**Line 54 — `print_string("Booted with love ;)");`**

- Prints the second null-terminated string using the same character-by-character helper.

**Line 55 — blank**

- Separates initial screen output from the keyboard loop.

**Line 56 — `while (1) {`**

- Starts an infinite loop because the integer constant `1` is always true.
- The loop keeps waiting for keyboard input after both strings have been printed.

**Line 57 — `__asm__ volatile(`**

- Starts an inline BIOS keyboard-read operation.
- It is `volatile` because reading a key is an observable hardware interaction.

**Line 58 — `"movb $0x00, %%ah\n"`**

- Selects BIOS keyboard function `00h` for interrupt `16h`.
- This function waits until a key is available.

**Line 59 — `"int $0x16"`**

- Invokes the BIOS keyboard interrupt.
- Function `00h` returns the pressed key's ASCII code in `AL` and its scan code in `AH`.

**Line 60 — `: "=a"(key)`**

- Declares an output operand for the assembly block.
- The `"=a"` constraint tells GCC that the result is written into the `AX` register family; the `AL` byte is stored in `key`.
- `=` means the operand is output-only, not an input value.

**Line 61 — `:`**

- Separates output operands from input operands.
- The keyboard read has no explicit C input operands.

**Line 62 — `: "memory");`**

- Declares a memory clobber to prevent compiler memory operations from being reordered across the BIOS call.
- Ends the extended inline-assembly statement.

**Line 63 — blank**

- Separates the keyboard read from the test of the returned key.

**Line 64 — `if (key == 'q' || key == 'Q') {`**

- Compares the returned ASCII character with lowercase `q` and uppercase `Q`.
- `||` means logical OR: the condition is true if either comparison matches.
- If another key was pressed, execution reaches the end of the loop body and waits for another key.

**Line 65 — `__asm__ volatile("cli");`**

- Emits the x86 `CLI` instruction, which clears the interrupt-enable flag.
- Maskable hardware interrupts are disabled before halting.

**Line 66 — `__asm__ volatile("hlt");`**

- Emits the x86 `HLT` instruction.
- It stops instruction execution until an enabled interrupt, non-maskable interrupt, or reset event wakes the processor.
- With maskable interrupts disabled, ordinary hardware interrupts will not resume execution.

**Line 67 — `__asm__ volatile("jmp .");`**

- Emits a jump to the current instruction address.
- If execution continues after `HLT`, this is an infinite loop that prevents the C function from falling through.
- `.` is interpreted by GNU assembler as the current location.

**Line 68 — `}`**

- Ends the `if` body.
- If `q` or `Q` was pressed, the CPU is expected to remain halted or in the fallback loop above.

**Line 69 — `}`**

- Ends the infinite keyboard loop.
- In normal operation this point is not reached, because `while (1)` continues indefinitely.

**Line 70 — `}`**

- Ends `os_main`.

**Line 71 — blank**

- Blank line after the final C statement.

**Line 72 — end-of-file newline**

- This is not an additional C statement. The file ends with a newline after line 71; some editors or line-counting tools count the position after that newline as line 72.

## Execution summary

1. `os_main` requests text mode, prints both strings at fixed screen coordinates, then repeatedly waits for a key.
2. The helper functions use BIOS interrupts directly: `INT 10h` for video and `INT 16h` for keyboard input.
3. Pressing either `q` or `Q` disables maskable interrupts and halts the processor.
4. GCC's generated `main.s` describes compiler output for this C file. The bootable `helloworld.img` in this project is still assembled from the separate `main.asm` boot sector.

## Build commands

Run the project build script to generate the GCC assembly and assemble the boot-sector image:

```powershell
.\build.ps1
```

The `main.s` output is generated from `main.c`; the `.img` output is assembled from `main.asm`.
