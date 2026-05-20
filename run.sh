nasm boot.asm -f bin -o boot.bin
qemu-system-i386 -drive file=boot.bin,format=raw 