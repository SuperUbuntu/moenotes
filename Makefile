# ============================================================================
#  Apple Notes (iOS 26/27 1:1 Replica) — Pure ARM64 Assembly for Android
#  Zero Java / Zero Kotlin / Zero C / Zero C++ / Zero libc Dependencies
# ============================================================================

AARCH64_AS  ?= aarch64-linux-gnu-as
AARCH64_LD  ?= aarch64-linux-gnu-ld
AARCH64_GCC ?= aarch64-linux-gnu-gcc
QEMU        ?= qemu-aarch64
QEMU_LD     ?= /usr/aarch64-linux-gnu
PYTHON      ?= python3

ASM_SRC := asm/arm64/ios_notes_arm64.s
BUILD   := build
OBJ     := $(BUILD)/ios_notes_arm64.o
SO      := $(BUILD)/libiosnotes_arm64.so
TESTBIN := $(BUILD)/qemu_arm64_test

JAVA_INC := $(shell dirname "$$(find $${JAVA_HOME:-/usr/lib/jvm} -name jni.h 2>/dev/null | head -n 1)")
JAVA_MD  := $(shell dirname "$$(find $${JAVA_HOME:-/usr/lib/jvm} -name jni_md.h 2>/dev/null | head -n 1)")

.PHONY: all audit so test apk clean

all: audit so

audit:
	$(PYTHON) scripts/audit_aapcs64.py $(ASM_SRC)

$(BUILD):
	mkdir -p $(BUILD)

so: $(SO)

$(OBJ): $(ASM_SRC) | $(BUILD)
	$(AARCH64_AS) -W --fatal-warnings -o $(OBJ) $(ASM_SRC)

$(SO): $(OBJ)
	$(AARCH64_LD) -shared -Bsymbolic --no-undefined \
		-soname=libiosnotes_arm64.so \
		-z max-page-size=16384 \
		-z common-page-size=16384 \
		-z noexecstack \
		-o $(SO) $(OBJ)

test: audit $(SO)
	$(AARCH64_GCC) -O2 -Wno-stringop-truncation -Wall -Wextra \
		-I"$(JAVA_INC)" -I"$(JAVA_MD)" \
		-o $(TESTBIN) tests/qemu_arm64_test.c -ldl
	$(QEMU) -L $(QEMU_LD) ./$(TESTBIN)

apk: audit
	bash "$(CURDIR)/build_apk.sh"

clean:
	rm -rf $(BUILD) build_apk_work dist
