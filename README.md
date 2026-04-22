# riscv_test_asm_qemu

Small RISC-V bring-up repo for assembling, compiling, running, and disassembling minimal test programs under QEMU.

## Requirements

- `riscv64-linux-gnu-as`
- `riscv64-linux-gnu-gcc`
- `riscv64-linux-gnu-g++`
- `riscv64-linux-gnu-objdump`
- `qemu-riscv64`

## What is here

- `hello.s`: minimal assembly program
- `howdy.cpp`: minimal C++ program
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
make test             # rebuild both binaries and verify expected output
```

## Notes

- `make test` expects exact output strings:
  - assembly: `Howdy!`
  - C++: `Howdy CPP !`
- Generated binaries and dumps are removed by `make clean`.
- The Makefile checks for missing cross-toolchain or QEMU executables before the related build/run steps.
