// Native entry point for MIPS.app: runs Contents/Resources/launch.sh.
// macOS needs CFBundleExecutable to be a native binary (a shell script makes
// Apple Silicon Macs ask for Rosetta).
#include <libgen.h>
#include <limits.h>
#include <mach-o/dyld.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>

int main(int argc, char **argv) {
  char exe[PATH_MAX], real[PATH_MAX], script[PATH_MAX];
  uint32_t size = sizeof(exe);
  if (_NSGetExecutablePath(exe, &size) != 0 || !realpath(exe, real)) return 1;
  snprintf(script, sizeof(script), "%s/../Resources/launch.sh", dirname(real));
  execl("/bin/bash", "bash", script, (char *)NULL);
  perror("MIPS: could not start launch.sh");
  return 1;
}
