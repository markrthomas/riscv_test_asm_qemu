.global _start

# Calls add_nums(10, 32) via JAL, expects 42 back in a0, prints "ok\n".
# Exits 1 if the return value is wrong.
_start:
	addi a0, zero, 10
	addi a1, zero, 32
	jal  ra, add_nums
	addi t0, zero, 42
	bne  a0, t0, fail

	addi a7, zero, 64
	addi a0, zero, 1
	la   a1, ok_msg
	addi a2, zero, 3
	ecall

	addi a7, zero, 93
	addi a0, zero, 0
	ecall
fail:
	addi a7, zero, 93
	addi a0, zero, 1
	ecall

add_nums:
	add  a0, a0, a1
	ret

ok_msg:
	.ascii "ok\n"
