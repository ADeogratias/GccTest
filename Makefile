TOOLCHAIN?=
TOOLCHAIN_PREFIX?=i686-elf
TOOLCHAIN_BIN=$(if $(TOOLCHAIN),$(TOOLCHAIN)/bin/,)

export ASM=nasm
export CC=$(TOOLCHAIN_BIN)$(TOOLCHAIN_PREFIX)-gcc
export LINK=$(TOOLCHAIN_BIN)$(TOOLCHAIN_PREFIX)-gcc

export SRC_DIR=src
export TOOLS_DIR=tools
export BUILD_DIR=build

.PHONY: all check build_tools run_tools floppy_image kernel bootloader clean always tools_fat run debug

all: check floppy_image

check: build_tools

build_tools:
	@for tool in $(ASM) $(CC) mformat mcopy dd; do \
		command -v $$tool >/dev/null 2>&1 || { \
			echo "Missing required tool: $$tool"; \
			echo "Install nasm, mtools, and an i686-elf GCC cross-compiler."; \
			echo "If your cross-compiler is not on PATH, run: make TOOLCHAIN=/path/to/i686-elf"; \
			exit 1; \
		}; \
	done

run_tools:
	@command -v qemu-system-i386 >/dev/null 2>&1 || { \
		echo "Missing required tool: qemu-system-i386"; \
		exit 1; \
	}

#
# Floppy image
#
floppy_image: $(BUILD_DIR)/main_floppy.img

$(BUILD_DIR)/main_floppy.img: bootloader kernel
	echo "Building image..."
	dd if=/dev/zero of=$(BUILD_DIR)/main_floppy.img bs=512 count=2880
	mformat -f 1440 -L 12 -v "NBOS" -i $(BUILD_DIR)/main_floppy.img
	dd if=$(BUILD_DIR)/stage1.bin of=$(BUILD_DIR)/main_floppy.img conv=notrunc
	mcopy -i $(BUILD_DIR)/main_floppy.img -mv $(BUILD_DIR)/stage2.bin "::stage2.bin"
	mcopy -i $(BUILD_DIR)/main_floppy.img -mv $(BUILD_DIR)/kernel.bin "::kernel.bin"
	mcopy -i $(BUILD_DIR)/main_floppy.img -smv image/* "::"

#
# Bootloader
#
bootloader: stage1 stage2

stage1: $(BUILD_DIR)/stage1.bin

$(BUILD_DIR)/stage1.bin: always
	$(MAKE) -C $(SRC_DIR)/bootloader/stage1 BUILD_DIR=$(abspath $(BUILD_DIR))

stage2: $(BUILD_DIR)/stage2.bin

$(BUILD_DIR)/stage2.bin: always
	$(MAKE) -C $(SRC_DIR)/bootloader/stage2 BUILD_DIR=$(abspath $(BUILD_DIR))

#
# Kernel
#
kernel: $(BUILD_DIR)/kernel.bin

$(BUILD_DIR)/kernel.bin: always
	$(MAKE) -C $(SRC_DIR)/kernel BUILD_DIR=$(abspath $(BUILD_DIR))

#
# Always
#
always:
	mkdir -p $(BUILD_DIR)

#
# Clean
#
clean:
	$(MAKE) -C $(SRC_DIR)/bootloader/stage1 BUILD_DIR=$(abspath $(BUILD_DIR)) clean
	$(MAKE) -C $(SRC_DIR)/bootloader/stage2 BUILD_DIR=$(abspath $(BUILD_DIR)) clean
	$(MAKE) -C $(SRC_DIR)/kernel BUILD_DIR=$(abspath $(BUILD_DIR)) clean
	rm -rf $(BUILD_DIR)/*

#
# Run
#
run: check run_tools floppy_image
	qemu-system-i386 -drive file=$(BUILD_DIR)/main_floppy.img,format=raw,if=floppy

#
# Debug
#
debug:
	bochs -f bochs_config
