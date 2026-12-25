	.file	"main.c"
	.code16gcc
	.text
/APP
	.code16gcc
/NO_APP
	.def	_print_string;	.scl	3;	.type	32;	.endef
_print_string:
LFB2:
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
 # 16 "main.c" 1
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
LFE2:
	.section .rdata,"dr"
LC0:
	.ascii "============================\15\12        KEYBOARD OS\15\12============================\15\12\15\12OS initialized.\15\12Keyboard driver ready.\15\12\15\12Press any key:\15\12\15\12\0"
LC1:
	.ascii "> \0"
LC2:
	.ascii "[scan 0x\0"
LC3:
	.ascii "\15\12\0"
	.text
	.globl	_os_main
	.def	_os_main;	.scl	2;	.type	32;	.endef
_os_main:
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
	pushl	%eax
	.cfi_offset 7, -12
	.cfi_offset 6, -16
	.cfi_offset 3, -20
/APP
 # 5 "main.c" 1
	movb $0x03, %al
movb $0x00, %ah
int $0x10
 # 0 "" 2
/NO_APP
	movl	$LC0, %eax
L16:
	call	_print_string
/APP
 # 37 "main.c" 1
	movb $0x00, %ah
int $0x16
 # 0 "" 2
/NO_APP
	movl	%eax, %ebx
	movl	$LC1, %eax
	call	_print_string
	leal	-32(%ebx), %eax
	cmpb	$94, %al
	ja	L8
	movl	%ebx, %eax
	jmp	L17
L8:
	movl	%ebx, %eax
	shrw	$8, %ax
	movw	%ax, -14(%ebp)
	movl	$LC2, %eax
	call	_print_string
	movb	-14(%ebp), %dl
	shrb	$4, %dl
	leal	48(%edx), %ecx
	leal	55(%edx), %eax
	cmpb	$9, %dl
	cmovbe	%ecx, %eax
/APP
 # 16 "main.c" 1
	movb $0x0e, %ah
movb $0x00, %bh
int $0x10
 # 0 "" 2
/NO_APP
	movb	-14(%ebp), %dl
	andl	$15, %edx
	leal	48(%edx), %ecx
	leal	55(%edx), %eax
	cmpb	$9, %dl
	cmovbe	%ecx, %eax
/APP
 # 16 "main.c" 1
	movb $0x0e, %ah
movb $0x00, %bh
int $0x10
 # 0 "" 2
/NO_APP
	movb	$93, %al
L17:
/APP
 # 16 "main.c" 1
	movb $0x0e, %ah
movb $0x00, %bh
int $0x10
 # 0 "" 2
/NO_APP
	movl	$LC3, %eax
	jmp	L16
	.cfi_endproc
LFE6:
	.ident	"GCC: (MinGW-W64 x86_64-ucrt-posix-seh, built by Brecht Sanders, r3) 16.2.0"
