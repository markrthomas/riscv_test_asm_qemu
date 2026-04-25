AS      = riscv64-linux-gnu-as
CC      = riscv64-linux-gnu-gcc
CXX     = riscv64-linux-gnu-g++
QEMU    = qemu-riscv64
OBJDUMP = riscv64-linux-gnu-objdump

ASM_DIR = src/asm
CPP_DIR = src/cpp
BUILD   = build

# hello (assembly)
ASM_SRC              = $(ASM_DIR)/hello.s
ASM_OBJ              = $(BUILD)/hello.o
ASM_BIN              = $(BUILD)/hello
ASM_DUMP             = $(BUILD)/hello.asm
ASM_START_DUMP       = $(BUILD)/hello_start.asm

# howdy (C++)
CPP_SRC              = $(CPP_DIR)/howdy.cpp
CPP_BIN              = $(BUILD)/howdy_cpp
CPP_DUMP             = $(BUILD)/howdy_cpp.asm
CPP_MAIN_DUMP        = $(BUILD)/howdy_cpp_main.asm
CPP_MAIN_SOURCE_DUMP = $(BUILD)/howdy_cpp_main_source.asm

# ISA tests
EXIT_CODE_SRC = $(ASM_DIR)/exit_code.s
EXIT_CODE_BIN = $(BUILD)/exit_code_test

ARITH_SRC  = $(ASM_DIR)/arith.s
ARITH_BIN  = $(BUILD)/arith_test

LOOP_SRC   = $(ASM_DIR)/loop.s
LOOP_BIN   = $(BUILD)/loop_test

FUNC_SRC   = $(ASM_DIR)/func.s
FUNC_BIN   = $(BUILD)/func_test

MEM_SRC    = $(ASM_DIR)/mem.s
MEM_BIN    = $(BUILD)/mem_test

BITOPS_SRC = $(ASM_DIR)/bitops.s
BITOPS_BIN = $(BUILD)/bitops_test

SHIFTS_SRC = $(ASM_DIR)/shifts.s
SHIFTS_BIN = $(BUILD)/shifts_test

RECURSE_SRC = $(ASM_DIR)/recurse.s
RECURSE_BIN = $(BUILD)/recurse_test

.PHONY: all asm cpp dump dump-asm dump-cpp dump-start dump-main dump-main-source run run-asm run-cpp test clean

$(BUILD):
	mkdir -p $@

all: asm

asm: $(ASM_BIN)

$(ASM_OBJ): $(ASM_SRC) | $(BUILD)
	$(AS) $< -o $@

$(ASM_BIN): $(ASM_OBJ)
	$(CC) -o $@ $< -nostdlib -static

cpp: $(CPP_BIN)

$(CPP_BIN): $(CPP_SRC) | $(BUILD)
	@if ! command -v $(CXX) >/dev/null 2>&1; then \
		echo "missing dependency: $(CXX)" >&2; \
		exit 1; \
	fi
	$(CXX) -O3 -g -static -o $@ $<

$(BUILD)/exit_code_test.o: $(EXIT_CODE_SRC) | $(BUILD)
	$(AS) $< -o $@

$(EXIT_CODE_BIN): $(BUILD)/exit_code_test.o
	$(CC) -o $@ $< -nostdlib -static

$(BUILD)/arith_test.o: $(ARITH_SRC) | $(BUILD)
	$(AS) $< -o $@

$(ARITH_BIN): $(BUILD)/arith_test.o
	$(CC) -o $@ $< -nostdlib -static

$(BUILD)/loop_test.o: $(LOOP_SRC) | $(BUILD)
	$(AS) $< -o $@

$(LOOP_BIN): $(BUILD)/loop_test.o
	$(CC) -o $@ $< -nostdlib -static

$(BUILD)/func_test.o: $(FUNC_SRC) | $(BUILD)
	$(AS) $< -o $@

$(FUNC_BIN): $(BUILD)/func_test.o
	$(CC) -o $@ $< -nostdlib -static

$(BUILD)/mem_test.o: $(MEM_SRC) | $(BUILD)
	$(AS) $< -o $@

$(MEM_BIN): $(BUILD)/mem_test.o
	$(CC) -o $@ $< -nostdlib -static

$(BUILD)/bitops_test.o: $(BITOPS_SRC) | $(BUILD)
	$(AS) $< -o $@

$(BITOPS_BIN): $(BUILD)/bitops_test.o
	$(CC) -o $@ $< -nostdlib -static

$(BUILD)/shifts_test.o: $(SHIFTS_SRC) | $(BUILD)
	$(AS) $< -o $@

$(SHIFTS_BIN): $(BUILD)/shifts_test.o
	$(CC) -o $@ $< -nostdlib -static

