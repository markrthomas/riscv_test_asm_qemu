# riscv_test_asm_qemu

Small RISC-V bring-up repo for assembling, compiling, running, and disassembling minimal test programs under QEMU.

## Requirements

- `riscv64-linux-gnu-as`
- `riscv64-linux-gnu-gcc`
- `riscv64-linux-gnu-g++`
- `riscv64-linux-gnu-objdump`
- `qemu-riscv64`

## What is here

- `hello.s`: minimal assembly program (prints `Howdy!`)
- `howdy.cpp`: minimal C++ program (prints `Howdy CPP !`)
- `exit_code.s`: verifies a specific exit code (42) via `ecall`
- `arith.s`: arithmetic instructions (ADD, SUB, MUL) — prints `ok`
- `loop.s`: loop construct — prints `Hi` three times
- `func.s`: function call and return — prints `ok`
- `mem.s`: load/store instructions — prints `ok`
- `bitops.s`: bitwise operations (AND, OR, XOR, shifts) — prints `ok`
- `shifts.s`: shift instructions (SLL, SRL, SRA) — prints `ok`
- `recurse.s`: recursive function (factorial) — prints `ok`
- `Makefile`: build, run, test, and disassembly helpers

## Common commands

```bash
make asm              # build hello
make cpp              # build howdy_cpp
make run-asm          # run hello under qemu-riscv64
make run-cpp          # run howdy_cpp under qemu-riscv64
make dump-asm         # full disassembly of hello
make dump-start       # _start disassembly only
make dump-cpp         # full disassembly of howdy_cpp
make dump-main        # main disassembly only
make dump-main-source # source-interleaved disassembly of main
make test             # build all 10 binaries and verify expected output
```

## Notes

- `make test` builds and verifies all ten programs under QEMU:

  | Binary | Expected output / check |
  |--------|------------------------|
  | `hello` | prints `Howdy!` |
  | `howdy_cpp` | prints `Howdy CPP !` |
  | `exit_code_test` | exits with code 42 |
  | `arith_test` | prints `ok` |
  | `loop_test` | prints `Hi` three times |
  | `func_test` | prints `ok` |
  | `mem_test` | prints `ok` |
  | `bitops_test` | prints `ok` |
  | `shifts_test` | prints `ok` |
  | `recurse_test` | prints `ok` |

- Generated binaries, object files, and dumps are removed by `make clean`.
- The Makefile checks for missing cross-toolchain or QEMU executables before the related build/run steps.
