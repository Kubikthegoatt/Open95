bits 16
org 0x7c00

    cli
    xor ax, ax
    mov ss, ax
    mov sp, 0x7c00
    mov ds, ax
    cld
    mov [drive], dl
    sti
    mov ax, 3                 ; 80x25 VGA text
    int 0x10

    ; Read sectors 2..18 of the first floppy track to physical 0x10000.
    mov ax, 0x1000
    mov es, ax
    xor bx, bx
    mov ax, 0x0211
    mov cx, 2
    xor dh, dh
    mov dl, [drive]
    int 0x13
    jc disk_error

    cli
    lgdt [descriptor]
    mov eax, cr0
    or eax, 1
    mov cr0, eax
    jmp 0x08:protected

disk_error:
    mov si, error
.print:
    lodsb
    test al, al
    jz .halt
    mov ah, 0x0e
    xor bx, bx
    int 0x10
    jmp .print
.halt:
    cli
    hlt
    jmp .halt

drive db 0
error db 'Open95: disk read failed', 0
align 8
gdt:
    dq 0
    dq 0x00cf9a000000ffff     ; flat 32-bit code
    dq 0x00cf92000000ffff     ; flat 32-bit data
descriptor:
    dw descriptor - gdt - 1
    dd gdt

bits 32
protected:
    mov ax, 0x10
    mov ds, ax
    mov es, ax
    mov fs, ax
    mov gs, ax
    mov ss, ax
    mov esp, 0x90000
    cld
    call 0x10000
.halt:
    hlt
    jmp .halt

times 510 - ($ - $$) db 0
dw 0xaa55
