# Terminal OS C Source Explanation

This guide explains [`main.c`](./main.c), a freestanding C implementation of the Terminal OS input loop. It covers the BIOS calls, line editor, cursor handling, and command parser.

## Important build context

The build script invokes MinGW GCC with `-m16` to generate `main.s`. The C source is a readable C counterpart, but the runnable `terminal-os.img` is still built from [`boot.asm`](./boot.asm) and [`kernel.asm`](./kernel.asm); the generated `main.s` is not linked into that image. `os_main` assumes it is called after a boot environment has initialized the processor, stack, and C runtime state. A standalone C kernel would also need startup code, including initialization of zero-initialized static storage.

`-m16` makes GCC emit code using its 16-bit code mode and GCC's corresponding calling conventions. It does not by itself create a boot sector or a complete operating system image.

## Compiler mode and state

### Line 1 — `.code16gcc`

`__asm__(".code16gcc");` emits a GNU assembler directive at file scope. It tells the assembler to interpret the generated instructions in GCC's 16-bit code mode. The build also supplies `-m16` so the compiler generates compatible output.

### Line 3 — input limit

`#define MAX_LINE 60` defines a preprocessor constant. The editor accepts up to 60 printable characters per command. The limit leaves room for the `terminal> ` prompt and a trailing clearing space on an 80-column text screen.

### Lines 5–9 — terminal state

- `command_buffer` stores the current command plus its final null byte. Its size is `MAX_LINE + 1`.
- `line_length` counts characters in the command, not including the terminating null.
- `cursor_position` is the insertion point within the buffer: zero means before its first character, and `line_length` means after its last character.
- `input_row` and `input_column` record where the editable command begins on screen.
- These are `static` variables, so they are private to this C source file. In C, uninitialized static variables are defined to start at zero; a freestanding runtime must provide the appropriate memory initialization.

Blank lines in the source separate declarations and functions for readability.

## BIOS display helpers

### Lines 11–20 — `set_text_mode`

This helper asks the BIOS to select 80-column text mode:

- Lines 13–16 are the inline assembly block.
- `movb $0x03, %%al` places video mode 3 in `AL`.
- `movb $0x00, %%ah` selects BIOS video service 00h, “set video mode.”
- `int $0x10` invokes BIOS video services. Mode 3 also clears or resets the text display.
- The colons on lines 17–19 divide GCC's extended-assembly syntax into output operands, input operands, and clobbers. This block has no explicit input or output operands.
- The clobber list on line 19 tells GCC that the listed registers, condition codes, and memory state may change. `volatile` prevents the compiler from removing the BIOS operation as an unused computation.

In the assembly strings, `%%` emits a literal `%` for register names such as `%al`; `$` marks an immediate constant in GNU assembler syntax.

### Lines 22–33 — `set_cursor`

This helper positions the cursor at the requested zero-based row and column:

- `row` and `column` are 8-bit values.
- BIOS video function 02h is selected by placing `02h` in `AH`.
- `BH=0` selects display page 0.
- The inline-assembly inputs on line 31 use the `"m"` constraint, which asks GCC to supply each C value as a memory operand. `%0` is `row` and `%1` is `column`.
- The row is copied into `DH`, the column into `DL`, then `INT 10h` asks the BIOS to move the cursor.
- The clobbers tell GCC that the BIOS call can affect the relevant registers, condition flags, and memory.

### Lines 35–49 — `get_cursor`

This helper reads the current cursor position:

- `position` is a 16-bit temporary for the returned `DX` register.
- BIOS video function 03h is selected in `AH`; `BH=0` requests page 0.
- The `"=d"(position)` output constraint tells GCC that the BIOS returns the value in `DX`.
- The BIOS returns the row in `DH` and column in `DL`. Shifting `position` right by eight bits extracts `DH`; converting `position` to an 8-bit value extracts `DL`.
- The values are written through the `row` and `column` pointers supplied by the caller.

### Lines 51–60 — `print_char`

This helper prints one character with BIOS teletype output:

- Function 0Eh of BIOS video interrupt 10h prints the character held in `AL`.
- `BH=0` selects page 0.
- `"+a"(character)` is a read/write operand in the AX register family: the character is supplied in `AL`, and the compiler is told the register may be changed.
- The clobber list accounts for other registers, condition flags, and memory that may be affected by the BIOS call.

### Lines 62–68 — `print_string`

This loops through a normal null-terminated C string. `*text` reads the character at the current pointer. When it reaches `'\0'`, the loop ends; otherwise the character is sent to `print_char` and the pointer advances to the next byte. The cast to `unsigned char` ensures the character is treated as an 8-bit value.

### Lines 70–82 — `read_key`

This blocks until the BIOS keyboard service returns a key:

- BIOS keyboard interrupt 16h, function 00h, waits for a key event.
- The BIOS returns the ASCII value in `AL` and the keyboard scan code in `AH`.
- `"=a"(key)` captures the complete 16-bit AX result. The function returns it so the caller can separate those two bytes.
- The clobbers describe other registers and state that the interrupt may change.

