.global _start

# Counts down from 3, printing "Hi\n" each iteration via BNE + ADDI loop.
_start:
	addi s0, zero, 3
loop:
	beqz s0, done
	addi a7, zero, 64
	addi a0, zero, 1
	la   a1, hi_msg
	addi a2, zero, 3
	ecall
	addi s0, s0, -1
	j    loop
done:
	addi a7, zero, 93
	addi a0, zero, 0
	ecall

hi_msg:
	.ascii "Hi\n"
