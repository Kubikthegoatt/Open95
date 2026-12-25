IMAGE := build/open95.img
QEMU := qemu-system-i386 -drive file=$(IMAGE),format=raw,if=floppy -boot a -no-reboot

.PHONY: all run test clean
all: $(IMAGE)

build:
	mkdir -p $@

build/boot.bin: boot/boot.asm | build
	nasm -f bin $< -o $@

build/kernel.o: kernel/main.c | build
	clang --target=i386-none-elf -march=i386 -ffreestanding -fno-stack-protector \
		-fno-pic -Wall -Wextra -Os -c $< -o $@

build/kernel.bin: build/kernel.o kernel/link.ld
	ld.lld -m elf_i386 --oformat=binary -T kernel/link.ld $< -o $@

$(IMAGE): build/boot.bin build/kernel.bin
	cat $^ > $@
	truncate -s 1474560 $@

run: $(IMAGE)
	$(QEMU)

test: $(IMAGE)
	@timeout 5s $(QEMU) -display none -monitor none -serial none \
		-debugcon file:build/boot.log || test $$? -eq 124
	grep -Fx 'Open95 kernel ready' build/boot.log

clean:
	rm -rf build
