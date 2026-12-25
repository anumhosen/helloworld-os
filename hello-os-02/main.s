	.file	"main.c"
	.code16gcc
	.text
/APP
	.code16gcc
	.section .rdata,"dr"
LC0:
	.ascii "Hello, World!\0"
LC1:
	.ascii "Booted with love ;)\0"
/NO_APP
	.text
	.globl	_os_main
	.def	_os_main;	.scl	2;	.type	32;	.endef
_os_main:
LFB4:
	.cfi_startproc
	pushl	%ebp
	.cfi_def_cfa_offset 8
	.cfi_offset 5, -8
	movl	%esp, %ebp
	.cfi_def_cfa_register 5
	pushl	%ebx
	pushl	%eax
	.cfi_offset 3, -12
/APP
 # 5 "main.c" 1
	movb $0x03, %al
movb $0x00, %ah
int $0x10
 # 0 "" 2
/NO_APP
	movb	$12, -6(%ebp)
	movb	$34, -5(%ebp)
/APP
 # 17 "main.c" 1
	movb $0x02, %ah
movb $0x00, %bh
movb -6(%ebp), %dh
movb -5(%ebp), %dl
int $0x10
 # 0 "" 2
/NO_APP
	movl	$LC0, %edx
L2:
	movb	(%edx), %al
/APP
 # 30 "main.c" 1
	movb $0x0e, %ah
int $0x10
 # 0 "" 2
/NO_APP
	incl	%edx
	cmpl	$LC0+13, %edx
	jne	L2
	movb	$14, -6(%ebp)
	movb	$31, -5(%ebp)
/APP
 # 17 "main.c" 1
	movb $0x02, %ah
movb $0x00, %bh
movb -6(%ebp), %dh
movb -5(%ebp), %dl
int $0x10
 # 0 "" 2
/NO_APP
	movl	$LC1, %edx
L3:
	movb	(%edx), %al
/APP
 # 30 "main.c" 1
	movb $0x0e, %ah
int $0x10
 # 0 "" 2
/NO_APP
	incl	%edx
	cmpl	$LC1+19, %edx
	jne	L3
L4:
/APP
 # 57 "main.c" 1
	movb $0x00, %ah
int $0x16
 # 0 "" 2
/NO_APP
	andl	$-33, %eax
	cmpb	$81, %al
	jne	L4
/APP
 # 65 "main.c" 1
	cli
 # 0 "" 2
 # 66 "main.c" 1
	hlt
 # 0 "" 2
 # 67 "main.c" 1
	jmp .
 # 0 "" 2
/NO_APP
	jmp	L4
	.cfi_endproc
LFE4:
	.ident	"GCC: (MinGW-W64 x86_64-ucrt-posix-seh, built by Brecht Sanders, r3) 16.2.0"
