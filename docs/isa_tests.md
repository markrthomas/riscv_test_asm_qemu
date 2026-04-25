# ISA Test Programs

Each program in `src/asm/` is a self-contained test for a specific RISC-V ISA feature. They are linked with `-nostdlib -static`, so there is no C runtime — `_start` is the entry point and all I/O goes through Linux `ecall`s directly.

The two syscalls used throughout:

| `a7` value | Syscall | Effect |
|-----------|---------|--------|
| 64 | `write` | `write(fd=a0, buf=a1, len=a2)` |
| 93 | `exit` | `exit(code=a0)` |

---

## hello.s

**Concepts:** `ecall`, `la` (load address), `addi`

Prints `Howdy!\n` to stdout, then exits 0. The minimal template every other test is built on — demonstrates the two syscalls and how to reference a string literal in `.text`.

---

## exit_code.s

**Concepts:** `ecall` with a specific exit code

Exits immediately with code 42 without printing anything. Used by `make test` to verify that the kernel exit code round-trips correctly through QEMU.

---

## arith.s

**Concepts:** `addi`, `add`, `bne` (branch on not-equal)

Computes `3 + 4` using `ADD` and compares against the expected value 7. Prints `ok\n` on match; jumps to `fail` (exit 1) otherwise.

---

## loop.s

**Concepts:** `beqz`, `j` (unconditional jump), loop counter in a saved register

Initialises `s0` to 3 and counts down to 0, printing `Hi\n` each iteration via a `BEQ`-based loop. Demonstrates the canonical RISC-V countdown loop pattern.

---

## func.s

**Concepts:** `jal` (jump-and-link), `ret`, argument/return-value registers (`a0`, `a1`)

Calls `add_nums(10, 32)` and expects 42 back in `a0`. Shows the RISC-V calling convention for a simple leaf function — no stack frame needed because `add_nums` does not itself call anything.

---

## mem.s

**Concepts:** `sd`/`ld` (64-bit store/load), stack frame allocation with `addi sp`

Allocates a 16-byte stack frame, stores two distinct values at offsets 0 and 8, loads them back, and verifies neither clobbered the other. Validates that load/store offsets are encoded correctly.

---

## bitops.s

**Concepts:** `andi`, `ori`, `xori`

Chains three bitwise immediate operations and checks each intermediate result:

```
170 (0xAA) & 15 (0x0F) = 10 (0x0A)
 10 (0x0A) | 5  (0x05) = 15 (0x0F)
 15 (0x0F) ^ 5  (0x05) = 10 (0x0A)
```

---

## shifts.s

**Concepts:** `slli` (shift-left logical), `srli` (shift-right logical), `srai` (shift-right arithmetic)

Verifies all three shift variants with concrete values:

```
1   << 7  = 128   (SLLI — logical left, zero-fill)
128 >> 2  =  32   (SRLI — logical right, zero-fill)
 -8 >> 1  =  -4   (SRAI — arithmetic right, sign-extend)
```

The arithmetic-right-shift case is the important one: `srli` would give a large positive number; `srai` preserves the sign.

---

## recurse.s

**Concepts:** recursive `jal`, manual `ra` save/restore on the stack, `sd`/`ld` for callee-saved registers

Computes `sum_to(5) = 1+2+3+4+5 = 15` recursively. Because `sum_to` calls itself, it must save `ra` (return address) and `a0` (current `n`) across each call. The stack frame is 16 bytes: `[a0 at 0(sp)]`, `[ra at 8(sp)]`.

This is the most complete example of the RISC-V calling convention in the repo.
