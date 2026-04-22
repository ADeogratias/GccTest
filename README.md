# GccTest

Minimal x86 bootloader hello-world demo.

It builds a 1.44 MB FAT12 floppy image, boots it with QEMU, loads a second-stage bootloader, switches to 32-bit protected mode, and prints:

```text
Hello from GCC!
```

```Git Clone this repository to test your environment
git clone https://github.com/ADeogratias/GccTest.git
```

## Requirements

Install these tools in Linux or WSL:

- `make`
- `nasm`
- `mtools` (`mformat`, `mcopy`)
- `qemu-system-i386`
- an `i686-elf-gcc` cross-compiler

The cross-compiler should normally be available on `PATH`:

```sh
i686-elf-gcc --version
```

If it is installed somewhere else, pass its prefix directory to `make`:

```sh
make TOOLCHAIN=/path/to/i686-elf
make run TOOLCHAIN=/path/to/i686-elf
```

For example, if the compiler is `/opt/cross/i686-elf/bin/i686-elf-gcc`, use:

```sh
make TOOLCHAIN=/opt/cross/i686-elf
```

## Build And Run

```sh
make
make run
```

Clean generated files:

```sh
make clean
```

## Layout

- `src/bootloader/stage1`: 512-byte FAT12 boot sector
- `src/bootloader/stage2`: C/assembly second-stage bootloader
- `src/kernel`: tiny real-mode kernel payload
- `image`: files copied into the floppy image
