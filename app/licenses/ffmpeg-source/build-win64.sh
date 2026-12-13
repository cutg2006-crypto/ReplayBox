#!/usr/bin/env bash
set -euo pipefail

# Run on Linux with GNU make, pkg-config, NASM, Meson, Ninja and MinGW-w64.
# Usage: bash build-win64.sh <source archive directory> <ffmpeg.exe output path>
source_dir=$(cd "${1:?Source archive directory required}" && pwd)
output=$(realpath -m "${2:?Output path required}")
work_dir=$(mktemp -d)
trap 'rm -rf -- "$work_dir"' EXIT
prefix="$work_dir/prefix"
jobs=${JOBS:-$(nproc)}

mkdir "$work_dir/x264" "$work_dir/dav1d" "$work_dir/ffmpeg"
tar -xzf "$source_dir/x264-31e19f92.tar.gz" --strip-components=1 -C "$work_dir/x264"
tar -xJf "$source_dir/dav1d-1.5.1.tar.xz" --strip-components=1 -C "$work_dir/dav1d"
tar -xJf "$source_dir/ffmpeg-8.1.2.tar.xz" --strip-components=1 -C "$work_dir/ffmpeg"

cd "$work_dir/x264"
./configure --prefix="$prefix" --host=x86_64-w64-mingw32 --cross-prefix=x86_64-w64-mingw32- \
    --enable-static --disable-cli --disable-opencl
make -j"$jobs"
make install

cat > "$work_dir/windows-x64.ini" <<'EOF'
[binaries]
c = 'x86_64-w64-mingw32-gcc'
ar = 'x86_64-w64-mingw32-ar'
strip = 'x86_64-w64-mingw32-strip'
pkgconfig = '/usr/bin/pkg-config'
nasm = 'nasm'

[host_machine]
system = 'windows'
cpu_family = 'x86_64'
cpu = 'x86_64'
endian = 'little'
EOF
meson setup "$work_dir/dav1d-build" "$work_dir/dav1d" --cross-file "$work_dir/windows-x64.ini" \
    --prefix "$prefix" --libdir lib --buildtype release --default-library static \
    -Denable_tools=false -Denable_tests=false
ninja -C "$work_dir/dav1d-build" -j "$jobs" install

cd "$work_dir/ffmpeg"
export PKG_CONFIG_LIBDIR="$prefix/lib/pkgconfig"
export PKG_CONFIG_PATH=
if ! ./configure --arch=x86_64 --target-os=mingw32 --cross-prefix=x86_64-w64-mingw32- \
    --enable-cross-compile --disable-autodetect --disable-network \
    --enable-gpl --enable-libx264 --enable-libdav1d --enable-static --disable-shared \
    --disable-encoders --enable-encoder=libx264,aac,wrapped_avframe,pcm_s16le \
    --disable-pthreads --enable-w32threads --pkg-config=/usr/bin/pkg-config --pkg-config-flags=--static --extra-ldflags=-static \
    --disable-doc --disable-debug --disable-ffplay --disable-ffprobe; then
    tail -n 100 ffbuild/config.log >&2
    exit 1
fi
make -j"$jobs" ffmpeg.exe
install -D -m 755 ffmpeg.exe "$output"
