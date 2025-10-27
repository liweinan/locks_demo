# Makefile for Assembly Spinlock Demo

CC = gcc
ASM = nasm
CFLAGS = -Wall -Wextra -g -O0 -pthread -no-pie
ASMFLAGS = -f elf64
LDFLAGS = -pthread -no-pie

# Source files
ASM_SRC = spinlock.asm
C_SRC = demo.c
ASM_OBJ = spinlock.o
C_OBJ = demo.o
TARGET = demo

# Default target
all: $(TARGET)

# Build the executable
$(TARGET): $(ASM_OBJ) $(C_OBJ)
	$(CC) $(C_OBJ) $(ASM_OBJ) -o $(TARGET) $(LDFLAGS)

# Compile assembly file
$(ASM_OBJ): $(ASM_SRC)
	$(ASM) $(ASMFLAGS) $(ASM_SRC) -o $(ASM_OBJ)

# Compile C file
$(C_OBJ): $(C_SRC)
	$(CC) $(CFLAGS) -c $(C_SRC) -o $(C_OBJ)

# Run the demo
run: $(TARGET)
	./$(TARGET)

# Run with custom parameters
run-custom: $(TARGET)
	@echo "Usage: make run-custom THREADS=<num> ITERATIONS=<num>"
	@echo "Example: make run-custom THREADS=8 ITERATIONS=500"
	./$(TARGET) $(THREADS) $(ITERATIONS)

# Debug with GDB
debug: $(TARGET)
	gdb ./$(TARGET)

# Debug with GDB commands file
debug-script: $(TARGET)
	gdb -x gdb_commands.txt ./$(TARGET)

# Clean build artifacts
clean:
	rm -f $(ASM_OBJ) $(C_OBJ) $(TARGET)

# Show help
help:
	@echo "Available targets:"
	@echo "  all          - Build the demo program (default)"
	@echo "  run          - Build and run the demo"
	@echo "  run-custom   - Run with custom thread/iteration count"
	@echo "  debug        - Start GDB debugger"
	@echo "  debug-script - Start GDB with command script"
	@echo "  clean        - Remove build artifacts"
	@echo "  help         - Show this help message"

.PHONY: all run run-custom debug debug-script clean help
