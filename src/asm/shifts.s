.global _start

# Exercises SLLI, SRLI, SRAI:
#   1 << 7  = 128       (logical left)
#   128 >> 2 = 32       (logical right, zero-fills)
#   -8 >> 1  = -4       (arithmetic right, sign-extends)
_start:
	addi t0, zero, 1
	slli t0, t0, 7
	addi t1, zero, 128
	bne  t0, t1, fail

	srli t0, t0, 2
	addi t1, zero, 32
	bne  t0, t1, fail

	addi t0, zero, -8
	srai t0, t0, 1
	addi t1, zero, -4
	bne  t0, t1, fail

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
