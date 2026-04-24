.global _start

# Allocates a stack frame, stores two values at different offsets,
# loads them back, and verifies neither overwrote the other.
_start:
	addi sp, sp, -16
	addi t0, zero, 42
	addi t1, zero, 17
	sd   t0, 0(sp)
	sd   t1, 8(sp)
	ld   t2, 0(sp)
	ld   t3, 8(sp)
	addi sp, sp, 16
	bne  t2, t0, fail
	bne  t3, t1, fail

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
