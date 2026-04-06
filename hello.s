.global _start

_start:
	# stdout fd = 1
	addi a7, zero, 64
	addi a0, zero, 1
	la a1, helloworld
	addi a2, zero, 7
	ecall

	addi a7, zero, 93
	addi a0, zero, 0
	ecall

helloworld:
	.ascii "Howdy!\n"

