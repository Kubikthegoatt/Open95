__attribute__((section(".text.entry")))
void kmain(void) {
    volatile unsigned short *screen = (volatile unsigned short *)0xb8000;
    const char message[] = "Open95 kernel ready";

    for (unsigned i = 0; i < 80 * 25; ++i)
        screen[i] = 0x3020; // Teal background

    for (unsigned i = 0; i < sizeof(message) - 1; ++i) {
        screen[12 * 80 + 30 + i] = 0x3f00 | message[i];
        __asm__ volatile ("outb %0, $0xe9" : : "a"(message[i]));
    }
    __asm__ volatile ("outb %0, $0xe9" : : "a"((char)'\n'));
    for (;;)
        __asm__ volatile ("hlt");
}
