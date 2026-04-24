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

EXIT_CODE_SRC=exit_code.s
EXIT_CODE_BIN=exit_code_test

ARITH_SRC=arith.s
ARITH_BIN=arith_test

LOOP_SRC=loop.s
LOOP_BIN=loop_test

FUNC_SRC=func.s
FUNC_BIN=func_test

MEM_SRC=mem.s
MEM_BIN=mem_test

BITOPS_SRC=bitops.s
BITOPS_BIN=bitops_test

SHIFTS_SRC=shifts.s
SHIFTS_BIN=shifts_test

RECURSE_SRC=recurse.s
RECURSE_BIN=recurse_test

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

$(EXIT_CODE_BIN).o: $(EXIT_CODE_SRC)
	$(AS) $(EXIT_CODE_SRC) -o $(EXIT_CODE_BIN).o

$(EXIT_CODE_BIN): $(EXIT_CODE_BIN).o
	$(CC) -o $(EXIT_CODE_BIN) $(EXIT_CODE_BIN).o -nostdlib -static

$(ARITH_BIN).o: $(ARITH_SRC)
	$(AS) $(ARITH_SRC) -o $(ARITH_BIN).o

$(ARITH_BIN): $(ARITH_BIN).o
	$(CC) -o $(ARITH_BIN) $(ARITH_BIN).o -nostdlib -static

$(LOOP_BIN).o: $(LOOP_SRC)
	$(AS) $(LOOP_SRC) -o $(LOOP_BIN).o

$(LOOP_BIN): $(LOOP_BIN).o
	$(CC) -o $(LOOP_BIN) $(LOOP_BIN).o -nostdlib -static

$(FUNC_BIN).o: $(FUNC_SRC)
	$(AS) $(FUNC_SRC) -o $(FUNC_BIN).o

$(FUNC_BIN): $(FUNC_BIN).o
	$(CC) -o $(FUNC_BIN) $(FUNC_BIN).o -nostdlib -static

$(MEM_BIN).o: $(MEM_SRC)
	$(AS) $(MEM_SRC) -o $(MEM_BIN).o

$(MEM_BIN): $(MEM_BIN).o
	$(CC) -o $(MEM_BIN) $(MEM_BIN).o -nostdlib -static

$(BITOPS_BIN).o: $(BITOPS_SRC)
	$(AS) $(BITOPS_SRC) -o $(BITOPS_BIN).o

$(BITOPS_BIN): $(BITOPS_BIN).o
	$(CC) -o $(BITOPS_BIN) $(BITOPS_BIN).o -nostdlib -static

$(SHIFTS_BIN).o: $(SHIFTS_SRC)
	$(AS) $(SHIFTS_SRC) -o $(SHIFTS_BIN).o

$(SHIFTS_BIN): $(SHIFTS_BIN).o
	$(CC) -o $(SHIFTS_BIN) $(SHIFTS_BIN).o -nostdlib -static

$(RECURSE_BIN).o: $(RECURSE_SRC)
	$(AS) $(RECURSE_SRC) -o $(RECURSE_BIN).o

$(RECURSE_BIN): $(RECURSE_BIN).o
	$(CC) -o $(RECURSE_BIN) $(RECURSE_BIN).o -nostdlib -static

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
	$(MAKE) $(EXIT_CODE_BIN)
	@$(QEMU) ./$(EXIT_CODE_BIN); \
	ec=$$?; \
	if [ $$ec -ne 42 ]; then \
		echo "unexpected exit code: $$ec (want 42)" >&2; \
		exit 1; \
	fi
	$(MAKE) $(ARITH_BIN)
	@arith_out="`$(QEMU) ./$(ARITH_BIN)`"; \
	if [ "$$arith_out" != "ok" ]; then \
		echo "unexpected arith output: '$$arith_out'" >&2; \
		exit 1; \
	fi
	$(MAKE) $(LOOP_BIN)
	@loop_out="`$(QEMU) ./$(LOOP_BIN)`"; \
	expected=`printf 'Hi\nHi\nHi'`; \
	if [ "$$loop_out" != "$$expected" ]; then \
		echo "unexpected loop output: '$$loop_out'" >&2; \
		exit 1; \
	fi
	$(MAKE) $(FUNC_BIN)
	@func_out="`$(QEMU) ./$(FUNC_BIN)`"; \
	if [ "$$func_out" != "ok" ]; then \
		echo "unexpected func output: '$$func_out'" >&2; \
		exit 1; \
	fi
	$(MAKE) $(MEM_BIN)
	@mem_out="`$(QEMU) ./$(MEM_BIN)`"; \
	if [ "$$mem_out" != "ok" ]; then \
		echo "unexpected mem output: '$$mem_out'" >&2; \
		exit 1; \
	fi
	$(MAKE) $(BITOPS_BIN)
	@bitops_out="`$(QEMU) ./$(BITOPS_BIN)`"; \
	if [ "$$bitops_out" != "ok" ]; then \
		echo "unexpected bitops output: '$$bitops_out'" >&2; \
		exit 1; \
	fi
	$(MAKE) $(SHIFTS_BIN)
	@shifts_out="`$(QEMU) ./$(SHIFTS_BIN)`"; \
	if [ "$$shifts_out" != "ok" ]; then \
		echo "unexpected shifts output: '$$shifts_out'" >&2; \
		exit 1; \
	fi
	$(MAKE) $(RECURSE_BIN)
	@recurse_out="`$(QEMU) ./$(RECURSE_BIN)`"; \
	if [ "$$recurse_out" != "ok" ]; then \
		echo "unexpected recurse output: '$$recurse_out'" >&2; \
		exit 1; \
	fi
	@echo "all tests passed"

clean:
	rm -f $(ASM_OBJ) $(ASM_BIN) $(CPP_BIN) $(ASM_DUMP) $(CPP_DUMP) $(ASM_START_DUMP) $(CPP_MAIN_DUMP) $(CPP_MAIN_SOURCE_DUMP)
	rm -f $(EXIT_CODE_BIN) $(EXIT_CODE_BIN).o $(ARITH_BIN) $(ARITH_BIN).o $(LOOP_BIN) $(LOOP_BIN).o $(FUNC_BIN) $(FUNC_BIN).o
	rm -f $(MEM_BIN) $(MEM_BIN).o $(BITOPS_BIN) $(BITOPS_BIN).o $(SHIFTS_BIN) $(SHIFTS_BIN).o $(RECURSE_BIN) $(RECURSE_BIN).o
