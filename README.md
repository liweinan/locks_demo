# Assembly Spinlock Demo

A comprehensive demonstration of Test-and-Set spinlock implementation using x86-64 assembly language, with multi-threaded C program and Docker containerization for easy setup and debugging.

## Overview

This project implements a **Test-and-Set (TAS) spinlock** using x86-64 assembly language. The spinlock uses atomic operations to ensure mutual exclusion in multi-threaded environments. The implementation demonstrates:

- **Atomic Operations**: Using `lock xchg` instruction for atomic test-and-set
- **Spin Waiting**: Efficient busy-waiting with `pause` instruction optimization
- **Multi-threading**: pthread-based demonstration with multiple competing threads
- **Debugging**: Complete GDB setup for learning assembly and concurrency concepts

### Test-and-Set Principle

Test-and-Set is a synchronization primitive that atomically:
1. Tests if a lock variable is available (0 = unlocked)
2. Sets the lock variable to locked (1) if it was available
3. Returns the original value to indicate success/failure

The atomicity is guaranteed by the `lock` prefix on x86 processors, which ensures the operation completes without interference from other cores.

## Project Structure

```
locks_demo/
├── Dockerfile          # Container configuration
├── Makefile           # Build system
├── README.md          # This documentation
├── spinlock.asm       # NASM assembly implementation
├── demo.c             # Multi-threaded C demonstration
├── gdb_commands.txt   # GDB debugging script
└── .gdbinit          # GDB configuration
```

## Build Instructions

### Using Docker (Recommended)

1. **Build the Docker image:**
   ```bash
   docker build -t spinlock-demo .
   ```

2. **Run the demo:**
   ```bash
   docker run --rm spinlock-demo
   ```

3. **Run with custom parameters:**
   ```bash
   docker run --rm spinlock-demo make run-custom THREADS=8 ITERATIONS=500
   ```

4. **Start interactive debugging session:**
   ```bash
   docker run -it --rm spinlock-demo make debug
   ```

### Manual Build (Linux/macOS with Docker)

1. **Install dependencies:**
   ```bash
   # Ubuntu/Debian
   sudo apt-get install gcc nasm make gdb
   
   # macOS (with Homebrew)
   brew install gcc nasm gdb
   ```

2. **Build the project:**
   ```bash
   make
   ```

3. **Run the demo:**
   ```bash
   make run
   ```

## Running the Demo

### Basic Usage

```bash
# Run with default settings (4 threads, 1000 iterations each)
make run

# Run with custom parameters
make run-custom THREADS=8 ITERATIONS=500

# Direct execution
./demo [num_threads] [iterations_per_thread]
```

### Expected Output

```
Starting spinlock demo with 4 threads, 1000 iterations each
Expected final counter value: 4000
Thread 1 starting...
Thread 2 starting...
Thread 3 starting...
Thread 4 starting...
Thread 1: iteration 0, counter = 1
Thread 2: iteration 0, counter = 2
...
Thread 4 finished
Thread 3 finished
Thread 2 finished
Thread 1 finished

Demo completed!
Final counter value: 4000
Expected value: 4000
Time taken: 0.123 seconds
✓ SUCCESS: Counter matches expected value
```

## Debugging with GDB

### Starting GDB

```bash
# Interactive debugging
make debug

# With command script
make debug-script
```

### Key GDB Commands

1. **Set breakpoints:**
   ```gdb
   (gdb) break acquire_lock
   (gdb) break release_lock
   ```

2. **Examine the lock variable:**
   ```gdb
   (gdb) x/1b &lock_var
   ```

3. **View assembly code:**
   ```gdb
   (gdb) disassemble acquire_lock
   (gdb) layout asm
   ```

4. **Step through assembly:**
   ```gdb
   (gdb) stepi    # Step one instruction
   (gdb) nexti    # Next instruction
   ```

5. **Monitor threads:**
   ```gdb
   (gdb) info threads
   (gdb) thread 2  # Switch to thread 2
   ```

6. **Watch variables:**
   ```gdb
   (gdb) watch lock_var
   (gdb) watch shared_counter
   ```

### Debugging Tips

- Use `layout asm` to see assembly code alongside execution
- Use `layout regs` to monitor register values
- Set breakpoints in `acquire_lock` to observe lock contention
- Use `info threads` to see all running threads
- Watch the `lock_var` memory location to see lock state changes

## Understanding the Code

### Assembly Implementation (`spinlock.asm`)

The core spinlock implementation uses:

```nasm
acquire_lock:
    mov al, 1              ; Load 1 into AL register
    lock xchg [lock_var], al  ; Atomically exchange AL with lock_var
    test al, al            ; Test if original value was 0
    jz lock_acquired       ; If 0, lock acquired successfully
    
spin_wait:
    pause                  ; Optimize spin wait
    mov al, 1
    lock xchg [lock_var], al
    test al, al
    jnz spin_wait          ; Continue if lock still held
```

**Key Points:**
- `lock xchg` ensures atomicity across multiple CPU cores
- `pause` instruction reduces power consumption during spin waiting
- The function returns immediately if lock is acquired, otherwise spins

### C Program (`demo.c`)

The demonstration program:

1. **Creates multiple threads** using pthread
2. **Each thread increments a shared counter** in a critical section
3. **Uses the assembly spinlock** to protect the critical section
4. **Verifies correctness** by checking final counter value

**Critical Section:**
```c
acquire_lock();
int temp = shared_counter;
usleep(1);  // Simulate work
shared_counter = temp + 1;
release_lock();
```

### Atomic Operation Details

The `lock xchg` instruction:
- **Atomically exchanges** the value in AL register with the memory location
- **Returns the original value** of the memory location in AL
- **Prevents other cores** from accessing the memory location during the operation
- **Ensures mutual exclusion** without software-level synchronization

## Learning Exercises

1. **Modify the spinlock:**
   - Try removing the `pause` instruction and observe performance
   - Implement a backoff strategy (exponential delay)

2. **Experiment with parameters:**
   - Run with different numbers of threads (1, 2, 4, 8, 16)
   - Observe how contention affects performance

3. **Debug scenarios:**
   - Set breakpoints and observe lock contention
   - Watch how threads wait for the lock

4. **Compare implementations:**
   - Implement a simple mutex using pthread_mutex_t
   - Compare performance between spinlock and mutex

5. **Advanced exercises:**
   - Implement a reader-writer lock
   - Add lock statistics (contention count, wait time)

## Troubleshooting

### Common Issues

1. **"Permission denied" when running GDB:**
   ```bash
   # Disable ASLR for debugging
   echo 0 | sudo tee /proc/sys/kernel/randomize_va_space
   ```

2. **Assembly syntax errors:**
   - Ensure NASM is installed: `nasm --version`
   - Check for typos in instruction names

3. **Threading issues:**
   - Verify pthread library is available
   - Check that `-pthread` flag is used in compilation

### Performance Considerations

- **Spinlocks are efficient** for short critical sections
- **High contention** can lead to excessive CPU usage
- **NUMA systems** may require additional considerations
- **Modern CPUs** have optimized `pause` instruction behavior

## References

- [Intel 64 and IA-32 Architectures Software Developer's Manual](https://software.intel.com/en-us/articles/intel-sdm)
- [NASM Documentation](https://nasm.us/docs.php)
- [GDB Manual](https://www.gnu.org/software/gdb/documentation/)
- [pthread Programming Guide](https://computing.llnl.gov/tutorials/pthreads/)

## License

This project is provided for educational purposes. Feel free to modify and experiment with the code.
