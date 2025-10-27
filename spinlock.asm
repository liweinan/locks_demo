; Assembly implementation of Test-and-Set spinlock
; NASM syntax for x86-64 architecture

section .data
    lock_var db 0  ; Lock variable: 0 = unlocked, 1 = locked

section .text
    global acquire_lock
    global release_lock

; Function: acquire_lock
; Purpose: Acquire the spinlock using Test-and-Set
; Returns: void
acquire_lock:
    mov al, 1              ; Load 1 into AL register
    lock xchg [lock_var], al  ; Atomically exchange AL with lock_var
    test al, al            ; Test if the original value was 0
    jz lock_acquired       ; If original value was 0, lock acquired successfully
    
    ; Spin wait loop
spin_wait:
    pause                  ; Optimize spin wait, reduces power consumption
    mov al, 1              ; Try again
    lock xchg [lock_var], al
    test al, al
    jnz spin_wait          ; Continue spinning if lock is still held
    
lock_acquired:
    ret                    ; Return when lock is acquired

; Function: release_lock
; Purpose: Release the spinlock
; Returns: void
release_lock:
    mov byte [lock_var], 0 ; Set lock variable to 0 (unlocked)
    ret                    ; Return
