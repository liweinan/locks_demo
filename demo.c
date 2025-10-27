#include <stdio.h>
#include <stdlib.h>
#include <pthread.h>
#include <unistd.h>
#include <time.h>

// External assembly functions
extern void acquire_lock(void);
extern void release_lock(void);

// Shared variables
static int shared_counter = 0;
static int iterations_per_thread = 1000;
static int num_threads = 4;

// Thread function
void* worker_thread(void* arg) {
    int thread_id = *(int*)arg;
    
    printf("Thread %d starting...\n", thread_id);
    
    for (int i = 0; i < iterations_per_thread; i++) {
        // Acquire lock
        acquire_lock();
        
        // Critical section - increment shared counter
        int temp = shared_counter;
        usleep(1); // Simulate some work
        shared_counter = temp + 1;
        
        // Release lock
        release_lock();
        
        // Print progress every 100 iterations
        if (i % 100 == 0) {
            printf("Thread %d: iteration %d, counter = %d\n", 
                   thread_id, i, shared_counter);
        }
    }
    
    printf("Thread %d finished\n", thread_id);
    return NULL;
}

int main(int argc, char* argv[]) {
    // Parse command line arguments
    if (argc > 1) {
        num_threads = atoi(argv[1]);
        if (num_threads <= 0 || num_threads > 16) {
            printf("Invalid number of threads. Using default: 4\n");
            num_threads = 4;
        }
    }
    
    if (argc > 2) {
        iterations_per_thread = atoi(argv[2]);
        if (iterations_per_thread <= 0) {
            printf("Invalid iterations count. Using default: 1000\n");
            iterations_per_thread = 1000;
        }
    }
    
    printf("Starting spinlock demo with %d threads, %d iterations each\n", 
           num_threads, iterations_per_thread);
    printf("Expected final counter value: %d\n", 
           num_threads * iterations_per_thread);
    
    // Create threads
    pthread_t threads[num_threads];
    int thread_ids[num_threads];
    
    clock_t start_time = clock();
    
    for (int i = 0; i < num_threads; i++) {
        thread_ids[i] = i + 1;
        if (pthread_create(&threads[i], NULL, worker_thread, &thread_ids[i]) != 0) {
            perror("pthread_create failed");
            exit(1);
        }
    }
    
    // Wait for all threads to complete
    for (int i = 0; i < num_threads; i++) {
        if (pthread_join(threads[i], NULL) != 0) {
            perror("pthread_join failed");
            exit(1);
        }
    }
    
    clock_t end_time = clock();
    double cpu_time_used = ((double)(end_time - start_time)) / CLOCKS_PER_SEC;
    
    printf("\nDemo completed!\n");
    printf("Final counter value: %d\n", shared_counter);
    printf("Expected value: %d\n", num_threads * iterations_per_thread);
    printf("Time taken: %.3f seconds\n", cpu_time_used);
    
    if (shared_counter == num_threads * iterations_per_thread) {
        printf("✓ SUCCESS: Counter matches expected value\n");
    } else {
        printf("✗ FAILURE: Counter does not match expected value\n");
    }
    
    return 0;
}
