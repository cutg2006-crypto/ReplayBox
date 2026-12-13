# 随包 FFmpeg 的对应源码

`app/ffmpeg.exe` 是为回放小匣交叉编译的 Windows x64 版本。回放小匣通过独立进程调用它。FFmpeg、x264 与 dav1d 均从下列归档直接构建，构建脚本没有给它们打补丁。

| 组件 | 对应源码 |
| --- | --- |
| FFmpeg 8.1.2 | [官方源码归档](https://ffmpeg.org/releases/ffmpeg-8.1.2.tar.xz) · [仓库内副本](ffmpeg-8.1.2.tar.xz) |
| x264 `31e19f92f00c7003fa115047ce50978bc98c3a0d` | [对应提交](https://github.com/mirror/x264/commit/31e19f92f00c7003fa115047ce50978bc98c3a0d) · [仓库内副本](x264-31e19f92.tar.gz) |
| dav1d 1.5.1（AV1 解码） | [VideoLAN 源码归档](https://downloads.videolan.org/pub/videolan/dav1d/1.5.1/dav1d-1.5.1.tar.xz) · [仓库内副本](dav1d-1.5.1.tar.xz) |
| Ubuntu 的 MinGW-w64 8.0.0-1 运行库 | [上游源码](mingw-w64_8.0.0.orig.tar.bz2) · [Ubuntu / Debian 打包源码及补丁](mingw-w64_8.0.0-1.debian.tar.xz) |

本目录包含各组件的许可文件。`SHA256SUMS` 可核对随包二进制和源码归档。`BUILD.txt` 记录构建环境、编码器版本和 Windows DLL 导入表。

## 重新构建

在 Ubuntu 22.04 上安装构建工具，然后在此目录运行脚本。脚本会读取随包源码，生成一个 Windows x64 `ffmpeg.exe`。使用回放小匣时无需安装这些构建工具。

```sh
sudo apt-get install gcc-mingw-w64-x86-64-posix nasm pkg-config make meson ninja-build
bash build-win64.sh . /tmp/ReplayBox-ffmpeg.exe
sha256sum -c SHA256SUMS
```

校验命令检查仓库内原始随包文件。自己重建的文件可能因工具版本、构建路径等而产生不同的二进制校验值。
