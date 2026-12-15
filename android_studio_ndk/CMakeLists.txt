cmake_minimum_required(VERSION 3.22.1)
project(iosnotes_arm64 LANGUAGES ASM)

# Freestanding Pure ARM64 (AArch64) Assembly Shared Library
# Zero libc / Zero C++ runtime dependencies; 16 KB page-size aligned for Android 15+
add_library(iosnotes_arm64 SHARED
    ../asm/arm64/ios_notes_arm64.s
)

target_link_options(iosnotes_arm64 PRIVATE
    "-nostdlib"
    "-Wl,-Bsymbolic"
    "-Wl,-z,max-page-size=16384"
    "-Wl,-z,noexecstack"
)
