.global _start

# Exercises ANDI, ORI, XORI:
#   170 (0xAA) & 15 (0x0F) = 10 (0x0A)
#   10  (0x0A) | 5  (0x05) = 15 (0x0F)
#   15  (0x0F) ^ 5  (0x05) = 10 (0x0A)
_start:
	addi t0, zero, 170
	andi t0, t0, 15
	addi t1, zero, 10
	bne  t0, t1, fail

	ori  t0, t0, 5
	addi t1, zero, 15
	bne  t0, t1, fail

	xori t0, t0, 5
	addi t1, zero, 10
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
