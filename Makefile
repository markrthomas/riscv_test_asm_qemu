AS=riscv64-linux-gnu-as
CC=riscv64-linux-gnu-gcc
QEMU=qemu-riscv64
CXX=riscv64-linux-gnu-g++

ASM_SRC=hello.s
ASM_OBJ=hello.o
ASM_BIN=hello
CPP_SRC=howdy.cpp
CPP_BIN=howdy_cpp

.PHONY: all asm cpp run run-asm run-cpp clean

all: asm

asm: $(ASM_BIN)

$(ASM_OBJ): $(ASM_SRC)
	$(AS) $(ASM_SRC) -o $(ASM_OBJ)

$(ASM_BIN): $(ASM_OBJ)
	$(CC) -o $(ASM_BIN) $(ASM_OBJ) -nostdlib -static

cpp: $(CPP_BIN)

$(CPP_BIN): $(CPP_SRC)
	@if ! command -v $(CXX) >/dev/null 2>&1; then \
		echo "missing dependency: $(CXX)" >&2; \
		exit 1; \
	fi
	$(CXX) -O3 -static -o $(CPP_BIN) $(CPP_SRC)

run: run-asm

run-asm: $(ASM_BIN)
	@if ! command -v $(QEMU) >/dev/null 2>&1; then \
		echo "missing dependency: $(QEMU)" >&2; \
		exit 1; \
	fi
	$(QEMU) ./$(ASM_BIN)

run-cpp: $(CPP_BIN)
	@if ! command -v $(QEMU) >/dev/null 2>&1; then \
		echo "missing dependency: $(QEMU)" >&2; \
		exit 1; \
	fi
	$(QEMU) ./$(CPP_BIN)

clean:
	rm -f $(ASM_OBJ) $(ASM_BIN) $(CPP_BIN)
