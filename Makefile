AS=riscv64-linux-gnu-as
CC=riscv64-linux-gnu-gcc
QEMU=qemu-riscv64
CXX=riscv64-linux-gnu-g++
OBJDUMP=riscv64-linux-gnu-objdump

ASM_SRC=hello.s
ASM_OBJ=hello.o
ASM_BIN=hello
ASM_DUMP=$(ASM_BIN).asm
ASM_START_DUMP=$(ASM_BIN)_start.asm
CPP_SRC=howdy.cpp
CPP_BIN=howdy_cpp
CPP_DUMP=$(CPP_BIN).asm
CPP_MAIN_DUMP=$(CPP_BIN)_main.asm
CPP_MAIN_SOURCE_DUMP=$(CPP_BIN)_main_source.asm

.PHONY: all asm cpp dump dump-asm dump-cpp dump-start dump-main dump-main-source run run-asm run-cpp test clean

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
	$(CXX) -O3 -g -static -o $(CPP_BIN) $(CPP_SRC)

dump: dump-asm

dump-asm: $(ASM_DUMP)

$(ASM_DUMP): $(ASM_BIN)
	$(OBJDUMP) -d -M no-aliases $(ASM_BIN) > $(ASM_DUMP)

dump-cpp: $(CPP_DUMP)

$(CPP_DUMP): $(CPP_BIN)
	$(OBJDUMP) -d -C -M no-aliases $(CPP_BIN) > $(CPP_DUMP)

dump-start: $(ASM_START_DUMP)

$(ASM_START_DUMP): $(ASM_BIN)
	$(OBJDUMP) -d -M no-aliases --disassemble=_start $(ASM_BIN) > $(ASM_START_DUMP)

dump-main: $(CPP_MAIN_DUMP)

$(CPP_MAIN_DUMP): $(CPP_BIN)
	$(OBJDUMP) -d -C -M no-aliases --disassemble=main $(CPP_BIN) > $(CPP_MAIN_DUMP)

dump-main-source: $(CPP_MAIN_SOURCE_DUMP)

$(CPP_MAIN_SOURCE_DUMP): $(CPP_BIN)
	$(OBJDUMP) -S -d -C -M no-aliases --disassemble=main $(CPP_BIN) > $(CPP_MAIN_SOURCE_DUMP)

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

test: clean
	$(MAKE) asm
	@asm_output="`$(QEMU) ./$(ASM_BIN)`"; \
	if [ "$$asm_output" != "Howdy!" ]; then \
		echo "unexpected asm output: '$$asm_output'" >&2; \
		exit 1; \
	fi
	$(MAKE) cpp
	@cpp_output="`$(QEMU) ./$(CPP_BIN)`"; \
	if [ "$$cpp_output" != "Howdy CPP !" ]; then \
		echo "unexpected cpp output: '$$cpp_output'" >&2; \
		exit 1; \
	fi
	@echo "all tests passed"

clean:
	rm -f $(ASM_OBJ) $(ASM_BIN) $(CPP_BIN) $(ASM_DUMP) $(CPP_DUMP) $(ASM_START_DUMP) $(CPP_MAIN_DUMP) $(CPP_MAIN_SOURCE_DUMP)
