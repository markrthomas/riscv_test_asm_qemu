# riscv_test_asm_qemu

RISC-V assembly and C++ test programs assembled, compiled, and run under QEMU user-mode emulation. Covers the RV64I base ISA plus M-extension (multiply) through ten self-contained programs.

## Repository layout

```
.
├── src/
│   ├── asm/          # RISC-V assembly programs (.s)
│   └── cpp/          # C++ programs
├── docs/
│   ├── setup.md      # toolchain installation and requirements
│   └── isa_tests.md  # per-test explanations and concepts covered
├── Makefile
├── build.bash        # shortcut: make clean asm
└── mkcpp             # shortcut: build and run howdy_cpp directly
```

Build output (binaries, object files, disassembly dumps) goes to `build/`, which is created on demand and gitignored.

## Requirements

See [`docs/setup.md`](docs/setup.md) for installation instructions. Tools needed:

- `riscv64-linux-gnu-as` / `gcc` / `g++`
- `riscv64-linux-gnu-objdump`
- `qemu-riscv64`

## Quick start

```bash
make test        # build all 10 programs and verify expected output
make run         # build hello and run it under QEMU
make run-cpp     # build howdy_cpp and run it under QEMU
```

## All make targets

| Target | Description |
|--------|-------------|
| `make` / `make asm` | Build `hello` (assembly) |
| `make cpp` | Build `howdy_cpp` (C++) |
| `make run` / `make run-asm` | Run `hello` under QEMU |
| `make run-cpp` | Run `howdy_cpp` under QEMU |
| `make test` | Build all 10 binaries and verify output |
| `make dump` / `make dump-asm` | Full disassembly of `hello` |
| `make dump-start` | Disassembly of `_start` only |
| `make dump-cpp` | Full disassembly of `howdy_cpp` |
| `make dump-main` | Disassembly of `main` only |
| `make dump-main-source` | Source-interleaved disassembly of `main` |
| `make clean` | Remove the `build/` directory |

## Programs

| Source | Binary | ISA concepts | Expected output |
|--------|--------|-------------|-----------------|
| `src/asm/hello.s` | `hello` | `ecall`, `la`, `addi` | `Howdy!` |
| `src/cpp/howdy.cpp` | `howdy_cpp` | C++ stdlib, static link | `Howdy CPP !` |
| `src/asm/exit_code.s` | `exit_code_test` | exit `ecall` | exit code 42 |
| `src/asm/arith.s` | `arith_test` | `add`, `addi`, `bne` | `ok` |
| `src/asm/loop.s` | `loop_test` | `beqz`, `j`, loop counter | `Hi` × 3 |
| `src/asm/func.s` | `func_test` | `jal`, `ret`, calling convention | `ok` |
| `src/asm/mem.s` | `mem_test` | `sd`, `ld`, stack frame | `ok` |
| `src/asm/bitops.s` | `bitops_test` | `andi`, `ori`, `xori` | `ok` |
| `src/asm/shifts.s` | `shifts_test` | `slli`, `srli`, `srai` | `ok` |
| `src/asm/recurse.s` | `recurse_test` | recursive `jal`, `ra` save/restore | `ok` |

See [`docs/isa_tests.md`](docs/isa_tests.md) for a detailed explanation of what each test exercises.
