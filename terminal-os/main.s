	.file	"main.c"
	.code16gcc
	.text
/APP
	.code16gcc
/NO_APP
	.def	_print_string;	.scl	3;	.type	32;	.endef
_print_string:
LFB4:
	.cfi_startproc
	pushl	%ebp
	.cfi_def_cfa_offset 8
	.cfi_offset 5, -8
	movl	%esp, %ebp
	.cfi_def_cfa_register 5
	pushl	%edi
	pushl	%esi
	pushl	%ebx
	pushl	%edx
	.cfi_offset 7, -12
	.cfi_offset 6, -16
	.cfi_offset 3, -20
	movl	%eax, -16(%ebp)
L2:
	movl	-16(%ebp), %eax
	movb	(%eax), %al
	testb	%al, %al
	je	L6
/APP
 # 53 "main.c" 1
	movb $0x0e, %ah
movb $0x00, %bh
int $0x10
 # 0 "" 2
/NO_APP
	incl	-16(%ebp)
	jmp	L2
L6:
	popl	%eax
	popl	%ebx
	.cfi_restore 3
	popl	%esi
	.cfi_restore 6
	popl	%edi
	.cfi_restore 7
	popl	%ebp
	.cfi_restore 5
	.cfi_def_cfa 4, 4
	ret
	.cfi_endproc
LFE4:
	.def	_strings_equal.constprop.0;	.scl	3;	.type	32;	.endef
_strings_equal.constprop.0:
LFB14:
	.cfi_startproc
	pushl	%ebp
	.cfi_def_cfa_offset 8
	.cfi_offset 5, -8
	movl	%esp, %ebp
	.cfi_def_cfa_register 5
	pushl	%ebx
	.cfi_offset 3, -12
	movl	%eax, %ebx
	xorl	%eax, %eax
L9:
	movb	_command_buffer(%eax), %dl
	movb	(%ebx,%eax), %cl
	testb	%dl, %dl
	je	L8
	incl	%eax
	cmpb	%cl, %dl
	je	L9
L8:
	xorl	%eax, %eax
	cmpb	%cl, %dl
	popl	%ebx
	.cfi_restore 3
	popl	%ebp
	.cfi_restore 5
	.cfi_def_cfa 4, 4
	sete	%al
	ret
	.cfi_endproc
LFE14:
	.def	_redraw_line;	.scl	3;	.type	32;	.endef
_redraw_line:
LFB6:
	.cfi_startproc
	pushl	%ebp
	.cfi_def_cfa_offset 8
	.cfi_offset 5, -8
	movl	%esp, %ebp
	.cfi_def_cfa_register 5
	pushl	%edi
	pushl	%esi
	pushl	%ebx
	subl	$8, %esp
	.cfi_offset 7, -12
	.cfi_offset 6, -16
	.cfi_offset 3, -20
	movb	_input_row, %al
	movb	%al, -14(%ebp)
	movb	_input_column, %al
	movb	%al, -13(%ebp)
/APP
 # 24 "main.c" 1
	movb $0x02, %ah
movb $0x00, %bh
movb -14(%ebp), %dh
movb -13(%ebp), %dl
int $0x10
 # 0 "" 2
/NO_APP
	movb	$0, -17(%ebp)
L16:
	movb	-17(%ebp), %al
	cmpb	_line_length, %al
	jnb	L19
	movzbl	-17(%ebp), %eax
	movb	_command_buffer(%eax), %al
/APP
 # 53 "main.c" 1
	movb $0x0e, %ah
movb $0x00, %bh
int $0x10
 # 0 "" 2
/NO_APP
	incb	-17(%ebp)
	jmp	L16
L19:
	movb	$32, %al
/APP
 # 53 "main.c" 1
	movb $0x0e, %ah
movb $0x00, %bh
int $0x10
 # 0 "" 2
/NO_APP
	movb	_input_row, %dl
	movb	_cursor_position, %al
	addb	_input_column, %al
	movb	%dl, -14(%ebp)
	movb	%al, -13(%ebp)
/APP
 # 24 "main.c" 1
	movb $0x02, %ah
movb $0x00, %bh
movb -14(%ebp), %dh
movb -13(%ebp), %dl
int $0x10
 # 0 "" 2
/NO_APP
	popl	%eax
	popl	%edx
	popl	%ebx
	.cfi_restore 3
	popl	%esi
	.cfi_restore 6
	popl	%edi
	.cfi_restore 7
	popl	%ebp
	.cfi_restore 5
	.cfi_def_cfa 4, 4
	ret
	.cfi_endproc
LFE6:
	.section .rdata,"dr"
LC0:
	.ascii "============================\15\12        TERMINAL OS\15\12============================\15\12\15\12Type help for available commands.\15\12\15\12\0"
LC1:
	.ascii "terminal> \0"
LC2:
	.ascii "\15\12\0"
LC3:
	.ascii "help\0"
LC4:
	.ascii "Commands: help, clear, echo <text>, ver\0"
LC5:
	.ascii "ver\0"
LC6:
	.ascii "Terminal OS 0.1\0"
LC7:
	.ascii "clear\0"
LC8:
	.ascii "echo \0"
LC9:
	.ascii "Unknown command. Type help.\0"
	.text
	.globl	_os_main
	.def	_os_main;	.scl	2;	.type	32;	.endef
_os_main:
LFB13:
	.cfi_startproc
	pushl	%ebp
	.cfi_def_cfa_offset 8
	.cfi_offset 5, -8
	movl	%esp, %ebp
	.cfi_def_cfa_register 5
	pushl	%edi
	pushl	%esi
	pushl	%ebx
	subl	$8, %esp
	.cfi_offset 7, -12
	.cfi_offset 6, -16
	.cfi_offset 3, -20
