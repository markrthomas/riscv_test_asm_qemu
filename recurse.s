.global _start

# Calls sum_to(5) = 1+2+3+4+5 = 15 via recursion,
# exercising JAL, stack save/restore of ra and a0, and RET.
_start:
	addi a0, zero, 5
	jal  ra, sum_to
	addi t0, zero, 15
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

# sum_to(n): returns 0 + 1 + ... + n
sum_to:
	addi sp, sp, -16
	sd   ra, 8(sp)
	sd   a0, 0(sp)
	beqz a0, sum_done
	addi a0, a0, -1
	jal  ra, sum_to
	ld   t0, 0(sp)
	add  a0, a0, t0
sum_done:
	ld   ra, 8(sp)
	addi sp, sp, 16
	ret

ok_msg:
	.ascii "ok\n"
