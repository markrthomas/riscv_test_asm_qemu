.global _start

# Verifies 3 + 4 = 7 using ADD, then prints "ok\n".
# Exits 1 if the result is wrong.
_start:
	addi t0, zero, 3
	addi t1, zero, 4
	add  t2, t0, t1
	addi t3, zero, 7
	bne  t2, t3, fail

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

ok_msg:
	.ascii "ok\n"
