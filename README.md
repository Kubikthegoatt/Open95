# Open95

A from-scratch 32-bit x86 operating system for legacy BIOS machines, written
in NASM assembly and freestanding C.

It is at its first milestone: it boots from a floppy image, enters protected
mode, shows **Open95 kernel ready** on a teal text screen and halts.

## Requirements

Open95 builds on Linux with:

- GNU Make and coreutils
- NASM
- Clang with x86 support, and LLD (`ld.lld`)
- QEMU (`qemu-system-i386`), to run and test it

The host does not need to be x86: Clang cross-compiles the kernel and QEMU
emulates the PC.

## Build and run

```sh
make        # Build build/open95.img
make run    # Boot the image in QEMU; close the window to exit
make test   # Boot headlessly and check the kernel's debug output
make clean  # Remove build artifacts
```

`make test` always takes 5 seconds, because the kernel never exits and QEMU is
stopped by a timeout. A "terminating on signal 15" message is expected. The test
passes if it ends by printing `Open95 kernel ready`.

In VS Code, the same commands are available as the tasks **Open95: Build**,
**Boot in QEMU** and **Test boot**.

## How it boots

1. The BIOS loads the 512-byte boot sector, `boot/boot.asm`, at `0x7c00`.
2. The boot sector sets 80x25 text mode and reads the other 17 sectors of the
   floppy's first track to `0x10000`. If the read fails, it prints
   `Open95: disk read failed` and halts.
3. It loads a flat GDT, enters 32-bit protected mode, sets the stack to
   `0x90000` and calls `0x10000`.
4. `kmain` in `kernel/main.c` draws the screen, writes the same message to
   QEMU's debug port (`0xe9`) and halts.

## Source layout

| Path | Contents |
| --- | --- |
| `boot/boot.asm` | Boot sector: disk read, GDT, switch to protected mode |
| `kernel/main.c` | Kernel entry point, `kmain` |
| `kernel/link.ld` | Linker script: load address and size limit |
| `Makefile` | Build, run and test targets |

## Working on the kernel

- **Size limit:** the kernel, including BSS, must fit in 8,704 bytes (17
  sectors), or the link fails. Growing past that means teaching the boot
  sector to read more than one track.
- **Entry point:** `kmain` must stay at `0x10000`, so keep it the only function
  in the `.text.entry` section.
- **New source files:** the Makefile compiles only `kernel/main.c`. Add a rule
  for each new object and add it to the `build/kernel.bin` link step.
- **BSS:** nothing clears it at startup. It starts as zero only because the
  1.44 MB floppy image is zero-padded.
- **Interrupts:** they stay disabled, as there is no interrupt descriptor table
  yet. Enabling them before adding one will crash the machine.

## Not supported yet

Interrupt handling, keyboard and mouse input, filesystems and UEFI boot.

## License

Open95 is released under the [MIT License](LICENSE).