## Editing the command line

### Lines 84–94 — `redraw_line`

After an insertion, deletion, or cursor move, this redraws the current command:

1. Restore the screen cursor to the start of the input area.
2. Print every character in `command_buffer` up to `line_length`.
3. Print a space after the text to erase a stale character left by a deletion.
4. Put the visible cursor back at `input_column + cursor_position`.

The line is kept within 60 characters so redrawing does not wrap across the screen.

### Lines 96–115 — `insert_character`

This inserts a printable character at the current cursor position:

- If the line already has `MAX_LINE` characters, it returns without changing the buffer.
- Otherwise, it starts at the end and shifts characters right until it reaches `cursor_position`. Shifting from right to left avoids overwriting characters that still need to move.
- The new character is stored at the insertion point.
- `line_length` and `cursor_position` advance, and a null terminator is written after the new final character.
- `redraw_line` refreshes the screen and places the cursor after the inserted character.

### Lines 117–135 — `delete_before_cursor`

This implements Backspace:

- At position zero there is no character before the cursor, so the function returns unchanged.
- Otherwise it moves the cursor position one place left.
- The loop copies each following character left by one slot, including the null terminator.
- It reduces `line_length`, explicitly terminates the shorter string, and redraws the line.

### Lines 137–140 — `print_newline`

This prints `"\r\n"`. Carriage return (`\r`) moves to the start of the line; line feed (`\n`) moves down one row. Using both gives predictable terminal-style newlines with BIOS teletype output.

## Command matching and execution

### Lines 142–149 — `strings_equal`

This compares two null-terminated strings character by character. It advances both pointers while their characters match and the left-hand string has not ended. The final return is true only if both strings end at the same position, so `ver` matches `ver` but not `version`.

### Lines 151–158 — `starts_with`

This checks whether a string begins with a prefix. It advances while the prefix remains and the characters match; it returns true once the entire prefix has matched. The `echo ` prefix includes a space, so `echo text` is accepted but `echoes` is not.

### Lines 160–181 — `process_command`

This executes the command currently in `command_buffer`:

- An empty line does nothing.
- `help` prints the supported command list.
- `ver` prints `Terminal OS 0.1`.
- `clear` selects text mode again, clearing the display.
- A line starting with `echo ` prints the text after the five-character prefix.
- Anything else prints an unknown-command hint.

Command names are lowercase and comparisons are case-sensitive. Each output command adds a newline with `print_newline`.

## Main input loop

### Lines 183–192 — startup

`os_main` is the C program's entry routine. It initializes text mode and prints the banner and initial help hint using adjacent C string literals. The compiler concatenates adjacent string literals into one string; each `\r\n` creates a BIOS-friendly line break.

### Lines 194–203 — prompt setup

The outer infinite loop starts a fresh command:

- Local `key`, `ascii`, and `scan_code` variables hold the BIOS key result and its two components.
- The line length and cursor position are reset, and the first buffer byte is set to the null terminator.
- The prompt is printed.
- `get_cursor` records the row and column immediately after the prompt so editing can redraw only the command portion.

### Lines 205–216 — reading Enter

The inner infinite loop reads keys until Enter submits the command:

- `read_key` returns scan code in the high byte and ASCII in the low byte.
- Enter is ASCII `0x0D`.
- Before submitting, the screen cursor is moved to the end of the command, even if it had been moved into the middle for editing.
- A newline is printed, the buffer is null-terminated, and `process_command` runs.
- `break` exits the inner loop; the outer loop then prints a new prompt.

### Lines 218–221 — Backspace

ASCII `0x08` is Backspace. The code calls `delete_before_cursor` and uses `continue` to immediately wait for another key instead of treating Backspace as printable text.

### Lines 223–238 — extended cursor keys

BIOS reports many non-character keys with ASCII zero and a scan code in the high byte. This branch handles:

- `0x4B`: Left arrow, if the cursor is not already at the beginning.
- `0x4D`: Right arrow, if the cursor is not already at the end.
- `0x47`: Home, move to the beginning.
- `0x4F`: End, move to the end.

Each successful move redraws the line so the visible cursor follows the logical insertion point. Other extended keys are ignored.

### Lines 240–242 — printable input

Only ASCII values from `0x20` through `0x7E` are inserted. These are printable basic ASCII characters. Control keys and non-ASCII values are ignored by this editor.

### Lines 243–245 — loop endings

The first closing brace ends the key-reading loop; the next ends the prompt loop; the final brace ends `os_main`. The loops are intentionally infinite, so normal operation continues to accept commands indefinitely.

## Overall flow

1. Select BIOS text mode and display the banner.
2. Print `terminal> ` and remember the input area's screen coordinates.
3. Read keys, updating the command buffer and cursor as needed.
4. On Enter, move to the end of the line, execute the command, and show a fresh prompt.

The runnable image currently uses the equivalent assembly implementation in `kernel.asm`; this C file is compiled to `main.s` for learning and inspection, not linked into `terminal-os.img`.
