ENTRY(kmain)
SECTIONS {
    . = 0x10000;
    .text : { *(.text.entry) *(.text .text.*) }
    .rodata : { *(.rodata .rodata.*) }
    .data : { *(.data .data.*) }
    .bss : { *(.bss .bss.* COMMON) }
    ASSERT(kmain == 0x10000, "Kernel entry moved")
    ASSERT(. <= 0x10000 + 17 * 512, "Kernel exceeds first floppy track")
}
