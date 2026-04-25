# Toolchain Setup

## Required packages

| Tool | Purpose |
|------|---------|
| `riscv64-linux-gnu-as` | RISC-V assembler |
| `riscv64-linux-gnu-gcc` | RISC-V C compiler / linker |
| `riscv64-linux-gnu-g++` | RISC-V C++ compiler |
| `riscv64-linux-gnu-objdump` | Disassembler |
| `qemu-riscv64` | User-mode RISC-V emulator |

## Installing on Ubuntu / Debian

```bash
sudo apt install gcc-riscv64-linux-gnu binutils-riscv64-linux-gnu qemu-user
```

This installs the full cross-toolchain and the `qemu-riscv64` user-mode binary. No kernel or full-system QEMU image is needed — `qemu-riscv64` translates individual RISC-V ELF binaries directly.

## Verifying the install

```bash
riscv64-linux-gnu-as --version
riscv64-linux-gnu-gcc --version
qemu-riscv64 --version
```

## Build output

All compiled binaries, object files, and disassembly dumps land in `build/`, which is created automatically by `make` and ignored by git.

## Quick smoke test

```bash
make test
```

Builds all ten programs and verifies their output under QEMU. Exits non-zero on the first failure.