/APP
 # 13 "main.c" 1
	movb $0x03, %al
movb $0x00, %ah
int $0x10
 # 0 "" 2
/NO_APP
	movl	$LC0, %eax
L55:
	call	_print_string
L30:
	movl	$LC1, %eax
	movb	$0, _line_length
	movb	$0, _cursor_position
	movb	$0, _command_buffer
	call	_print_string
/APP
 # 39 "main.c" 1
	movb $0x03, %ah
movb $0x00, %bh
int $0x10
 # 0 "" 2
/NO_APP
	movb	%dh, _input_row
	movb	%dl, _input_column
L21:
/APP
 # 74 "main.c" 1
	movb $0x00, %ah
int $0x16
 # 0 "" 2
/NO_APP
	cmpb	$13, %al
	jne	L22
	movb	_input_row, %dl
	movb	_line_length, %al
	addb	_input_column, %al
	movb	%dl, -14(%ebp)
	movb	%al, -13(%ebp)
/APP
 # 24 "main.c" 1
	movb $0x02, %ah
movb $0x00, %bh
movb -14(%ebp), %dh
movb -13(%ebp), %dl
int $0x10
 # 0 "" 2
/NO_APP
	movl	$LC2, %eax
	call	_print_string
	movzbl	_line_length, %edx
	movb	$0, _command_buffer(%edx)
	testb	%dl, %dl
	je	L30
	movl	$LC3, %eax
	call	_strings_equal.constprop.0
	testl	%eax, %eax
	je	L24
	movl	$LC4, %eax
	jmp	L58
L24:
	movl	$LC5, %eax
	call	_strings_equal.constprop.0
	testl	%eax, %eax
	je	L25
	movl	$LC6, %eax
	jmp	L58
L25:
	movl	$LC7, %eax
	call	_strings_equal.constprop.0
	testl	%eax, %eax
	je	L41
/APP
 # 13 "main.c" 1
	movb $0x03, %al
movb $0x00, %ah
int $0x10
 # 0 "" 2
/NO_APP
	jmp	L30
L41:
	xorl	%eax, %eax
L26:
	movb	LC8(%eax), %dl
	incl	%eax
	cmpb	_command_buffer-1(%eax), %dl
	jne	L59
	cmpl	$5, %eax
	jne	L26
	jmp	L27
L59:
	movl	$LC9, %eax
	testb	%dl, %dl
	jne	L58
L27:
	movl	$_command_buffer+5, %eax
L58:
	call	_print_string
	movl	$LC2, %eax
	jmp	L55
L22:
	cmpb	$8, %al
	jne	L31
	movb	_cursor_position, %al
	testb	%al, %al
	je	L21
	decl	%eax
	movb	_line_length, %dl
	movb	%al, _cursor_position
	movzbl	%al, %ecx
	addl	$_command_buffer, %ecx
L33:
	cmpb	%dl, %al
	jnb	L60
	movb	1(%ecx), %bl
	incl	%ecx
	incl	%eax
	movb	%bl, -1(%ecx)
	jmp	L33
L60:
	leal	-1(%edx), %eax
	movb	%al, _line_length
	movzbl	%al, %eax
	movb	$0, _command_buffer(%eax)
	jmp	L56
L31:
	testb	%al, %al
	jne	L35
	shrw	$8, %ax
	cmpw	$75, %ax
	jne	L36
	movb	_cursor_position, %al
	testb	%al, %al
	je	L21
	decl	%eax
	jmp	L57
L36:
	cmpw	$77, %ax
	jne	L37
	movb	_cursor_position, %al
	cmpb	_line_length, %al
	jnb	L21
	incl	%eax
	jmp	L57
L37:
	cmpw	$71, %ax
	jne	L38
	movb	$0, _cursor_position
	jmp	L56
L38:
	cmpw	$79, %ax
	jne	L21
	movb	_line_length, %al
L57:
	movb	%al, _cursor_position
	jmp	L56
L35:
	leal	-32(%eax), %edx
	cmpb	$94, %dl
	ja	L21
	movb	_line_length, %dl
	cmpb	$59, %dl
	ja	L21
	movzbl	%dl, %ecx
	movzbl	_cursor_position, %esi
	leal	_command_buffer(%ecx), %edi
	movl	%edi, -20(%ebp)
	movl	%edx, %edi
L39:
	movl	%edi, %ebx
	movl	%esi, %ecx
	cmpb	%bl, %cl
	jnb	L61
	decl	-20(%ebp)
	movl	-20(%ebp), %ebx
	decl	%edi
	movl	-20(%ebp), %ecx
	movb	(%ebx), %bl
	movb	%bl, 1(%ecx)
	jmp	L39
L61:
	incl	%edx
	movzbl	%cl, %ecx
	movb	%al, _command_buffer(%ecx)
	leal	1(%esi), %eax
	movb	%dl, _line_length
	movzbl	%dl, %edx
	movb	%al, _cursor_position
	movb	$0, _command_buffer(%edx)
L56:
	call	_redraw_line
	jmp	L21
	.cfi_endproc
LFE13:
.lcomm _input_column,1,1
.lcomm _input_row,1,1
.lcomm _cursor_position,1,1
.lcomm _line_length,1,1
.lcomm _command_buffer,61,32
	.ident	"GCC: (MinGW-W64 x86_64-ucrt-posix-seh, built by Brecht Sanders, r3) 16.2.0"
