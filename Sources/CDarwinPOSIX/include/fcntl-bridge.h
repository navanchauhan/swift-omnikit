#pragma once
#include <fcntl.h>
#include <sys/types.h>

ssize_t omni_write_without_sigpipe(int fd, const void *buffer, size_t count);
#ifdef __linux__
#include <spawn.h>
int omni_spawn_add_chdir(posix_spawn_file_actions_t *actions, const char *directory);
#endif
