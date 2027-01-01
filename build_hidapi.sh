#!/bin/bash
set -euo pipefail

find_cmake() {
    if command -v cmake >/dev/null 2>&1; then
        command -v cmake
        return
    fi

    local candidate
    for candidate in \
        /opt/homebrew/bin/cmake \
        /usr/local/bin/cmake \
        /Applications/CMake.app/Contents/bin/cmake
    do
        if [[ -x "$candidate" ]]; then
            printf '%s\n' "$candidate"
            return
        fi
    done

    echo "CMake was not found on PATH or in /opt/homebrew/bin, /usr/local/bin, or /Applications/CMake.app." >&2
    exit 1
}

CMAKE="$(find_cmake)"

cd lib/hidapi/

mkdir -p build
cd build
"$CMAKE" .. -DBUILD_SHARED_LIBS=false
make

cd ..
mkdir -p build_x86
cd build_x86
"$CMAKE" .. -DBUILD_SHARED_LIBS=false -DCMAKE_C_FLAGS="-target x86_64-apple-macos10.15 -arch x86_64" -DCMAKE_EXE_LINKER_FLAGS="-target x86_64-apple-macos10.15"
make
