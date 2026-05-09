# Development Plan — riscv-test-asm-qemu

**As of:** 2026-05-09

## Current baseline

| Area | Status |
|------|--------|
| Tests | 10 programs: hello, C++, exit-code, arithmetic, loops, function calls, memory load/store, bitwise ops, shifts, recursion |
| Build | RISC-V GNU toolchain (`riscv64-unknown-elf-*`); QEMU user-mode |
| Verification | `make test` builds all 10 and checks exact output + exit code under QEMU |
| Layout | `src/asm/`, `src/cpp/`, `docs/`, `build/` |
| State | `master`, clean |
| Last commit | `7d878c7` — "refactor: reorganize into src/asm, src/cpp, docs, and build/" |

## Near-term (small, self-contained)

### 1 — RV64I / RV32I explicit build modes

The toolchain currently defaults to a fixed ISA string. Make it explicit:

- Add `ARCH` and `ABI` Makefile variables (`rv64imac` / `lp64` default).
- Add a `make test-rv32` target that rebuilds with `rv32im` / `ilp32` and
  reruns QEMU (`qemu-riscv32`).
- Document both modes in `docs/setup.md`.

### 2 — Privileged mode (M-mode bare-metal)

Move beyond QEMU user-mode to a bare-metal M-mode image on `qemu-system-riscv64`:

- Add `src/asm/m_mode_hello.S` — sets up a minimal stack, writes to QEMU UART
  (MMIO `0x10000000`), then `wfi`.
- Linker script `src/ld/m_mode.ld` placing text at `0x80000000` (SiFive QEMU
  layout).
- `make test-mmode` builds and runs under `qemu-system-riscv64 -machine virt`.

### 3 — CSR exercises

Add `src/asm/csr_demo.S` covering:

- `csrrw` / `csrrs` / `csrrc` read-modify-write patterns.
- `mstatus`, `mie`, `mtvec`, `mcause` reads.
- Verify output under QEMU user-mode (limited CSR emulation) and document which
  CSRs require M-mode.

### 4 — Documentation cross-link

`docs/isa_tests.md` documents the 10 current programs. Extend it:

- Add a column: "ISA chapter" (e.g. RV32I §2.4 for arithmetic).
- Add a column: "Disassembly target" (`make disasm-<name>`).
- Link to the RISC-V ISA specification section for each concept.

## Medium-term (moderate scope)

### 5 — Floating-point extension (F/D)

Add `src/asm/fp_demo.S` exercising the F-extension:

- `flw` / `fsw`, `fadd.s`, `fmul.s`, `fdiv.s`.
- QEMU user-mode supports the F/D extensions with `rv64gc` ISA string.
- Add to `make test` output verification (print float result via syscall).

### 6 — Interrupt and exception handling (M-mode)

Extend the M-mode bare-metal example:

- Install an `mtvec` trap handler.
- Trigger a timer interrupt via `mtimecmp` (QEMU CLINT at `0x2000000`).
- Handler increments a counter; main loop polls and prints count via UART.
- Demonstrates the full M-mode interrupt lifecycle.

### 7 — Atomic extension (A)

Add `src/asm/atomic_demo.S`:

- `lr.w` / `sc.w` compare-and-swap loop.
- `amoadd.w` / `amoswap.w` atomic operations.
- Verify under QEMU; document memory ordering implications.

### 8 — C++ examples expansion

`src/cpp/` currently has one example. Add:

- `vector_ops.cpp` — STL vector with RISC-V cross-compilation.
- `custom_syscall.cpp` — direct `ecall` from C++ for a bare-metal pattern.
- Update `make test` to include the new programs.

## Longer horizon

| Theme | Aim |
|-------|-----|
| S-mode / hypervisor | Supervisor mode: `stvec`, `satp`, virtual memory setup |
| GDB integration | `make debug` launches QEMU with `-S -g 1234` and `riscv64-unknown-elf-gdb` |
| Spike simulator | Dual-sim: run same test under both QEMU and Spike; diff output |
| FPGA bring-up | Port the hello/CSR programs to a SiFive HiFive1 or Arty-A7 RISC-V core |
| Compressed extension | Rebuild with `rv64imc`; compare code size vs `rv64im` |

## How to use this file

- Convert items into GitHub issues with acceptance criteria.
- Update **Current baseline** when major milestones land.
- Keep the 10 existing tests passing as the regression baseline when adding new
  programs.