$(BUILD)/recurse_test.o: $(RECURSE_SRC) | $(BUILD)
	$(AS) $< -o $@

$(RECURSE_BIN): $(BUILD)/recurse_test.o
	$(CC) -o $@ $< -nostdlib -static

dump: dump-asm

dump-asm: $(ASM_DUMP)

$(ASM_DUMP): $(ASM_BIN)
	$(OBJDUMP) -d -M no-aliases $< > $@

dump-cpp: $(CPP_DUMP)

$(CPP_DUMP): $(CPP_BIN)
	$(OBJDUMP) -d -C -M no-aliases $< > $@

dump-start: $(ASM_START_DUMP)

$(ASM_START_DUMP): $(ASM_BIN)
	$(OBJDUMP) -d -M no-aliases --disassemble=_start $< > $@

dump-main: $(CPP_MAIN_DUMP)

$(CPP_MAIN_DUMP): $(CPP_BIN)
	$(OBJDUMP) -d -C -M no-aliases --disassemble=main $< > $@

dump-main-source: $(CPP_MAIN_SOURCE_DUMP)

$(CPP_MAIN_SOURCE_DUMP): $(CPP_BIN)
	$(OBJDUMP) -S -d -C -M no-aliases --disassemble=main $< > $@

run: run-asm

run-asm: $(ASM_BIN)
	@if ! command -v $(QEMU) >/dev/null 2>&1; then \
		echo "missing dependency: $(QEMU)" >&2; \
		exit 1; \
	fi
	$(QEMU) $(ASM_BIN)

run-cpp: $(CPP_BIN)
	@if ! command -v $(QEMU) >/dev/null 2>&1; then \
		echo "missing dependency: $(QEMU)" >&2; \
		exit 1; \
	fi
	$(QEMU) $(CPP_BIN)

test: clean
	$(MAKE) asm
	@asm_output="`$(QEMU) $(ASM_BIN)`"; \
	if [ "$$asm_output" != "Howdy!" ]; then \
		echo "unexpected asm output: '$$asm_output'" >&2; \
		exit 1; \
	fi
	$(MAKE) cpp
	@cpp_output="`$(QEMU) $(CPP_BIN)`"; \
	if [ "$$cpp_output" != "Howdy CPP !" ]; then \
		echo "unexpected cpp output: '$$cpp_output'" >&2; \
		exit 1; \
	fi
	$(MAKE) $(EXIT_CODE_BIN)
	@$(QEMU) $(EXIT_CODE_BIN); \
	ec=$$?; \
	if [ $$ec -ne 42 ]; then \
		echo "unexpected exit code: $$ec (want 42)" >&2; \
		exit 1; \
	fi
	$(MAKE) $(ARITH_BIN)
	@arith_out="`$(QEMU) $(ARITH_BIN)`"; \
	if [ "$$arith_out" != "ok" ]; then \
		echo "unexpected arith output: '$$arith_out'" >&2; \
		exit 1; \
	fi
	$(MAKE) $(LOOP_BIN)
	@loop_out="`$(QEMU) $(LOOP_BIN)`"; \
	expected=`printf 'Hi\nHi\nHi'`; \
	if [ "$$loop_out" != "$$expected" ]; then \
		echo "unexpected loop output: '$$loop_out'" >&2; \
		exit 1; \
	fi
	$(MAKE) $(FUNC_BIN)
	@func_out="`$(QEMU) $(FUNC_BIN)`"; \
	if [ "$$func_out" != "ok" ]; then \
		echo "unexpected func output: '$$func_out'" >&2; \
		exit 1; \
	fi
	$(MAKE) $(MEM_BIN)
	@mem_out="`$(QEMU) $(MEM_BIN)`"; \
	if [ "$$mem_out" != "ok" ]; then \
		echo "unexpected mem output: '$$mem_out'" >&2; \
		exit 1; \
	fi
	$(MAKE) $(BITOPS_BIN)
	@bitops_out="`$(QEMU) $(BITOPS_BIN)`"; \
	if [ "$$bitops_out" != "ok" ]; then \
		echo "unexpected bitops output: '$$bitops_out'" >&2; \
		exit 1; \
	fi
	$(MAKE) $(SHIFTS_BIN)
	@shifts_out="`$(QEMU) $(SHIFTS_BIN)`"; \
	if [ "$$shifts_out" != "ok" ]; then \
		echo "unexpected shifts output: '$$shifts_out'" >&2; \
		exit 1; \
	fi
	$(MAKE) $(RECURSE_BIN)
	@recurse_out="`$(QEMU) $(RECURSE_BIN)`"; \
	if [ "$$recurse_out" != "ok" ]; then \
		echo "unexpected recurse output: '$$recurse_out'" >&2; \
		exit 1; \
	fi
	@echo "all tests passed"

clean:
	rm -rf $(BUILD)
