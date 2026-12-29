#ifdef __linux__
#define _GNU_SOURCE
#include "fcntl-bridge.h"

int omni_spawn_add_chdir(posix_spawn_file_actions_t *actions, const char *directory) {
    return posix_spawn_file_actions_addchdir_np(actions, directory);
}
#endif
