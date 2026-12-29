#ifndef REPOPROMPT_OS_LOCK_H
#define REPOPROMPT_OS_LOCK_H

typedef struct {
    int opaque;
} os_unfair_lock_s;

typedef os_unfair_lock_s os_unfair_lock;

static inline void os_unfair_lock_lock(os_unfair_lock_s *lock) {
    (void)lock;
}

static inline void os_unfair_lock_unlock(os_unfair_lock_s *lock) {
    (void)lock;
}

#endif
